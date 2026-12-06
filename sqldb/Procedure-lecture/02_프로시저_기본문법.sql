-- =========================================================
-- [실습 02] 프로시저 기본 문법 : 만들기 / 실행 / 확인 / 삭제
--   01번 실행 후 실행
--   ※ DELIMITER $$ ~ DELIMITER ; 블록은 "블록 전체를 선택"해서 실행
--     (Workbench: 선택 후 Ctrl+Shift+Enter)
-- =========================================================
USE procdb;

-- 1) 가장 간단한 프로시저 : 인사말 출력 ------------------------
DROP PROCEDURE IF EXISTS sp_hello;   -- 같은 이름이 있으면 먼저 삭제

DELIMITER $$                         -- 문장 끝 표시를 ; → $$ 로 잠시 변경

CREATE PROCEDURE sp_hello()          -- 프로시저 이름 sp_hello, 매개변수 없음
BEGIN                                -- 시작 {
    SELECT '안녕하세요, 프로시저!' AS message;   -- 안쪽의 ; 는 문장 구분일 뿐
END $$                               -- 끝 }  → 여기서 $$ 를 만나야 CREATE 끝

DELIMITER ;                          -- 끝 표시를 다시 ; 로 되돌림

CALL sp_hello();                     -- 실행 (Java 의 sp_hello(); 메서드 호출)


-- 2) 테이블을 조회하는 프로시저 -----------------------------------
DROP PROCEDURE IF EXISTS sp_product_list;

DELIMITER $$
CREATE PROCEDURE sp_product_list()
BEGIN
    SELECT * FROM t_product ORDER BY price;   -- 가격 낮은 순으로 전체 조회
END $$
DELIMITER ;

CALL sp_product_list();              -- 6행이 가격 순으로 나온다


-- 3) 프로시저 안에 여러 문장 ---------------------------------------
DROP PROCEDURE IF EXISTS sp_summary;

DELIMITER $$
CREATE PROCEDURE sp_summary()
BEGIN
    SELECT COUNT(*) AS 상품수 FROM t_product;   -- 첫 번째 결과
    SELECT COUNT(*) AS 학생수 FROM t_student;   -- 두 번째 결과
END $$
DELIMITER ;

CALL sp_summary();                   -- 결과 탭이 2개 생긴다 (Result 1, Result 2)


-- 4) 만든 프로시저 확인 -------------------------------------------
SHOW PROCEDURE STATUS WHERE Db = 'procdb';   -- procdb 에 있는 프로시저 목록
SHOW CREATE PROCEDURE sp_hello;              -- 프로시저 소스 코드 보기


-- 5) 프로시저 삭제 ------------------------------------------------
DROP PROCEDURE sp_summary;                   -- 삭제
DROP PROCEDURE IF EXISTS sp_summary;         -- 없어도 에러 없이 넘어감

SHOW PROCEDURE STATUS WHERE Db = 'procdb';   -- sp_summary 가 사라졌는지 확인
