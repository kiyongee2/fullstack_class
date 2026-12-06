-- =========================================================
-- [PostgreSQL 실습 02] 인덱스 기본 문법 : 만들기 / 확인 / 삭제
--   01번 실행 후 실행.  끝에서 만든 인덱스는 모두 지우고 끝난다.
-- =========================================================
SET search_path TO indexdb;

-- 생성 (MySQL 과 같음)
CREATE INDEX idx_board_memberid ON t_board(memberid);            -- 단일
CREATE INDEX idx_board_cat_reg  ON t_board(category, regdate);   -- 복합
CREATE UNIQUE INDEX uk_member_email ON t_member(email);          -- 유니크

-- 테이블 만들 때 같이?  → PostgreSQL 은 CREATE TABLE 안에 INDEX 를 못 쓴다.
--                        테이블을 만든 뒤 CREATE INDEX 로 따로 만든다.
CREATE TABLE t_sample (
    id INT PRIMARY KEY,
    name VARCHAR(30)
);
CREATE INDEX idx_sample_name ON t_sample(name);

-- 확인 (MySQL 의 SHOW INDEX FROM t_board; 대신)
SELECT indexname, indexdef FROM pg_indexes WHERE tablename = 't_board';
SELECT indexname, indexdef FROM pg_indexes WHERE tablename = 't_member';
SELECT indexname, indexdef FROM pg_indexes WHERE tablename = 't_sample';
-- psql 에서는  \d t_board  로도 확인 가능

-- 삭제 (MySQL 과 달리 ON 테이블명 이 없다)
DROP INDEX idx_board_memberid;

-- ※ MySQL 의 INVISIBLE(숨기기) 기능은 PostgreSQL 에 없다.

-- 정리 : 다음 실습(03)을 위해 인덱스 없는 처음 상태로 되돌리기
DROP INDEX idx_board_cat_reg;
DROP INDEX uk_member_email;
DROP TABLE t_sample;
