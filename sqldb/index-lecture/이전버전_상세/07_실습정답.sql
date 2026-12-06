-- =====================================================================
-- [인덱스 실습 07] 실습 문제 정답 및 해설
--   (실행 결과 수치는 랜덤 데이터라 PC마다 조금씩 다를 수 있다)
-- =====================================================================
USE indexdb;

-- ---------------------------------------------------------------------
-- [정답 1] 로그인 기능
-- ---------------------------------------------------------------------
EXPLAIN SELECT * FROM t_member WHERE email = 'user1234@test.com';
--  (1) type = ALL  (회원 1만 명 전체 스캔)

CREATE UNIQUE INDEX uk_member_email ON t_member(email);
--  (2) 값이 하나뿐인 컬럼 → UNIQUE 인덱스. 중복 가입 방지 효과도 덤으로 얻는다.

EXPLAIN SELECT * FROM t_member WHERE email = 'user1234@test.com';
--  (3) type = const  (유니크 인덱스로 딱 1건만 찾음, 가장 빠른 등급)


-- ---------------------------------------------------------------------
-- [정답 2] 마이페이지 - 내가 쓴 글
-- ---------------------------------------------------------------------
EXPLAIN SELECT bnum, title, regdate FROM t_board
WHERE memberid = 'user01234' ORDER BY regdate DESC LIMIT 10;
--  (1) key = idx_mem_reg (memberid, regdate),  type = ref
--  (2) idx_mem_reg 안에서 같은 memberid 끼리는 이미 regdate 순으로 정렬되어 있다.
--      그래서 따로 정렬(filesort)할 필요 없이 거꾸로 읽기만 하면 된다.
--      Extra = Backward index scan


-- ---------------------------------------------------------------------
-- [정답 3] 월별 통계
-- ---------------------------------------------------------------------
--  (1) regdate 컬럼을 DATE_FORMAT() 함수로 가공했기 때문.
--      category = '정보' 부분만 인덱스를 쓰고, 날짜 조건은 일일이 계산해야 한다.
EXPLAIN SELECT COUNT(*) FROM t_board
WHERE category = '정보' AND DATE_FORMAT(regdate, '%Y-%m') = '2026-01';

--  (2) 컬럼은 그대로, 값을 범위로!
EXPLAIN SELECT COUNT(*) FROM t_board
WHERE category = '정보'
  AND regdate >= '2026-01-01' AND regdate < '2026-02-01';
--  type = range, key = idx_board_cat_reg, rows 약 5천

--  (3) COUNT(*) 에 필요한 컬럼(category, regdate)이 모두 idx_board_cat_reg 안에 있어서
--      테이블을 읽지 않고 인덱스만으로 끝났다 → 커버링 인덱스 (Using index)


-- ---------------------------------------------------------------------
-- [정답 4] 인기글 TOP 10
-- ---------------------------------------------------------------------
EXPLAIN ANALYZE SELECT bnum, title, hit FROM t_board ORDER BY hit DESC LIMIT 10;
--  (1) Table scan(100만 건) + Sort  → 약 0.3~0.4초

CREATE INDEX idx_board_hit ON t_board(hit);

EXPLAIN ANALYZE SELECT bnum, title, hit FROM t_board ORDER BY hit DESC LIMIT 10;
--  (2) Index scan on t_board using idx_board_hit (reverse) → 약 0.1 ms
--      인덱스 맨 뒤에서 10개만 읽고 멈춘다. (수천 배 차이)
--  ※ 단, hit 은 글을 볼 때마다 UPDATE 되는 컬럼이라 인덱스 유지 비용이 크다(05번 실습).
--    실무에서는 인기글을 캐시(Redis 등)나 집계 테이블로 처리하기도 한다.


