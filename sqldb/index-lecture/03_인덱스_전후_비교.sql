-- =========================================================
-- [실습 03] 인덱스 만들기 전/후 비교
--   EXPLAIN 에서 볼 것 :  type  /  key  /  rows
-- =========================================================
USE indexdb;

-- 1) 인덱스 없이 검색 ---------------------------------------
SELECT * FROM t_board WHERE memberid = 'user0077';

EXPLAIN
SELECT * FROM t_board WHERE memberid = 'user0077';
-- type = ALL   → 처음부터 끝까지 전부 읽음 (Full Table Scan)
-- key  = NULL  → 사용한 인덱스 없음
-- rows = 약 100000

-- 2) 인덱스 만들기 -----------------------------------------
CREATE INDEX idx_board_memberid ON t_board(memberid);

SHOW INDEX FROM t_board;

-- 3) 같은 쿼리 다시 실행 ------------------------------------
SELECT * FROM t_board WHERE memberid = 'user0077';

EXPLAIN
SELECT * FROM t_board WHERE memberid = 'user0077';
-- type = ref                  → 인덱스로 바로 찾아감
-- key  = idx_board_memberid
-- rows = 약 100                → 1000배 적게 읽음

-- (참고) 실제 걸린 시간까지 보기 : EXPLAIN ANALYZE
EXPLAIN ANALYZE
SELECT * FROM t_board WHERE memberid = 'user0077';

-- 4) PK 검색은 원래 빠르다 ----------------------------------
EXPLAIN SELECT * FROM t_board WHERE bnum = 50000;
-- type = const, key = PRIMARY, rows = 1

-- 5) 복합 인덱스 : "질문 게시판 최신글 10개" -------------------
EXPLAIN
SELECT * FROM t_board
WHERE category = '질문'
ORDER BY regdate DESC
LIMIT 10;
-- type = ALL, Extra = Using filesort (전부 읽고 따로 정렬)

CREATE INDEX idx_board_cat_reg ON t_board(category, regdate);

EXPLAIN
SELECT * FROM t_board
WHERE category = '질문'
ORDER BY regdate DESC
LIMIT 10;
-- type = ref, key = idx_board_cat_reg
-- Using filesort 사라짐 → 인덱스가 이미 정렬되어 있으니까

-- 6) 인덱스 삭제 문법 (지금은 실행하지 말 것)
-- DROP INDEX idx_board_memberid ON t_board;
