-- =========================================================
-- [실습 01] 실습 데이터 만들기  (MySQL 8.0)
--   회원 1,000명 / 게시글 100,000건  (몇 초면 끝남)
-- =========================================================
DROP DATABASE IF EXISTS indexdb;
CREATE DATABASE indexdb;
USE indexdb;

-- 회원
CREATE TABLE t_member (
    memberid  VARCHAR(20) PRIMARY KEY,
    name      VARCHAR(30) NOT NULL,
    email     VARCHAR(50)
);

-- 게시글 (인덱스는 PK 하나뿐)
CREATE TABLE t_board (
    bnum      INT PRIMARY KEY AUTO_INCREMENT,
    title     VARCHAR(100) NOT NULL,
    category  VARCHAR(10)  NOT NULL,   -- 자유 / 질문 / 공지
    regdate   DATETIME     NOT NULL,
    memberid  VARCHAR(20)  NOT NULL
);

-- 재귀 CTE 반복 횟수 한도 늘리기 (기본 1000)
SET SESSION cte_max_recursion_depth = 100000;

-- 회원 1,000명 : user0001 ~ user1000
INSERT INTO t_member
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 1000
)
SELECT CONCAT('user', LPAD(n, 4, '0')),
       CONCAT('회원', n),
       CONCAT('user', n, '@test.com')
FROM seq;

-- 게시글 100,000건 : 작성자, 분류, 날짜는 랜덤
INSERT INTO t_board (title, category, regdate, memberid)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 100000
)
SELECT CONCAT('게시글 제목 ', n),
       ELT(1 + FLOOR(RAND() * 3), '자유', '질문', '공지'),
       NOW() - INTERVAL FLOOR(RAND() * 365) DAY,
       CONCAT('user', LPAD(1 + FLOOR(RAND() * 1000), 4, '0'))
FROM seq;

-- 통계 정보 갱신
ANALYZE TABLE t_member, t_board;

-- 확인
SELECT COUNT(*) FROM t_member;   -- 1000
SELECT COUNT(*) FROM t_board;    -- 100000
SELECT * FROM t_board LIMIT 5;
