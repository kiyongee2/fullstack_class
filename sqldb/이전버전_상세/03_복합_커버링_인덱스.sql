-- =====================================================================
-- [인덱스 실습 03] 복합 인덱스(Composite Index)와 커버링 인덱스
--   02번 실습 후에 실행 (idx_board_memberid, idx_board_regdate 존재 상태)
-- =====================================================================
USE indexdb;

-- 깨끗한 비교를 위해 02번에서 만든 인덱스를 지우고 시작
DROP INDEX idx_board_memberid ON t_board;
DROP INDEX idx_board_regdate  ON t_board;

-- ---------------------------------------------------------------------
-- STEP 1. 자주 쓰는 쿼리 : "질문 게시판 글을 최신순으로 10개"
-- ---------------------------------------------------------------------
EXPLAIN
SELECT bnum, title, regdate FROM t_board
WHERE category = '질문'
ORDER BY regdate DESC
LIMIT 10;
--  type = ALL, Using filesort  → 100만 건을 다 읽고 정렬한 뒤 10개만 사용

-- ---------------------------------------------------------------------
-- STEP 2. 복합 인덱스 (category, regdate)
--   인덱스 안에서 category 로 먼저 정렬, 같은 category 안에서 regdate 로 정렬
--   → '질문' 구간으로 바로 가서, 이미 날짜순인 데이터를 뒤에서 10개만 읽는다
-- ---------------------------------------------------------------------
CREATE INDEX idx_board_cat_reg ON t_board(category, regdate);

EXPLAIN
SELECT bnum, title, regdate FROM t_board
WHERE category = '질문'
ORDER BY regdate DESC
LIMIT 10;
--  type = ref, key = idx_board_cat_reg, Extra = Backward index scan
--  filesort 사라짐!

-- ---------------------------------------------------------------------
-- STEP 3. 왼쪽 우선 원칙 (Leftmost Prefix Rule)
--   복합 인덱스 (A, B) 는  A 단독 / A+B 조건에는 쓰이지만
--   B 단독 조건에는 (원칙적으로) 쓰이지 않는다.
--   전화번호부가 (성, 이름) 순이라 "이름이 '민준'인 사람"은 처음부터 다 봐야 하는 것과 같다.
-- ---------------------------------------------------------------------
EXPLAIN SELECT * FROM t_board WHERE category = '공지';                      -- 사용 O (ref)
EXPLAIN SELECT * FROM t_board WHERE category = '공지'
                               AND regdate >= '2026-01-01';               -- 사용 O (range)
EXPLAIN SELECT * FROM t_board WHERE regdate >= '2026-11-01';               -- 사용 X (ALL)
--   ※ 데이터 분포에 따라 MySQL 8.0.13+ 의 "Skip Scan" 이 동작할 수도 있다.
--      Extra 에 Using index for skip scan 이 보이면 그 경우이며,
--      앞 컬럼 종류가 매우 적을 때만 가능한 예외라고 생각하면 된다.

-- ---------------------------------------------------------------------
-- STEP 4. 컬럼 순서가 중요하다 : (memberid, regdate) vs (regdate, memberid)
--   "특정 회원의 2026년 글"  → 같다(=) 조건 컬럼을 앞에, 범위 조건 컬럼을 뒤에!
-- ---------------------------------------------------------------------
CREATE INDEX idx_reg_mem ON t_board(regdate, memberid);   -- 나쁜 순서
CREATE INDEX idx_mem_reg ON t_board(memberid, regdate);   -- 좋은 순서

EXPLAIN ANALYZE
SELECT * FROM t_board FORCE INDEX (idx_reg_mem)
WHERE memberid = 'user00777' AND regdate >= '2026-01-01';
--  regdate 범위(약 30만 건)를 다 훑으면서 memberid 를 걸러낸다
--  → actual time 약 수십 ms (예: 42.6 ms)

EXPLAIN ANALYZE
SELECT * FROM t_board FORCE INDEX (idx_mem_reg)
WHERE memberid = 'user00777' AND regdate >= '2026-01-01';
--  memberid 로 바로 찾아간 뒤 그 안에서 regdate 범위만 읽는다
--  → actual time 1 ms 미만 (예: 0.185 ms) : 약 200배 차이
--  두 결과의 rows / actual time 을 비교해 보자.

DROP INDEX idx_reg_mem ON t_board;          -- 나쁜 인덱스는 정리

-- ---------------------------------------------------------------------
-- STEP 5. 커버링 인덱스 (Covering Index)
--   쿼리에 필요한 컬럼이 "전부" 인덱스 안에 있으면
--   테이블(클러스터드 인덱스)까지 가지 않고 인덱스만 읽고 끝낸다.
--   Extra = Using index  ← 이 표시가 커버링 인덱스라는 뜻
--   ※ InnoDB 보조 인덱스에는 PK(bnum)가 항상 함께 저장되어 있다.
-- ---------------------------------------------------------------------
EXPLAIN SELECT memberid, regdate, bnum FROM t_board
WHERE memberid = 'user00777';
--  Extra = Using index  (커버링 O : memberid, regdate, bnum 모두 인덱스에 있음)

EXPLAIN SELECT memberid, regdate, title FROM t_board
WHERE memberid = 'user00777';
--  Extra = NULL  (title 이 인덱스에 없어서 테이블까지 다녀와야 함)

-- 회원별 글 수 통계 : 인덱스만 읽고 끝난다
EXPLAIN ANALYZE
SELECT memberid, COUNT(*) AS cnt FROM t_board
GROUP BY memberid
ORDER BY cnt DESC
LIMIT 5;
--  Covering index scan on t_board using idx_mem_reg

-- 정리: 이 시점의 인덱스 → PRIMARY, idx_board_cat_reg, idx_mem_reg
SHOW INDEX FROM t_board;
