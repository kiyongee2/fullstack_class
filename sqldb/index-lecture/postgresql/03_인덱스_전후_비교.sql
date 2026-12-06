-- =========================================================
-- [PostgreSQL 실습 03] 인덱스 만들기 전/후 비교
--   EXPLAIN 에서 볼 것 :  Seq Scan  /  Index Scan  /  rows
--     Seq Scan          = 전체 스캔 (MySQL 의 type = ALL)
--     Index Scan        = 인덱스로 찾기 (MySQL 의 ref / range)
--     Bitmap Heap Scan  = 인덱스로 위치를 모은 뒤 한꺼번에 읽기 (이것도 인덱스 사용)
-- =========================================================
SET search_path TO indexdb;

-- 1) 인덱스 없이 검색 ---------------------------------------
SELECT * FROM t_board WHERE memberid = 'user0077';

EXPLAIN
SELECT * FROM t_board WHERE memberid = 'user0077';
-- Seq Scan on t_board  → 처음부터 끝까지 전부 읽음

-- 2) 인덱스 만들기 -----------------------------------------
CREATE INDEX idx_board_memberid ON t_board(memberid);

-- 3) 같은 쿼리 다시 실행 ------------------------------------
EXPLAIN
SELECT * FROM t_board WHERE memberid = 'user0077';
-- Bitmap Index Scan on idx_board_memberid  → 인덱스 사용
-- rows = 약 100

-- (참고) 실제 걸린 시간까지 보기 : EXPLAIN ANALYZE
EXPLAIN ANALYZE
SELECT * FROM t_board WHERE memberid = 'user0077';

-- 4) PK 검색은 원래 빠르다 ----------------------------------
EXPLAIN SELECT * FROM t_board WHERE bnum = 50000;
-- Index Scan using t_board_pkey  (PK 인덱스 이름은 자동으로 테이블명_pkey)

-- 5) 복합 인덱스 : "질문 게시판 최신글 10개" -------------------
EXPLAIN
SELECT * FROM t_board
WHERE category = '질문'
ORDER BY regdate DESC
LIMIT 10;
-- Seq Scan + Sort  (전부 읽고 따로 정렬)

CREATE INDEX idx_board_cat_reg ON t_board(category, regdate);

EXPLAIN
SELECT * FROM t_board
WHERE category = '질문'
ORDER BY regdate DESC
LIMIT 10;
-- Index Scan Backward using idx_board_cat_reg
-- Sort 사라짐 → 인덱스가 이미 정렬되어 있으니까
