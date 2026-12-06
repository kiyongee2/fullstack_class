-- =========================================================
-- [PostgreSQL 실습 05] 실습 문제  (정답 : 06_실습정답.sql)
--   01 → 02 → 03 → 04 실행 후 풀기
--   각 문제마다 EXPLAIN 결과(Seq Scan / Index Scan)를 주석으로 적으세요.
-- =========================================================
SET search_path TO indexdb;

-- [문제 1] 이메일로 회원 찾기가 느리다.
--          알맞은 인덱스를 만들고 EXPLAIN 으로 전/후를 비교하시오.
SELECT * FROM t_member WHERE email = 'user123@test.com';


-- [문제 2] 아래 쿼리는 인덱스를 못 쓴다. 이유를 쓰고 고치시오.
SELECT * FROM t_board WHERE DATE(regdate) = '2026-11-30';


-- [문제 3] 아래 두 쿼리의 EXPLAIN 결과에서 idx_board_cat_reg 의 cost 를 비교하고,
--          어느 쪽이 인덱스를 "제대로" 쓰는지 이유와 함께 쓰시오.
SELECT * FROM t_board WHERE category = '공지' AND regdate >= NOW() - INTERVAL '30 days';
SELECT * FROM t_board WHERE regdate >= NOW() - INTERVAL '30 days';


-- [문제 4] 아래 쿼리는 에러가 난다. 이유를 쓰고 고치시오.
-- SELECT * FROM t_board WHERE memberid = 500;
