-- =========================================================
-- [실습 03] 매개변수 : IN (값을 받기) / OUT (값을 돌려주기)
--   02번 실행 후 실행
--   매개변수 이름은 컬럼 이름과 헷갈리지 않게 p_ 로 시작한다.
-- =========================================================
USE procdb;

-- 1) IN 매개변수 1개 : 가격 이상인 상품 조회 -------------------------
DROP PROCEDURE IF EXISTS sp_product_over;

DELIMITER $$
CREATE PROCEDURE sp_product_over(IN p_price INT)   -- Java: void over(int p_price)
BEGIN
    SELECT * FROM t_product
    WHERE price >= p_price;                         -- 받은 값으로 조건 걸기
END $$
DELIMITER ;

CALL sp_product_over(30000);   -- 3만원 이상 : 키보드, 모니터, 헤드셋, 웹캠
CALL sp_product_over(100000);  -- 10만원 이상 : 모니터


-- 2) IN 매개변수 3개 : 상품 등록 (INSERT) ---------------------------
DROP PROCEDURE IF EXISTS sp_product_add;

DELIMITER $$
CREATE PROCEDURE sp_product_add(
    IN p_name  VARCHAR(30),     -- 상품 이름
    IN p_price INT,             -- 가격
    IN p_stock INT              -- 재고
)
BEGIN
    INSERT INTO t_product (pname, price, stock)
    VALUES (p_name, p_price, p_stock);              -- 받은 값 3개로 INSERT
END $$
DELIMITER ;

CALL sp_product_add('스피커', 35000, 7);   -- 순서대로 이름, 가격, 재고
SELECT * FROM t_product;                    -- 7번 스피커가 추가됨


-- 3) OUT 매개변수 : 상품 개수를 돌려받기 -----------------------------
DROP PROCEDURE IF EXISTS sp_product_count;

DELIMITER $$
CREATE PROCEDURE sp_product_count(OUT p_cnt INT)   -- Java: int count() 의 return 과 비슷
BEGIN
    SELECT COUNT(*) INTO p_cnt                      -- 조회 결과를 p_cnt 에 담는다
    FROM t_product;
END $$
DELIMITER ;

CALL sp_product_count(@cnt);   -- OUT 자리에는 @변수 를 넣어 결과를 받는다
SELECT @cnt AS 상품수;          -- 7


-- 4) IN + OUT 같이 쓰기 : 상품 번호를 주면 이름과 가격을 돌려받기 ------
DROP PROCEDURE IF EXISTS sp_product_info;

DELIMITER $$
CREATE PROCEDURE sp_product_info(
    IN  p_pid   INT,             -- 받을 값 : 상품 번호
    OUT p_name  VARCHAR(30),     -- 돌려줄 값 1 : 이름
    OUT p_price INT              -- 돌려줄 값 2 : 가격
)
BEGIN
    SELECT pname, price INTO p_name, p_price   -- 컬럼 2개를 변수 2개에 순서대로
    FROM t_product
    WHERE pid = p_pid;
END $$
DELIMITER ;

CALL sp_product_info(3, @name, @price);   -- 3번 상품
SELECT @name, @price;                     -- 모니터, 200000
