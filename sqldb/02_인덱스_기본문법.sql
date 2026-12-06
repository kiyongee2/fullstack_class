-- =========================================================
-- [실습 02] 인덱스 기본 문법 : 만들기 / 확인 / 삭제
--   01번 실행 후 실행.  끝에서 만든 인덱스는 모두 지우고 끝난다.
-- =========================================================
USE indexdb;

-- 생성
CREATE INDEX idx_board_memberid ON t_board(memberid);            -- 단일
CREATE INDEX idx_board_cat_reg  ON t_board(category, regdate);   -- 복합
CREATE UNIQUE INDEX uk_member_email ON t_member(email);          -- 유니크

-- 테이블 만들 때 같이
CREATE TABLE t_sample (
    id INT PRIMARY KEY,
    name VARCHAR(30),
    INDEX idx_sample_name (name)
);

-- 확인
SHOW INDEX FROM t_board;
SHOW INDEX FROM t_member;
SHOW INDEX FROM t_sample;

-- 삭제
DROP INDEX idx_board_memberid ON t_board;

-- (MySQL 8.0) 지우지 않고 잠시 숨기기 → 지워도 되는지 안전하게 테스트
ALTER TABLE t_board ALTER INDEX idx_board_cat_reg INVISIBLE;
SHOW INDEX FROM t_board;          -- Visible 컬럼 = NO
ALTER TABLE t_board ALTER INDEX idx_board_cat_reg VISIBLE;
SHOW INDEX FROM t_board;          -- Visible 컬럼 = YES

-- 정리 : 다음 실습(03)을 위해 인덱스 없는 처음 상태로 되돌리기
DROP INDEX idx_board_cat_reg ON t_board;
DROP INDEX uk_member_email   ON t_member;
DROP TABLE t_sample;
