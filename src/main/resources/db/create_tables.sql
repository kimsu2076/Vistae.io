-- 참고용: ko_literature_testDB 테이블은 이미 데이터가 INSERT 되어 있음
-- embedding 컬럼이 없는 경우 아래 ALTER 실행

USE ko_literature_testdb;

-- CREATE TABLE IF NOT EXISTS ko_literature_testDB (
--     uci_code VARCHAR(100) PRIMARY KEY,
--     title VARCHAR(500),
--     title_alt VARCHAR(500),
--     author VARCHAR(200),
--     author_alt VARCHAR(200),
--     translator VARCHAR(200),
--     nationality VARCHAR(100),
--     language VARCHAR(50),
--     publication_year VARCHAR(20),
--     genre VARCHAR(100),
--     text MEDIUMTEXT,
--     notes TEXT,
--     embedding LONGTEXT
-- );

ALTER TABLE ko_literature_testDB
    ADD COLUMN IF NOT EXISTS embedding LONGTEXT NULL COMMENT 'KR-SBERT embedding JSON';
