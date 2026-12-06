-- =========================================================
-- [실습 04] 변수(DECLARE) / 조건문(IF) / 반복문(WHILE)
--   03번 실행 후 실행
-- =========================================================
USE procdb;

-- 1) DECLARE 변수 : 선언 → 값 넣기 → 출력 ---------------------------
DROP PROCEDURE IF EXISTS sp_var;

DELIMITER $$
CREATE PROCEDURE sp_var()
BEGIN
    DECLARE v_name  VARCHAR(20) DEFAULT '홍길동';   -- String v_name = "홍길동";
    DECLARE v_age   INT;                            -- int v_age;  (기본값 NULL)
    DECLARE v_price INT;

    SET v_age = 20;                                 -- v_age = 20;

    SELECT price INTO v_price                       -- 조회 결과를 변수에 저장
    FROM t_product WHERE pid = 1;                   -- 1번 상품(키보드) 가격

    SELECT v_name, v_age, v_price;                  -- 홍길동, 20, 30000
END $$
DELIMITER ;

CALL sp_var();


-- 2) IF ~ ELSE : 재고 확인 ------------------------------------------
DROP PROCEDURE IF EXISTS sp_stock_check;

DELIMITER $$
CREATE PROCEDURE sp_stock_check(IN p_pid INT)
BEGIN
    DECLARE v_stock INT;

    SELECT stock INTO v_stock FROM t_product WHERE pid = p_pid;

    IF v_stock > 0 THEN                    -- if (v_stock > 0) {
        SELECT '구매 가능' AS 결과;
    ELSE                                   -- } else {
        SELECT '품절' AS 결과;
    END IF;                                -- }
END $$
DELIMITER ;

CALL sp_stock_check(1);   -- 키보드(재고 10) → 구매 가능
CALL sp_stock_check(5);   -- 헤드셋(재고 0)  → 품절


-- 3) IF ~ ELSEIF : 점수로 학점 구하기 --------------------------------
DROP PROCEDURE IF EXISTS sp_grade;

DELIMITER $$
CREATE PROCEDURE sp_grade(IN p_sid INT)
BEGIN
    DECLARE v_score INT;
    DECLARE v_grade CHAR(1);

    SELECT score INTO v_score FROM t_student WHERE sid = p_sid;

    IF v_score >= 90 THEN            -- if
        SET v_grade = 'A';
    ELSEIF v_score >= 80 THEN        -- else if   (ELSE IF 아님! 붙여 쓴다)
        SET v_grade = 'B';
    ELSEIF v_score >= 70 THEN
        SET v_grade = 'C';
    ELSE                             -- else
        SET v_grade = 'F';
    END IF;

    SELECT p_sid AS 학번, v_score AS 점수, v_grade AS 학점;
END $$
DELIMITER ;

CALL sp_grade(1);   -- 95점 → A
CALL sp_grade(3);   -- 74점 → C
CALL sp_grade(4);   -- 60점 → F


-- 4) WHILE : 1부터 n까지 더하기 ---------------------------------------
DROP PROCEDURE IF EXISTS sp_sum;

DELIMITER $$
CREATE PROCEDURE sp_sum(IN p_n INT)
BEGIN
    DECLARE i     INT DEFAULT 1;      -- int i = 1;
    DECLARE v_sum INT DEFAULT 0;      -- int sum = 0;

    WHILE i <= p_n DO                 -- while (i <= n) {
        SET v_sum = v_sum + i;        --     sum += i;
        SET i = i + 1;                --     i++;     ← 빠뜨리면 무한 반복!
    END WHILE;                        -- }

    SELECT p_n AS n, v_sum AS 합계;
END $$
DELIMITER ;

CALL sp_sum(10);    -- 55
CALL sp_sum(100);   -- 5050


-- 5) WHILE + INSERT : 테스트 학생 n명 한 번에 넣기 -------------------
DROP PROCEDURE IF EXISTS sp_add_students;

DELIMITER $$
CREATE PROCEDURE sp_add_students(IN p_n INT)
BEGIN
    DECLARE i INT DEFAULT 1;

    WHILE i <= p_n DO
        INSERT INTO t_student VALUES (
            100 + i,                     -- 학번 101, 102, 103 ...
            CONCAT('테스트', i),          -- 테스트1, 테스트2 ...
            50 + i * 10                  -- 점수 60, 70, 80 ...
        );
        SET i = i + 1;
    END WHILE;
END $$
DELIMITER ;

CALL sp_add_students(3);     -- 3명 추가
SELECT * FROM t_student;     -- 101 테스트1 60 / 102 테스트2 70 / 103 테스트3 80

DELETE FROM t_student WHERE sid > 100;   -- 테스트 학생 정리 (05번 실습을 위해)
