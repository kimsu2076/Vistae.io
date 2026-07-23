# Vistae.io

저작권 심의 보조 AI 유사도 분석 플랫폼 (eGovFrame + Python FastAPI)

## 기술 스택

- **Backend**: eGovFrame 4.3 (Spring 5.3 + MyBatis)
- **DB**: MySQL (`ko_literature_testdb.ko_literature_testDB`)
- **WAS**: Tomcat 9.0
- **AI 분석**: Python FastAPI + KR-SBERT (`jhgan/ko-sroberta-multitask`)
- **JDK**: 11 (호환 1.8+)

## 실행 방법

### 1. MySQL 설정

`src/main/resources/egovframework/property/globals.properties` 에서 DB 접속 정보를 수정합니다.

```properties
Globals.Url=jdbc:mysql://127.0.0.1:3306/ko_literature_testdb?useUnicode=true&characterEncoding=utf8&serverTimezone=Asia/Seoul
Globals.UserName=root
Globals.Password=your_password
```

embedding 컬럼이 없다면 `sql/create_tables.sql` 참고.

### 2. Python 분석 서버 실행

```bash
cd python-server
pip install -r requirements.txt
uvicorn main:app --host 0.0.0.0 --port 8000
```

### 3. Tomcat 배포

```bash
mvn clean package
```

생성된 `target/vistaeio-1.0.0.war` 를 Tomcat 9.0 `webapps`에 배포합니다.

컨텍스트 경로를 `/vistae`로 설정한 경우: `http://localhost:8080/vistae`

## 주요 URL

| URL | 설명 | 인증 |
|-----|------|------|
| `/submit.do` | 일반 사용자 작품 제출 및 분석 | 없음 |
| `/admin/login.do` | 관리자 로그인 | - |
| `/admin/workList.do` | 작품 DB 관리 | 관리자 |

기본 관리자 계정: `admin` / `admin123` (`globals.properties`에서 변경 가능)

## 프로젝트 구조

```
Vistae.io/
├── src/main/java/egovframework/vistae/
│   ├── cmmn/                 공통 예외·바인딩
│   ├── work/
│   │   ├── service/          WorkService, WorkVO, WorkMapper
│   │   └── web/              WorkController, AdminWorkController
│   └── analysis/
│       ├── service/          AnalysisService (Python REST 호출)
│       └── web/              AnalysisController
├── src/main/resources/egovframework/
│   ├── spring/               datasource, mapper, transaction 등
│   ├── sqlmap/mappers/       Work_SQL.xml
│   └── property/             globals.properties
├── src/main/webapp/WEB-INF/jsp/egovframework/vistae/
│   ├── work/submitForm.jsp, result.jsp
│   └── work/admin/           login, workList, workForm
├── python-server/            FastAPI 분석 서버
└── sql/                      참고용 DDL
```
