-- 선택 실행: 원본 적재 시 붙은 후행 공백 정리
-- 애플리케이션은 TRIM 비교로 이미 동작하지만, 데이터 정리를 원하면 실행

USE ko_literature_testdb;

UPDATE ko_literature_testDB
SET
  uci_code = TRIM(uci_code),
  title = TRIM(title),
  title_alt = TRIM(title_alt),
  author = TRIM(author),
  author_alt = TRIM(author_alt),
  translator = TRIM(translator),
  nationality = TRIM(nationality),
  language = TRIM(language),
  publication_year = TRIM(publication_year),
  genre = TRIM(genre),
  notes = TRIM(notes);

-- 확인
SELECT
  COUNT(*) AS total,
  SUM(CASE WHEN uci_code LIKE '% ' OR uci_code LIKE ' %' THEN 1 ELSE 0 END) AS still_padded
FROM ko_literature_testDB;
