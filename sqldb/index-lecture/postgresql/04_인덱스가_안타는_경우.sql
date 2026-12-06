-- =========================================================
-- [PostgreSQL 실습 04] 인덱스가 있어도 안 쓰이는 경우
--   03번 실습 후 실행
--   나쁜 예 → Seq Scan   /   좋은 예 → Index Scan 또는 Bitmap Index Scan
-- =========================================================
SET search_path TO indexdb;

CREATE INDEX idx_board_regdate ON t_board(regdate);
-- LIKE 'abc%' 검색용 인덱스는 text_pattern_ops 를 붙여서 만든다 (PostgreSQL 특징)
CREATE INDEX idx_board_title ON t_board(title text_pattern_ops);

-- 1) 컬럼에 함수를 씌움 --------------------------------------
EXPLAIN SELECT * FROM t_board WHERE TO_CHAR(regdate, 'YYYY-MM') = '2026-11';   -- X
EXPLAIN SELECT * FROM t_board WHERE regdate >= '2026-11-01'
                               AND regdate <  '2026-12-01';                  -- O
-- 컬럼은 그대로 두고 값 쪽을 바꾼다!

-- 2) LIKE 가 % 로 시작 ---------------------------------------
EXPLAIN SELECT * FROM t_board WHERE title LIKE '%제목 777';            -- X
EXPLAIN SELECT * FROM t_board WHERE title LIKE '게시글 제목 777%';      -- O

-- 3) 자료형이 다름 ---------------------------------------------
-- SELECT * FROM t_board WHERE memberid = 77;
--   → PostgreSQL 은 아예 에러가 난다 (operator does not exist: character varying = integer)
--     MySQL 은 에러 없이 실행되지만 인덱스를 못 쓴다
EXPLAIN SELECT * FROM t_board WHERE memberid = 'user0077';            -- O

-- 4) 복합 인덱스의 첫 번째 컬럼이 없음 -------------------------
--    idx_board_cat_reg (category, regdate)
DROP INDEX idx_board_regdate;              -- 단독 인덱스 잠시 제거
EXPLAIN SELECT * FROM t_board WHERE category = '질문'
                               AND regdate >= NOW() - INTERVAL '30 days';   -- O
--   Bitmap Index Scan on idx_board_cat_reg (cost=0.00..41 ...)   → 필요한 부분만 읽음
EXPLAIN SELECT * FROM t_board WHERE regdate >= NOW() - INTERVAL '30 days';  -- △
--   Bitmap Index Scan on idx_board_cat_reg (cost=0.00..1106 ...) → 인덱스를 처음부터 끝까지 훑음
-- ※ MySQL 은 이 경우 인덱스를 아예 못 쓴다 (type = ALL).
--   PostgreSQL 은 인덱스 이름이 보이지만 cost 가 약 27배 → 제대로 쓰는 게 아니다.
--   원칙은 같다 : 복합 인덱스는 첫 번째 컬럼부터 조건에 넣는다!

-- 정리 (다음 실습 문제를 위해 원래대로)
DROP INDEX idx_board_title;
