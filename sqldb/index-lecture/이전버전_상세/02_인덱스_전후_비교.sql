-- =====================================================================
-- [인덱스 실습 02] 인덱스 만들기 전/후 속도 비교 + EXPLAIN 읽기
--   먼저 01_실습데이터_만들기.sql 을 실행해 두어야 한다.
--   Workbench 하단 Output 창의 Duration(실행 시간)을 꼭 같이 볼 것!
-- =====================================================================
USE indexdb;

-- ---------------------------------------------------------------------
-- STEP 1. 인덱스 없이 검색 : "user00777 회원이 쓴 글 목록"
-- ---------------------------------------------------------------------
SELECT * FROM t_board WHERE memberid = 'user00777';      -- 약 0.3~0.5초

EXPLAIN
SELECT * FROM t_board WHERE memberid = 'user00777';
--  type = ALL        → 테이블 전체(Full Table Scan)를 읽는다
--  key  = NULL       → 사용한 인덱스 없음
--  rows = 약 100만   → 100만 행을 읽어야 한다고 예상

-- 실제 걸린 시간까지 보고 싶으면 EXPLAIN ANALYZE (MySQL 8.0.18+)
EXPLAIN ANALYZE
SELECT * FROM t_board WHERE memberid = 'user00777';
--  -> Table scan on t_board ... rows=1e+6   : 100만 행을 다 읽고
--  -> Filter ...                rows=약 100  : 그중 100개만 남김

-- ---------------------------------------------------------------------
-- STEP 2. 인덱스 만들기
--   문법: CREATE INDEX 인덱스이름 ON 테이블(컬럼);
--   이름 규칙(관례): idx_테이블_컬럼
-- ---------------------------------------------------------------------
CREATE INDEX idx_board_memberid ON t_board(memberid);   -- 100만 건이라 몇 초 걸림

SHOW INDEX FROM t_board;      -- PRIMARY + idx_board_memberid 두 개

-- ---------------------------------------------------------------------
-- STEP 3. 같은 쿼리를 다시 실행
-- ---------------------------------------------------------------------
SELECT * FROM t_board WHERE memberid = 'user00777';      -- 0.00x초 !!

EXPLAIN
SELECT * FROM t_board WHERE memberid = 'user00777';
--  type = ref                 → 인덱스로 같은 값을 찾아감
--  key  = idx_board_memberid  → 방금 만든 인덱스를 사용
--  rows = 약 100              → 100행만 읽으면 된다

EXPLAIN ANALYZE
SELECT * FROM t_board WHERE memberid = 'user00777';
--  -> Index lookup on t_board using idx_board_memberid ... actual time=0.0x..0.x

-- ---------------------------------------------------------------------
-- STEP 4. PK(클러스터드 인덱스) 검색은 원래부터 빠르다
-- ---------------------------------------------------------------------
EXPLAIN SELECT * FROM t_board WHERE bnum = 500000;
--  type = const, key = PRIMARY, rows = 1   → 가장 빠른 접근 방식

-- ---------------------------------------------------------------------
-- STEP 5. 범위 검색 + 정렬 : "최근 1주일 글을 최신순으로"
-- ---------------------------------------------------------------------
EXPLAIN
SELECT bnum, title, regdate FROM t_board
WHERE regdate >= NOW() - INTERVAL 7 DAY
ORDER BY regdate DESC;
--  type = ALL, Extra = Using where; Using filesort  (전체 읽고 따로 정렬)

CREATE INDEX idx_board_regdate ON t_board(regdate);

EXPLAIN
SELECT bnum, title, regdate FROM t_board
WHERE regdate >= NOW() - INTERVAL 7 DAY
ORDER BY regdate DESC;
--  type = range, key = idx_board_regdate
--  Extra 에서 Using filesort 가 사라짐 → 인덱스가 이미 정렬되어 있기 때문
--  (Backward index scan : 인덱스를 거꾸로 읽어서 DESC 정렬)

-- ---------------------------------------------------------------------
-- STEP 6. (MySQL 8.0) 인덱스를 지우지 않고 잠시 "안 보이게" 하기
--   운영 DB에서 "이 인덱스 지워도 될까?"를 안전하게 시험할 때 쓴다.
-- ---------------------------------------------------------------------
ALTER TABLE t_board ALTER INDEX idx_board_memberid INVISIBLE;
EXPLAIN SELECT * FROM t_board WHERE memberid = 'user00777';   -- 다시 type = ALL
ALTER TABLE t_board ALTER INDEX idx_board_memberid VISIBLE;
EXPLAIN SELECT * FROM t_board WHERE memberid = 'user00777';   -- 다시 type = ref

-- 인덱스 삭제 문법 (지금은 실행하지 말 것. 03번 실습에서 계속 사용)
-- DROP INDEX idx_board_memberid ON t_board;
