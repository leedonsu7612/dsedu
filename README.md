# dsedu - Spring Boot + Maven + MyBatis + MSSQL 교육관리시스템

## 1. 실행 전 준비사항
1. **MSSQL 설정**: `src/main/resources/schema.sql`을 MSSQL(sa 계정)에서 실행하여 `dsedu` 데이터베이스, `dsedu` / `dsedu1234` 로그인 계정 및 기초 테이블/데이터를 생성합니다.
2. **초기 계정**: 서버 최초 기동 시 `DseduApplication`의 `CommandLineRunner`가 아래 계정을 AES-256 암호화하여 자동 생성합니다.
   - 관리자: `admin` / `dsedu1234`
   - 일반사용자: `user01` / `dsedu1234`
3. **간편로그인 설정**: `src/main/resources/application.properties`의 `oauth.kakao.client-id`에 카카오 REST API 키를 입력합니다.
4. **실행**: IntelliJ 또는 Eclipse에서 Maven Import 후 `DseduApplication`을 실행합니다 (`http://localhost:8080`).
