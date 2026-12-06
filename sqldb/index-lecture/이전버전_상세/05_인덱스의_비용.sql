-- =====================================================================
-- [인덱스 실습 05] 인덱스는 공짜가 아니다 : INSERT / UPDATE / DELETE 비용
--   인덱스가 많을수록 데이터를 바꿀 때마다 인덱스(B-Tree)도 같이 고쳐야 한다.
--   같은 데이터 30만 건을 "인덱스 없는 테이블"과 "인덱스 5개 테이블"에 넣어 비교.
-- =====================================================================
USE indexdb;

DROP TABLE IF EXISTS t_board_noidx;
DROP TABLE IF EXISTS t_board_manyidx;

-- 1) 인덱스 없음 (PK만)
CREATE TABLE t_board_noidx (
    bnum INT PRIMARY KEY, title VARCHAR(100), content TEXT, category VARCHAR(10),
    regdate DATETIME, hit INT, memberid VARCHAR(20)
);

-- 2) 인덱스 5개 (PK + 보조 인덱스 5개)
CREATE TABLE t_board_manyidx (
    bnum INT PRIMARY KEY, title VARCHAR(100), content TEXT, category VARCHAR(10),
    regdate DATETIME, hit INT, memberid VARCHAR(20),
    INDEX idx_m1 (memberid),
    INDEX idx_m2 (regdate),
    INDEX idx_m3 (title),
    INDEX idx_m4 (hit),
    INDEX idx_m5 (category, regdate)
);

-- ---------------------------------------------------------------------
-- INSERT 비교 : 실행 시간을 직접 재 보자 (NOW(6) = 마이크로초까지)
-- ---------------------------------------------------------------------
SET @t := NOW(6);
INSERT INTO t_board_noidx   SELECT * FROM t_board WHERE bnum <= 300000;
SELECT TIMESTAMPDIFF(MICROSECOND, @t, NOW(6)) / 1000000 AS `인덱스없음_INSERT(초)`;

SET @t := NOW(6);
INSERT INTO t_board_manyidx SELECT * FROM t_board WHERE bnum <= 300000;
SELECT TIMESTAMPDIFF(MICROSECOND, @t, NOW(6)) / 1000000 AS `인덱스5개_INSERT(초)`;

-- ---------------------------------------------------------------------
-- UPDATE 비교 : 인덱스가 걸린 컬럼(hit, regdate)을 바꾸면 인덱스도 재정렬
-- ---------------------------------------------------------------------
SET @t := NOW(6);
UPDATE t_board_noidx   SET hit = hit + 1, regdate = regdate + INTERVAL 1 SECOND;
SELECT TIMESTAMPDIFF(MICROSECOND, @t, NOW(6)) / 1000000 AS `인덱스없음_UPDATE(초)`;

SET @t := NOW(6);
UPDATE t_board_manyidx SET hit = hit + 1, regdate = regdate + INTERVAL 1 SECOND;
SELECT TIMESTAMPDIFF(MICROSECOND, @t, NOW(6)) / 1000000 AS `인덱스5개_UPDATE(초)`;

-- ---------------------------------------------------------------------
-- 저장 공간 비교 : 인덱스도 디스크를 차지한다
-- ---------------------------------------------------------------------
ANALYZE TABLE t_board_noidx, t_board_manyidx;

SELECT table_name                              AS 테이블,
       ROUND(data_length  / 1024 / 1024, 1)    AS `데이터(MB)`,
       ROUND(index_length / 1024 / 1024, 1)    AS `인덱스(MB)`
FROM information_schema.tables
WHERE table_schema = 'indexdb'
  AND table_name IN ('t_board_noidx', 't_board_manyidx');

-- 결론
--   * 조회(SELECT)가 많은 컬럼에만 인덱스를 만든다.
--   * 쓰기(INSERT/UPDATE)가 매우 잦은 테이블(로그, 조회수 등)은 인덱스를 최소화.
--   * 안 쓰는 인덱스는 찾아서 지운다 (아래 sys 스키마 뷰로 확인 가능)
--     ※ 서버가 켜진 뒤부터 집계한 값이므로 운영 서버에서 충분히 오래 지난 뒤 판단한다.
SELECT * FROM sys.schema_unused_indexes WHERE object_schema = 'indexdb';

-- 정리
DROP TABLE t_board_noidx;
DROP TABLE t_board_manyidx;
