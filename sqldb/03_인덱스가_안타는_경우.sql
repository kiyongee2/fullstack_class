-- =========================================================
-- [실습 03] 인덱스가 있어도 안 쓰이는 경우
--   02번 실습 후 실행
--   나쁜 예 → type = ALL   /   좋은 예 → ref 또는 range
-- =========================================================
USE indexdb;

CREATE INDEX idx_board_regdate ON t_board(regdate);
CREATE INDEX idx_board_title   ON t_board(title);

-- 1) 컬럼에 함수를 씌움 --------------------------------------
EXPLAIN SELECT * FROM t_board WHERE DATE_FORMAT(regdate, '%Y-%m') = '2026-11';   -- X
EXPLAIN SELECT * FROM t_board WHERE regdate >= '2026-11-01'
                               AND regdate <  '2026-12-01';                    -- O
-- 컬럼은 그대로 두고 값 쪽을 바꾼다!

-- 2) LIKE 가 % 로 시작 ---------------------------------------
EXPLAIN SELECT * FROM t_board WHERE title LIKE '%제목 777';            -- X
EXPLAIN SELECT * FROM t_board WHERE title LIKE '게시글 제목 777%';      -- O

-- 3) 자료형이 다름 (문자 컬럼을 숫자와 비교) --------------------
EXPLAIN SELECT * FROM t_board WHERE memberid = 77;                    -- X
EXPLAIN SELECT * FROM t_board WHERE memberid = 'user0077';            -- O

-- 4) 복합 인덱스의 첫 번째 컬럼이 없음 -------------------------
--    idx_board_cat_reg (category, regdate)
DROP INDEX idx_board_regdate ON t_board;   -- 단독 인덱스 잠시 제거
EXPLAIN SELECT * FROM t_board WHERE category = '질문';                -- O
EXPLAIN SELECT * FROM t_board WHERE regdate >= '2026-12-01';          -- X
-- 전화번호부(성, 이름)에서 '이름'만으로는 못 찾는 것과 같다.

-- 정리 (다음 실습 문제를 위해 원래대로)
DROP INDEX idx_board_title ON t_board;