-- ---------------------------------------------------------------------
-- [정답 5] 게시글 목록 + 작성자 이름
-- ---------------------------------------------------------------------
EXPLAIN
SELECT b.bnum, b.title, b.regdate, m.name
FROM t_board b JOIN t_member m ON b.memberid = m.memberid
WHERE b.category = '공지' ORDER BY b.regdate DESC LIMIT 10;
--  (1) b : key = idx_board_cat_reg, type = ref   (Backward index scan, filesort 없음)
--      m : key = PRIMARY,           type = eq_ref
--  (2) JOIN 조건 m.memberid 가 t_member 의 PK 라서,
--      게시글 한 줄당 회원이 "정확히 1명"만 매칭되기 때문 (조인에서 가장 좋은 등급)
--  ※ JOIN 할 때는 "연결되는 쪽 컬럼"에 인덱스가 있어야 빠르다.
--     FK 컬럼(t_board.memberid)에 인덱스가 필요한 이유도 같다.


-- ---------------------------------------------------------------------
-- [정답 6] 인덱스 OX 퀴즈
-- ---------------------------------------------------------------------
-- (a) X : 컬럼을 함수로 가공  →  앞부분 비교는 LIKE 'xxx%' 로
EXPLAIN SELECT * FROM t_board WHERE memberid LIKE 'user00777%';      -- range

-- (b) X : VARCHAR 컬럼을 숫자와 비교 (형변환)  →  문자열로
EXPLAIN SELECT * FROM t_board WHERE memberid = 'user00777';          -- ref

-- (c) O : 복합 인덱스 (category, regdate) 의 왼쪽부터 순서대로 사용
EXPLAIN SELECT * FROM t_board WHERE category = '질문'
                               AND regdate > NOW() - INTERVAL 1 DAY;   -- range
--     NOW() - INTERVAL 1 DAY 는 "값" 쪽 계산이라 괜찮다!

-- (d) X : regdate 가 복합 인덱스들의 두 번째 컬럼뿐이다 (왼쪽 우선 원칙)
--     → regdate 단독 인덱스가 필요하다
CREATE INDEX idx_board_regdate ON t_board(regdate);
EXPLAIN SELECT * FROM t_board WHERE regdate > '2026-11-25';         -- range

-- (e) X : 인덱스도 없고, % 로 시작하는 LIKE 라 인덱스를 만들어도 못 쓴다.
--     → 이름 검색은 앞부분 검색('김%')으로 바꾸거나, FULLTEXT 인덱스를 쓴다.
CREATE INDEX idx_member_name ON t_member(name);
EXPLAIN SELECT * FROM t_member WHERE name LIKE '김민준%';            -- range


-- ---------------------------------------------------------------------
-- [정답 7] 뒤쪽 페이지가 느린 게시판
-- ---------------------------------------------------------------------
--  느린 이유: LIMIT 100000, 10 은 앞의 10만 건을 "읽고 버린다".
--            그 10만 건마다 title 을 가져오려고 테이블(클러스터드 인덱스)까지 왕복한다.
EXPLAIN ANALYZE
SELECT bnum, title, regdate FROM t_board
WHERE category = '자유' ORDER BY regdate DESC LIMIT 100000, 10;
--  → 약 0.6초

--  개선: 서브쿼리는 인덱스에 있는 컬럼(bnum)만 써서 커버링 인덱스로 10개를 찾고,
--        title 은 그 10건만 PK 로 가져온다.
EXPLAIN ANALYZE
SELECT b.bnum, b.title, b.regdate
FROM t_board b
JOIN (SELECT bnum FROM t_board
      WHERE category = '자유'
      ORDER BY regdate DESC
      LIMIT 100000, 10) x ON b.bnum = x.bnum
ORDER BY b.regdate DESC;
--  → 약 0.04초 (Covering index lookup ... 확인)
--  더 좋은 방법: 페이지 번호 대신 "마지막으로 본 글의 regdate" 기준으로 다음 10개를
--  가져오는 No-Offset(커서) 페이징  → WHERE category='자유' AND regdate < ? ORDER BY regdate DESC LIMIT 10


-- 실습을 모두 마친 뒤 정리하려면
-- DROP DATABASE indexdb;
