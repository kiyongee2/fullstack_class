-- =====================================================================
-- [인덱스 실습 04] 인덱스가 있는데도 안 쓰이는 경우 (실무에서 제일 많이 하는 실수)
--   03번 실습 후에 실행.  EXPLAIN 의 type / key 를 짝지어 비교하자.
--   type = ALL, key = NULL  →  인덱스 못 씀 (Full Table Scan)
-- =====================================================================
USE indexdb;

-- 이번 실습에 필요한 단일 인덱스들
CREATE INDEX idx_board_regdate ON t_board(regdate);
CREATE INDEX idx_board_title   ON t_board(title);
CREATE INDEX idx_board_hit     ON t_board(hit);

-- ---------------------------------------------------------------------
-- 경우 1. 인덱스 컬럼을 함수로 가공했다
--   인덱스에는 regdate "원래 값"이 정렬되어 있지, YEAR(regdate) 값이 있는 게 아니다.
-- ---------------------------------------------------------------------
EXPLAIN SELECT * FROM t_board
WHERE YEAR(regdate) = 2025 AND MONTH(regdate) = 3;               -- ALL  (X)

EXPLAIN SELECT * FROM t_board
WHERE regdate >= '2025-03-01' AND regdate < '2025-04-01';        -- range (O)
--  해결: 컬럼은 그대로 두고, 비교하는 "값" 쪽을 범위로 바꾼다.
--  (DATE_FORMAT(regdate, '%Y-%m') = '2025-03', DATE(regdate) = ... 도 같은 문제)

-- ---------------------------------------------------------------------
-- 경우 2. 인덱스 컬럼에 연산을 했다
-- ---------------------------------------------------------------------
EXPLAIN SELECT * FROM t_board WHERE hit + 1 = 100;                -- ALL  (X)
EXPLAIN SELECT * FROM t_board WHERE hit = 100 - 1;                -- ref  (O)

-- ---------------------------------------------------------------------
-- 경우 3. LIKE 가 % 로 시작한다
--   사전에서 "~기록 77777 로 끝나는 단어"를 찾으려면 처음부터 다 봐야 한다.
-- ---------------------------------------------------------------------
EXPLAIN SELECT * FROM t_board WHERE title LIKE '%기록 77777';      -- ALL   (X)
EXPLAIN SELECT * FROM t_board WHERE title LIKE 'MySQL 공부 기록 7777%';  -- range (O)
--  게시판 "제목 검색"처럼 중간 글자 검색이 꼭 필요하면 FULLTEXT 인덱스
--  (ngram parser) 나 Elasticsearch 같은 검색 엔진을 쓴다.

-- ---------------------------------------------------------------------
-- 경우 4. 자료형이 다르다 (묵시적 형변환)
--   memberid 는 VARCHAR 인데 숫자로 비교 → MySQL 이 모든 행의 memberid 를
--   숫자로 바꿔 가며 비교해야 하므로 인덱스를 못 쓴다.
-- ---------------------------------------------------------------------
EXPLAIN SELECT * FROM t_board WHERE memberid = 777;              -- ALL (X)
EXPLAIN SELECT * FROM t_board WHERE memberid = 'user00777';      -- ref (O)
--  Java(MyBatis/JPA)에서 파라미터 타입을 컬럼 타입과 꼭 맞추자.

-- ---------------------------------------------------------------------
-- 경우 5. OR 로 인덱스 없는 컬럼과 묶었다
-- ---------------------------------------------------------------------
EXPLAIN SELECT * FROM t_board
WHERE memberid = 'user00777' OR content LIKE '%번호 5%';         -- ALL (X)
--  content 쪽은 어차피 전체를 봐야 하므로 memberid 인덱스도 의미가 없다.

EXPLAIN SELECT * FROM t_board
WHERE memberid = 'user00777' OR hit = 99;                        -- index_merge (O)
--  양쪽 모두 인덱스가 있으면 두 인덱스 결과를 합친다 (Using sort_union)

-- ---------------------------------------------------------------------
-- 경우 6. 결과가 너무 많다 (선택도가 낮다)
--   인덱스로 찾고 → 테이블로 왔다 갔다(랜덤 I/O) 하는 비용이
--   그냥 처음부터 쭉 읽는(순차 I/O) 비용보다 커지면 옵티마이저가 인덱스를 버린다.
--   보통 전체의 20~25% 이상을 읽으면 Full Scan 을 고른다.
-- ---------------------------------------------------------------------
EXPLAIN SELECT * FROM t_board WHERE hit > 9990;    -- 약 0.1%  → range (O)
EXPLAIN SELECT * FROM t_board WHERE hit > 3000;    -- 약 70%   → ALL   (옵티마이저 선택)
EXPLAIN SELECT * FROM t_board WHERE hit <> 99;     -- 거의 전부 → ALL
--  그래서 성별(남/여), 사용여부(Y/N)처럼 값 종류가 적은 컬럼은
--  단독 인덱스로 만들 가치가 낮다.  (카디널리티가 낮다)

-- 카디널리티(서로 다른 값의 수) 확인
SELECT COUNT(DISTINCT category) AS category종류,
       COUNT(DISTINCT memberid) AS memberid종류,
       COUNT(DISTINCT hit)      AS hit종류
FROM t_board;
SHOW INDEX FROM t_board;   -- Cardinality 컬럼도 함께 보자

-- ---------------------------------------------------------------------
-- 경우 7. 복합 인덱스의 첫 번째 컬럼이 조건에 없다  (03번 STEP 3 복습)
-- ---------------------------------------------------------------------
DROP INDEX idx_board_regdate ON t_board;   -- 단독 regdate 인덱스 잠시 제거
EXPLAIN SELECT * FROM t_board WHERE regdate >= '2026-11-01';
--  idx_board_cat_reg(category, regdate), idx_mem_reg(memberid, regdate) 모두
--  regdate 가 두 번째라서 사용 불가 → ALL

-- 실습 정리 : 다음 05번을 위해 추가했던 인덱스 제거
DROP INDEX idx_board_title ON t_board;
DROP INDEX idx_board_hit   ON t_board;
