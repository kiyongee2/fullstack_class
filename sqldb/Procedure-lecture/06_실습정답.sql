-- =========================================================
-- [실습 06] 실습 정답
--   여러 번 실행해도 되도록 DROP PROCEDURE IF EXISTS 를 먼저 둔다.
-- =========================================================
USE procdb;

-- [정답 1] 매개변수 없는 조회 프로시저 ---------------------------------
DROP PROCEDURE IF EXISTS sp_student_list;

DELIMITER $$
CREATE PROCEDURE sp_student_list()
BEGIN
    SELECT * FROM t_student ORDER BY score DESC;   -- 점수 높은 순
END $$
DELIMITER ;

CALL sp_student_list();   -- 김자바 95, 정파이썬 88, 이디비 82 ...


-- [정답 2] IN 매개변수 ---------------------------------------------------
DROP PROCEDURE IF EXISTS sp_student_find;

DELIMITER $$
CREATE PROCEDURE sp_student_find(IN p_sid INT)
BEGIN
    SELECT sname, score FROM t_student
    WHERE sid = p_sid;                 -- 받은 학번으로 찾기
END $$
DELIMITER ;

CALL sp_student_find(2);   -- 이디비, 82


-- [정답 3] OUT 매개변수 --------------------------------------------------
DROP PROCEDURE IF EXISTS sp_student_avg;

DELIMITER $$
CREATE PROCEDURE sp_student_avg(OUT p_avg DECIMAL(5,1))   -- 소수점 1자리
BEGIN
    SELECT AVG(score) INTO p_avg FROM t_student;          -- 평균을 p_avg 에 담기
END $$
DELIMITER ;

CALL sp_student_avg(@avg);
SELECT @avg AS 평균점수;   -- 79.8


-- [정답 4] IN 2개 + IF ---------------------------------------------------
DROP PROCEDURE IF EXISTS sp_order;

DELIMITER $$
CREATE PROCEDURE sp_order(IN p_pid INT, IN p_qty INT)
BEGIN
    DECLARE v_stock INT;                                    -- 현재 재고

    SELECT stock INTO v_stock FROM t_product WHERE pid = p_pid;

    IF v_stock >= p_qty THEN                                -- 재고가 충분하면
        UPDATE t_product SET stock = stock - p_qty          -- 재고 줄이기
        WHERE pid = p_pid;
        SELECT '주문 완료' AS 결과;
    ELSE                                                    -- 부족하면
        SELECT '재고 부족' AS 결과;
    END IF;
END $$
DELIMITER ;

CALL sp_order(6, 2);                          -- 주문 완료
SELECT * FROM t_product WHERE pid = 6;        -- 웹캠 재고 1
CALL sp_order(6, 2);                          -- 재고 부족


-- [정답 5] WHILE ---------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_gugudan_sum;

DELIMITER $$
CREATE PROCEDURE sp_gugudan_sum(IN p_n INT)
BEGIN
    DECLARE i     INT DEFAULT 1;      -- 1 ~ 9 까지 돌 변수
    DECLARE v_sum INT DEFAULT 0;      -- 합계

    WHILE i <= 9 DO
        SET v_sum = v_sum + p_n * i;  -- n×i 를 더하기
        SET i = i + 1;                -- i++
    END WHILE;

    SELECT p_n AS 단, v_sum AS 합계;
END $$
DELIMITER ;

CALL sp_gugudan_sum(2);   -- 90
CALL sp_gugudan_sum(5);   -- 225


-- 실습 끝나면 정리
-- DROP DATABASE procdb;
