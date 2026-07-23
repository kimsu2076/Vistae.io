-- 참고용: ko_literature_testDB 테이블은 이미 데이터가 INSERT 되어 있음
-- embedding 컬럼이 없는 경우 아래 ALTER 실행

USE ko_literature_testdb;

/*
CREATE TABLE IF NOT EXISTS ko_literature_testDB (
    uci_code          VARCHAR(50)  NULL,
    title             VARCHAR(50)  NULL,
    title_alt         VARCHAR(50)  NULL,
    author            VARCHAR(50)  NULL,
    author_alt        VARCHAR(50)  NULL,
    translator        VARCHAR(50)  NULL,
    nationality       VARCHAR(50)  NULL,
    `language`        VARCHAR(50)  NULL,
    publication_year  VARCHAR(50)  NULL,
    genre             VARCHAR(50)  NULL,
    `text`            MEDIUMTEXT   NULL,
    notes             VARCHAR(50)  NULL,
    embedding         LONGTEXT     NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
*/

-- MySQL 8.0.12+ 지원. 구버전은 IF NOT EXISTS 없이 실행 후 이미 있으면 무시
ALTER TABLE ko_literature_testDB
    ADD COLUMN IF NOT EXISTS embedding LONGTEXT NULL COMMENT 'KR-SBERT embedding JSON';
