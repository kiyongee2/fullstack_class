-- =========================================================
-- [실습 01] 실습 데이터 만들기  (MySQL 8.0)
--   회원 1,000명 / 게시글 100,000건
--   방법 : 프로시저 안에서 WHILE 반복문으로 i 를 1씩 늘리며 INSERT
--   ※ 파일 전체를 한 번에 실행 (Workbench: Ctrl+Shift+Enter / HeidiSQL: F9)
-- =========================================================
DROP DATABASE IF EXISTS indexdb;
CREATE DATABASE indexdb;
USE indexdb;

-- 1. 테이블 만들기 (인덱스는 PK 하나뿐) -------------------------
CREATE TABLE t_member (
    memberid  VARCHAR(20) PRIMARY KEY,
    name      VARCHAR(30) NOT NULL,
    email     VARCHAR(50)
);

CREATE TABLE t_board (
    bnum      INT PRIMARY KEY AUTO_INCREMENT,
    title     VARCHAR(100) NOT NULL,
    category  VARCHAR(10)  NOT NULL,   -- 자유 / 질문 / 공지
    regdate   DATETIME     NOT NULL,
    memberid  VARCHAR(20)  NOT NULL
);

-- 2. 데이터 넣는 프로시저 만들기 ---------------------------------
--    DELIMITER : 프로시저 안의 ; 때문에 끝 표시를 잠시 $$ 로 바꾼다
DELIMITER $$

CREATE PROCEDURE make_data()
BEGIN
    DECLARE i INT DEFAULT 1;          -- 반복 변수 i = 1

    START TRANSACTION;                -- 한 번에 저장해서 빠르게

    -- 회원 1,000명 : user0001 ~ user1000
    WHILE i <= 1000 DO
        INSERT INTO t_member VALUES (
            CONCAT('user', LPAD(i, 4, '0')),      -- user0001
            CONCAT('회원', i),                     -- 회원1
            CONCAT('user', i, '@test.com')         -- user1@test.com
        );
        SET i = i + 1;
    END WHILE;

    -- 게시글 100,000건
    SET i = 1;
    WHILE i <= 100000 DO
        INSERT INTO t_board (title, category, regdate, memberid) VALUES (
            CONCAT('게시글 제목 ', i),                                -- 게시글 제목 1
            ELT(FLOOR(RAND() * 3) + 1, '자유', '질문', '공지'),        -- 3개 중 랜덤
            NOW() - INTERVAL FLOOR(RAND() * 365) DAY,                -- 최근 1년 중 랜덤 날짜
            CONCAT('user', LPAD(FLOOR(RAND() * 1000) + 1, 4, '0'))  -- 회원 1000명 중 랜덤
        );
        SET i = i + 1;
    END WHILE;

    COMMIT;
END $$

DELIMITER ;

-- 3. 프로시저 실행 (PC에 따라 10초 ~ 1분) ---------------------------
CALL make_data();

-- 4. 확인 -------------------------------------------------------
SELECT COUNT(*) FROM t_member;   -- 1000
SELECT COUNT(*) FROM t_board;    -- 100000
SELECT * FROM t_board LIMIT 5;

ANALYZE TABLE t_member, t_board; -- 통계 정보 갱신
