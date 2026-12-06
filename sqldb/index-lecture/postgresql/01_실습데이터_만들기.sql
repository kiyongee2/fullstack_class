-- =========================================================
-- [PostgreSQL 실습 01] 실습 데이터 만들기  (PostgreSQL 14 이상)
--   회원 1,000명 / 게시글 100,000건
--   방법 : 프로시저 안에서 WHILE 반복문으로 i 를 1씩 늘리며 INSERT
--   ※ 파일 전체를 한 번에 실행 (pgAdmin: F5 / psql: \i 파일경로)
--
--   MySQL 과 다른 점
--   * DATABASE 대신 SCHEMA(indexdb) 를 만들어 쓴다 (pgAdmin 에서 DB 전환 불필요)
--   * DELIMITER 가 필요 없다. 프로시저 본문을 $$ ... $$ 로 감싼다
-- =========================================================
DROP SCHEMA IF EXISTS indexdb CASCADE;
CREATE SCHEMA indexdb;
SET search_path TO indexdb;        -- MySQL 의 USE indexdb; 와 같은 역할

-- 1. 테이블 만들기 (인덱스는 PK 하나뿐) -------------------------
CREATE TABLE t_member (
    memberid  VARCHAR(20) PRIMARY KEY,
    name      VARCHAR(30) NOT NULL,
    email     VARCHAR(50)
);

CREATE TABLE t_board (
    bnum      SERIAL PRIMARY KEY,           -- MySQL 의 AUTO_INCREMENT
    title     VARCHAR(100) NOT NULL,
    category  VARCHAR(10)  NOT NULL,        -- 자유 / 질문 / 공지
    regdate   TIMESTAMP    NOT NULL,        -- MySQL 의 DATETIME
    memberid  VARCHAR(20)  NOT NULL
);

-- 2. 데이터 넣는 프로시저 만들기 ---------------------------------
CREATE OR REPLACE PROCEDURE make_data()
LANGUAGE plpgsql
AS $$
DECLARE
    i INT := 1;                               -- 반복 변수 i = 1
BEGIN
    -- 회원 1,000명 : user0001 ~ user1000
    WHILE i <= 1000 LOOP
        INSERT INTO t_member VALUES (
            'user' || LPAD(i::TEXT, 4, '0'),       -- user0001  ( || 는 문자열 붙이기 )
            '회원' || i,                            -- 회원1
            'user' || i || '@test.com'              -- user1@test.com
        );
        i := i + 1;
    END LOOP;

    -- 게시글 100,000건
    i := 1;
    WHILE i <= 100000 LOOP
        INSERT INTO t_board (title, category, regdate, memberid) VALUES (
            '게시글 제목 ' || i,                                              -- 게시글 제목 1
            (ARRAY['자유', '질문', '공지'])[FLOOR(RANDOM() * 3) + 1],          -- 3개 중 랜덤
            NOW() - FLOOR(RANDOM() * 365) * INTERVAL '1 day',                -- 최근 1년 중 랜덤 날짜
            'user' || LPAD((FLOOR(RANDOM() * 1000) + 1)::TEXT, 4, '0')      -- 회원 1000명 중 랜덤
        );
        i := i + 1;
    END LOOP;
END;
$$;
-- ※ CALL 한 번은 하나의 트랜잭션으로 처리되므로 따로 COMMIT 을 쓰지 않아도 빠르다.

-- 3. 프로시저 실행 ------------------------------------------------
CALL make_data();

-- 4. 확인 -------------------------------------------------------
SELECT COUNT(*) FROM t_member;   -- 1000
SELECT COUNT(*) FROM t_board;    -- 100000
SELECT * FROM t_board LIMIT 5;

ANALYZE t_member, t_board;       -- 통계 정보 갱신
