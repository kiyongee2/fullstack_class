-- =========================================================
-- [PostgreSQL 실습 06] 실습 정답
-- =========================================================
SET search_path TO indexdb;

-- [정답 1]
EXPLAIN SELECT * FROM t_member WHERE email = 'user123@test.com';   -- Seq Scan
CREATE UNIQUE INDEX uk_member_email ON t_member(email);             -- 이메일은 중복 없음 → UNIQUE
EXPLAIN SELECT * FROM t_member WHERE email = 'user123@test.com';   -- Index Scan using uk_member_email


-- [정답 2] 컬럼(regdate)에 DATE() 함수를 씌웠기 때문.
--          컬럼은 그대로 두고 범위로 바꾼다.
CREATE INDEX idx_board_regdate ON t_board(regdate);
EXPLAIN SELECT * FROM t_board
WHERE regdate >= '2026-11-30' AND regdate < '2026-12-01';           -- Index Scan (또는 Bitmap)


-- [정답 3] 첫 번째 쿼리.
--          복합 인덱스 (category, regdate) 는 첫 컬럼 category 가 조건에 있어야
--          필요한 부분만 읽는다. 두 번째 쿼리는 인덱스 전체를 훑는다 (cost 가 수십 배).
DROP INDEX idx_board_regdate;              -- 단독 인덱스 제거 후 확인
EXPLAIN SELECT * FROM t_board WHERE category = '공지' AND regdate >= NOW() - INTERVAL '30 days';  -- cost 약 40
EXPLAIN SELECT * FROM t_board WHERE regdate >= NOW() - INTERVAL '30 days';                       -- cost 약 1100


-- [정답 4] memberid 는 문자(VARCHAR) 컬럼이라 숫자와 비교할 수 없다.
--          (MySQL 은 에러 없이 실행되지만 인덱스를 못 쓴다)
EXPLAIN SELECT * FROM t_board WHERE memberid = 'user0500';          -- Bitmap Index Scan


-- 실습 끝나면 정리
-- DROP SCHEMA indexdb CASCADE;
