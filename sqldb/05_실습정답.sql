-- =========================================================
-- [실습 05] 실습 정답
-- =========================================================
USE indexdb;

-- [정답 1]
EXPLAIN SELECT * FROM t_member WHERE email = 'user123@test.com';   -- ALL
CREATE UNIQUE INDEX uk_member_email ON t_member(email);             -- 이메일은 중복 없음 → UNIQUE
EXPLAIN SELECT * FROM t_member WHERE email = 'user123@test.com';   -- const


-- [정답 2] 컬럼(regdate)에 DATE() 함수를 씌웠기 때문.
--          컬럼은 그대로 두고 범위로 바꾼다.
CREATE INDEX idx_board_regdate ON t_board(regdate);
EXPLAIN SELECT * FROM t_board
WHERE regdate >= '2026-11-30' AND regdate < '2026-12-01';           -- range


-- [정답 3] 첫 번째 쿼리.
--          복합 인덱스 (category, regdate) 는 첫 컬럼 category 가 조건에 있어야 쓴다.
DROP INDEX idx_board_regdate ON t_board;   -- 단독 인덱스 제거 후 확인
EXPLAIN SELECT * FROM t_board WHERE category = '공지' AND regdate >= '2026-11-01';  -- range
EXPLAIN SELECT * FROM t_board WHERE regdate >= '2026-11-01';                       -- ALL


-- [정답 4] memberid 는 문자(VARCHAR) 컬럼이라 문자로 비교해야 한다.
EXPLAIN SELECT * FROM t_board WHERE memberid = 'user0500';          -- ref


-- 실습 끝나면 정리
-- DROP DATABASE indexdb;
