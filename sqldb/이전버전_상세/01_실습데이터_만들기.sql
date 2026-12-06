-- =====================================================================
-- [인덱스 실습 01] 실습용 DB와 대량 데이터 만들기  (MySQL 8.0 이상)
--   * 수업에서 쓰던 t_member / t_board 구조를 그대로 가져와
--     회원 1만 명, 게시글 100만 건을 만든다.
--   * 처음에는 일부러 PK 말고는 인덱스를 하나도 만들지 않는다.
--     (그래야 인덱스 전/후 속도 차이를 직접 볼 수 있다)
--   * 실행 시간: 보통 PC 기준 약 10초 ~ 1분
-- =====================================================================

DROP DATABASE IF EXISTS indexdb;
CREATE DATABASE indexdb DEFAULT CHARACTER SET utf8mb4;
USE indexdb;

-- 1. 회원 테이블 ---------------------------------------------------------
CREATE TABLE t_member (
    memberid  VARCHAR(20) PRIMARY KEY,          -- PK = 클러스터드 인덱스
    passwd    VARCHAR(20) NOT NULL,
    name      VARCHAR(30) NOT NULL,
    gender    VARCHAR(10),
    email     VARCHAR(50),
    joindate  TIMESTAMP DEFAULT NOW()
);

-- 2. 게시판 테이블 -------------------------------------------------------
--   주의) 실제 프로젝트에서는 memberid에 FOREIGN KEY를 걸지만,
--         InnoDB는 FK 컬럼에 인덱스를 "자동으로" 만들어 버린다.
--         인덱스 없는 상태를 보여 주기 위해 여기서는 FK를 생략한다.
CREATE TABLE t_board (
    bnum      INT PRIMARY KEY AUTO_INCREMENT,
    title     VARCHAR(100) NOT NULL,
    content   TEXT,
    category  VARCHAR(10) NOT NULL,             -- 공지/자유/질문/정보/후기
    regdate   DATETIME NOT NULL,
    hit       INT DEFAULT 0,
    memberid  VARCHAR(20) NOT NULL
);

-- 3. 재귀 CTE가 깊게 돌 수 있도록 한도 늘리기 (기본값 1000)
SET SESSION cte_max_recursion_depth = 1000000;

-- 4. 회원 10,000명 생성 ----------------------------------------------------
INSERT INTO t_member (memberid, passwd, name, gender, email, joindate)
WITH RECURSIVE seq(n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 10000
)
SELECT CONCAT('user', LPAD(n, 5, '0')),                     -- user00001
       'pw1234!',
       CONCAT(ELT(1 + n % 10, '김','이','박','최','정','강','조','윤','장','임'),
              ELT(1 + n % 7,  '민준','서연','도윤','하은','지호','수아','현우'), n),
       IF(n % 2 = 0, '남자', '여자'),
       CONCAT('user', n, '@test.com'),
       NOW() - INTERVAL FLOOR(RAND() * 1095) DAY
FROM seq;

-- 5. 게시글 1,000,000건 생성 -------------------------------------------------
INSERT INTO t_board (title, content, category, regdate, hit, memberid)
WITH RECURSIVE seq(n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 1000000
)
SELECT CONCAT(ELT(1 + n % 5, '자바', '스프링', 'MySQL', '리액트', '파이썬'),
              ' 공부 기록 ', n),
       CONCAT('게시글 본문입니다. 번호 ', n),
       ELT(1 + FLOOR(RAND() * 5), '공지', '자유', '질문', '정보', '후기'),
       NOW() - INTERVAL FLOOR(RAND() * 3 * 365 * 24 * 60) MINUTE,  -- 최근 3년
       FLOOR(RAND() * 10000),
       CONCAT('user', LPAD(1 + FLOOR(RAND() * 10000), 5, '0'))
FROM seq;

-- 6. 통계 정보 갱신 (옵티마이저가 정확한 행 수를 알도록)
ANALYZE TABLE t_member, t_board;

-- 7. 확인
SELECT COUNT(*) AS 회원수 FROM t_member;
SELECT COUNT(*) AS 게시글수 FROM t_board;
SHOW INDEX FROM t_board;      -- PRIMARY 하나만 보여야 정상
