-- =========================================================
-- [실습 07] PostgreSQL 로 같은 프로시저 만들기  (PostgreSQL 14 이상)
--   01~04 (MySQL) 와 같은 내용을 PostgreSQL 문법으로 바꾼 것
--   ※ pgAdmin : procdb 데이터베이스를 만든 뒤 procdb 에서 Query Tool 을 열고
--              파일 전체 실행 F5  (선택한 부분만 실행도 F5)
--   ※ psql    : \c procdb  →  \i 07_PostgreSQL_프로시저.sql
--   ※ RAISE NOTICE 로 출력한 글은 pgAdmin 의 [Messages] 탭에 나온다.
-- =========================================================
-- CREATE DATABASE procdb;   -- 처음 한 번만 (PostgreSQL 은 USE 가 없다 → procdb 에 접속해서 실행)

-- 1. 실습 데이터 (01번과 같은 데이터) --------------------------------
DROP TABLE IF EXISTS t_product CASCADE;   -- CASCADE : 이 테이블을 쓰는 함수(8번)도 같이 삭제
DROP TABLE IF EXISTS t_student;

CREATE TABLE t_product (
    pid    SERIAL PRIMARY KEY,            -- MySQL 의 AUTO_INCREMENT 대신 SERIAL
    pname  VARCHAR(30) NOT NULL,          -- 상품 이름
    price  INT NOT NULL,                  -- 가격
    stock  INT NOT NULL                   -- 재고
);

INSERT INTO t_product (pname, price, stock) VALUES
('키보드',   30000, 10),
('마우스',   15000, 20),
('모니터',  200000,  5),
('USB메모리', 8000, 50),
('헤드셋',   45000,  0),
('웹캠',     60000,  3);

CREATE TABLE t_student (
    sid    INT PRIMARY KEY,               -- 학번
    sname  VARCHAR(20) NOT NULL,          -- 이름
    score  INT NOT NULL                   -- 점수
);

INSERT INTO t_student VALUES
(1, '김자바', 95), (2, '이디비', 82), (3, '박스프링', 74),
(4, '최리액트', 60), (5, '정파이썬', 88);


-- 2. 가장 간단한 프로시저 (02번 sp_hello) -----------------------------
--    DELIMITER 가 없다! 본문 전체를 $$ ... $$ 로 감싼다.
CREATE OR REPLACE PROCEDURE sp_hello()   -- OR REPLACE : 있으면 덮어쓰기 (DROP 필요 없음)
LANGUAGE plpgsql                         -- 프로시저 언어 지정 (필수)
AS $$                                    -- 본문 시작
BEGIN
    RAISE NOTICE '안녕하세요, 프로시저!';  -- 화면 출력 (Java 의 System.out.println)
END;
$$;                                      -- 본문 끝

CALL sp_hello();                         -- 실행은 MySQL 과 똑같이 CALL


-- 3. IN 매개변수 : 상품 등록 (03번 sp_product_add) ---------------------
CREATE OR REPLACE PROCEDURE sp_product_add(
    IN p_name  VARCHAR,                  -- 상품 이름
    IN p_price INT,                      -- 가격
    IN p_stock INT                       -- 재고
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO t_product (pname, price, stock)
    VALUES (p_name, p_price, p_stock);
END;
$$;

CALL sp_product_add('스피커', 35000, 7);
SELECT * FROM t_product;                 -- 7번 스피커 추가됨


-- 4. OUT 매개변수 : 상품 개수 (03번 sp_product_count) ------------------
CREATE OR REPLACE PROCEDURE sp_product_count(OUT p_cnt INT)
LANGUAGE plpgsql
AS $$
BEGIN
    SELECT COUNT(*) INTO p_cnt FROM t_product;   -- 결과를 p_cnt 에 담기
END;
$$;

CALL sp_product_count(NULL);   -- @변수 대신 NULL 을 넣으면 결과가 표로 바로 나온다 → p_cnt = 7


-- 5. 변수 + IF : 재고 확인 (04번 sp_stock_check) -----------------------
CREATE OR REPLACE PROCEDURE sp_stock_check(IN p_pid INT)
LANGUAGE plpgsql
AS $$
DECLARE                                  -- 변수 선언은 BEGIN 위에 따로
    v_stock INT;
BEGIN
    SELECT stock INTO v_stock FROM t_product WHERE pid = p_pid;

    IF v_stock > 0 THEN
        RAISE NOTICE '구매 가능';
    ELSE
        RAISE NOTICE '품절';
    END IF;
END;
$$;

CALL sp_stock_check(1);   -- 구매 가능
CALL sp_stock_check(5);   -- 품절


-- 6. IF ~ ELSIF : 학점 (04번 sp_grade) ---------------------------------
CREATE OR REPLACE PROCEDURE sp_grade(IN p_sid INT)
LANGUAGE plpgsql
AS $$
DECLARE
    v_score INT;
    v_grade CHAR(1);
BEGIN
    SELECT score INTO v_score FROM t_student WHERE sid = p_sid;

    IF v_score >= 90 THEN
        v_grade := 'A';                  -- SET 대신 :=
    ELSIF v_score >= 80 THEN             -- MySQL 은 ELSEIF, PostgreSQL 은 ELSIF !
        v_grade := 'B';
    ELSIF v_score >= 70 THEN
        v_grade := 'C';
    ELSE
        v_grade := 'F';
    END IF;

    RAISE NOTICE '학번 %, 점수 %, 학점 %', p_sid, v_score, v_grade;   -- % 자리에 값이 순서대로
END;
$$;

CALL sp_grade(1);   -- 학번 1, 점수 95, 학점 A
CALL sp_grade(3);   -- 학번 3, 점수 74, 학점 C


-- 7. WHILE : 1부터 n까지 합 (04번 sp_sum) -----------------------------
CREATE OR REPLACE PROCEDURE sp_sum(IN p_n INT)
LANGUAGE plpgsql
AS $$
DECLARE
    i     INT := 1;                      -- DEFAULT 대신 := 로 초기값
    v_sum INT := 0;
BEGIN
    WHILE i <= p_n LOOP                  -- MySQL : WHILE ... DO
        v_sum := v_sum + i;
        i := i + 1;
    END LOOP;                            -- MySQL : END WHILE

    RAISE NOTICE '합계 = %', v_sum;
END;
$$;

CALL sp_sum(10);    -- 합계 = 55


-- 8. (참고) 조회 결과를 "표"로 받고 싶으면 → FUNCTION 사용 -------------
--    PostgreSQL 프로시저는 MySQL 처럼 SELECT 결과를 바로 보여 주지 못한다.
CREATE OR REPLACE FUNCTION fn_product_over(p_price INT)
RETURNS SETOF t_product                  -- t_product 행 여러 개를 돌려준다
LANGUAGE sql
AS $$
    SELECT * FROM t_product WHERE price >= p_price;
$$;

SELECT * FROM fn_product_over(30000);    -- 함수는 CALL 이 아니라 SELECT 로 부른다


-- 9. 확인 / 삭제 --------------------------------------------------------
-- 목록 : pgAdmin 왼쪽  procdb → Schemas → public → Procedures
-- psql : \df
SELECT proname FROM pg_proc WHERE proname LIKE 'sp\_%';   -- 만든 프로시저 이름 목록

DROP PROCEDURE IF EXISTS sp_hello;       -- 삭제는 MySQL 과 같다
