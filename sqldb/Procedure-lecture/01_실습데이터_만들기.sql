-- =========================================================
-- [실습 01] 실습 데이터 만들기  (MySQL 8.0)
--   상품 6개 / 학생 5명  (아주 적게!)
--   ※ 파일 전체를 한 번에 실행 (Workbench: Ctrl+Shift+Enter)
--   ※ 실습이 꼬이면 이 파일을 다시 실행하면 처음 상태로 돌아간다.
-- =========================================================
DROP DATABASE IF EXISTS procdb;   -- 있으면 지우고
CREATE DATABASE procdb;           -- 새로 만들기
USE procdb;                       -- 사용할 DB 선택

-- 1. 상품 테이블 ------------------------------------------------
CREATE TABLE t_product (
    pid    INT PRIMARY KEY AUTO_INCREMENT,  -- 상품 번호 (자동 증가)
    pname  VARCHAR(30) NOT NULL,            -- 상품 이름
    price  INT NOT NULL,                    -- 가격
    stock  INT NOT NULL                     -- 재고 수량
);

INSERT INTO t_product (pname, price, stock) VALUES
('키보드',   30000, 10),
('마우스',   15000, 20),
('모니터',  200000,  5),
('USB메모리', 8000, 50),
('헤드셋',   45000,  0),   -- 재고 0개 (품절)
('웹캠',     60000,  3);

-- 2. 학생 점수 테이블 ---------------------------------------------
CREATE TABLE t_student (
    sid    INT PRIMARY KEY,                 -- 학번
    sname  VARCHAR(20) NOT NULL,            -- 이름
    score  INT NOT NULL                     -- 점수
);

INSERT INTO t_student VALUES
(1, '김자바', 95),
(2, '이디비', 82),
(3, '박스프링', 74),
(4, '최리액트', 60),
(5, '정파이썬', 88);

-- 3. 확인 --------------------------------------------------------
SELECT * FROM t_product;   -- 6행
SELECT * FROM t_student;   -- 5행
