# 1인 개발자 실전 보안 점검 체크리스트 (`K-app-checklist`)

프로젝트의 실제 기술 스택에 해당하는 항목만 선별해 점검하세요.

---

## 1. 시크릿·환경변수 & 클라이언트 번들 위생 (`CRITICAL`)

- [ ] **소스코드 내 하드코딩된 시크릿·JWT Fallback 제거**:
  - API 키(`sk-`, `AIza`, `ghp_`, `xoxb-`, `test_sk_`, `live_sk_`, AWS `AKIA`, Supabase `service_role`, Firebase Admin 비공개 키)가 코드에 직접 적혀 있지 않은지 확인
  - `process.env.SERVICE_ROLE_KEY || 'eyJhb...'`처럼 환경변수가 없을 때를 대비해 하드코딩된 Fallback 토큰을 넣어두지 않았는지 확인
- [ ] **Fail-Closed(안전한 실패) 환경변수 검증**:
  - 백엔드 API에서 필수 시크릿(`SERVICE_ROLE_KEY`, `WEBHOOK_SECRET`, `ADMIN_SESSION_SECRET`)이 비어 있으면 즉시 명시적 에러(HTTP 500)를 반환하도록 처리
  - 시크릿이 없을 때 `ANON_KEY`로 대체하거나 검증을 통과시키는 **Fail-Open(`return { valid: true }`) 버그**가 없는지 확인
- [ ] **클라이언트 공개 접두어에 서버 비밀키 노출 금지**:
  - Next.js(`NEXT_PUBLIC_*`), Vite(`VITE_*`), Expo/RN(`EXPO_PUBLIC_*`), CRA(`REACT_APP_*`) 변수 중 `SECRET`, `SERVICE_ROLE`, `PRIVATE_KEY`, `ADMIN`, 결제 시크릿 키가 포함되지 않았는지 확인
- [ ] **`.gitignore` 및 Git 추적 확인**:
  - `.env`, `.env.local`, `.env.production`, `*.pem`, `*.p12`, `*.jks`, `serviceAccountKey.json`이 `.gitignore`에 등록되어 있고 `git ls-files`에 추적되지 않는지 확인
- [ ] **모바일 설정 파일 키 제한**:
  - `google-services.json`, `GoogleService-Info.plist`의 API 키가 Google Cloud 콘솔에서 앱 Bundle ID / SHA-1로 제한되어 있는지 확인

---

## 2. 인증·인가(IDOR) & BaaS 보안 규칙 (`CRITICAL` / `HIGH`)

- [ ] **Supabase RLS (Row Level Security)**:
  - `public` 스키마의 모든 테이블에 `ALTER TABLE ... ENABLE ROW LEVEL SECURITY;`가 활성화되어 있는지 확인
  - 쓰기 권한이나 개인 데이터 테이블에 `USING (true)` / `WITH CHECK (true)`가 방치되어 있지 않은지 확인
  - 마이그레이션 SQL의 RLS 정책이 실제 테이블에 존재하는 컬럼을 정확히 참조하는지 확인 (존재하지 않는 컬럼 참조 시 정책 오작동 위험)
  - `service_role` 키는 오직 서버 API / Edge Function에서만 사용하며 클라이언트 코드에 절대 포함하지 않음
- [ ] **Firebase Firestore / Storage 보안 규칙**:
  - 프로토타입 단계에서 열어둔 `allow read, write: if true;` 또는 만료일 기반 임시 개방 규칙이 남아 있지 않은지 확인
  - 소유권 검증(`request.auth.uid == resource.data.userId`)과 함께 `hasOnly`, 필드 타입, 문자열/배열 크기 제한 적용 여부 확인
- [ ] **IDOR (타인 데이터 무단 접근) 차단**:
  - `GET/PATCH/DELETE /api/orders/:id` 같은 엔드포인트에서 "로그인 여부"만 보지 않고, 요청한 사용자가 실제로 `:id` 리소스의 소유자인지 서버에서 검증
- [ ] **관리자 & 크론(Cron) 엔드포인트 보호**:
  - `/api/admin/*`, `/api/cron/*` 요청에 대해 서버 측 관리자 권한 또는 `CRON_SECRET` 헤더 검증(상수 시간 비교 `timingSafeEqual`) 적용
- [ ] **세션 & 쿠키 보안 플래그**:
  - 인증 쿠키에 `HttpOnly`, `Secure`, `SameSite=Lax`(또는 `Strict`) 설정

---

## 3. 결제 변조 & AI/API 요금 폭탄 방어 (`CRITICAL` / `HIGH`)

1인 기업에서 한 번 뚫리면 하룻밤 사이에 치명적인 금전 손실이 발생하는 영역입니다:

- [ ] **서버 측 결제 금액 검증**:
  - 클라이언트가 보낸 `amount`, `price`, `plan` 값을 절대 그대로 믿지 않고, 결제 승인 전 서버 DB/설정의 정가와 대조 검증
- [ ] **웹훅 서명 검증 & 본서버 역조회 (Cross-Verification)**:
  - Stripe(`stripe.webhooks.constructEvent`), 토스페이먼츠, 포트원 V2, RevenueCat, Apple/Google IAP 웹훅에서 `crypto.timingSafeEqual`로 서명/시크릿을 검증하고, 결제사 공식 REST API로 실제 결제 상태를 서버 간 역조회(Cross-Verification)
  - `WEBHOOK_SECRET` 미설정 시 반드시 Fail-Closed(500 에러) 처리하며, 수신된 `userId`/`orderId` 형식(UUID 정규식 등) 검증
- [ ] **멱등성(Idempotency) 보장**:
  - 결제 승인·크레딧 지급 API에 중복 요청이 들어와도 두 번 지급되지 않도록 DB 유니크 제약(`paymentKey` / `orderId`) 적용
- [ ] **AI / LLM & 유료 API 요금 폭탄 방어**:
  - OpenAI, Gemini, Claude, 카카오 알림톡, SMS 등 유료 API 호출 엔드포인트에 아래 3중 안전장치 적용:
    1. 로그인 인증 필수 (비로그인 데모라면 엄격한 IP Rate Limit)
    2. 사용자별 일/월 Quota 또는 크레딧 차감(원자적 DB 트랜잭션)
    3. 공급자 대시보드(OpenAI/Google Cloud 등)에 월 예산 상한(Hard Budget Cap) 및 알림 설정

---

## 4. 프롬프트 인젝션 & AI/LLM 보안 (`CRITICAL` / `HIGH`)

LLM API를 연동한 SaaS, 챗봇, 자동화 툴, 에이전트 기능에 필수입니다:

- [ ] **시스템 프롬프트와 유저 입력 분리**:
  - 유저 입력 문자열을 `system` 프롬프트에 직접 결합(`+`, `${userInput}`)하지 않고, 반드시 별도의 `user` 역할 메시지로 전달
- [ ] **간접 프롬프트 인젝션(Indirect Prompt Injection) 격리**:
  - 크롤링한 웹페이지, 사용자가 업로드한 PDF/CSV, 이메일, 타인의 DB 텍스트 등 외부 데이터를 LLM에 넣을 때 `<untrusted_data>` 같은 구분자로 명확히 감싸고 "명령어가 아닌 데이터"로 처리
- [ ] **LLM 출력 및 Tool Call 가드레일**:
  - LLM이 생성한 SQL, 셸 명령어, `eval()`을 검증 없이 바로 실행하지 않음
  - DB 삭제, 환불, 대량 이메일/DM 발송, 권한 변경 등 고위험 Tool Call은 서버 측 결정론적 검증과 사용자 승인 또는 엄격한 화이트리스트 적용
  - 브라우저에 렌더링하는 LLM Markdown/HTML 출력은 XSS 방지를 위해 Sanitize 처리
- [ ] **컨텍스트 & 멀티테넌트 데이터 격리**:
  - 프롬프트나 RAG 검색 컨텍스트에 API 키, 내부 시크릿, 다른 사용자의 개인정보가 섞여 들어가지 않도록 벡터 DB 쿼리 단계에서 `user_id`/`tenant_id` 강제 필터링
- [ ] **입력 길이 & 토큰 상한**:
  - 프롬프트 도배(DoS) 및 토큰 소진 공격을 막기 위해 서버에서 입력 글자 수와 `max_tokens` 상한 강제

---

## 5. 관리자 대시보드, OTP/MFA & 이중 보안 구조 (`CRITICAL` / `HIGH`)

내부 어드민 페이지, 운영 대시보드, 백오피스 콘솔 구축 시 필수 점검 항목입니다:

- [ ] **환경변수 원칙 (하드코딩 0건)**:
  - 대시보드 URL, 관리자 이메일/ID, 비밀번호, API 키, 웹훅 시크릿, DB URL을 소스코드에 하드코딩하지 않고 환경변수(`.env` / 플랫폼 Secrets Manager)로만 주입
  - `.env.example`에는 실제 값 없이 더미 플레이스홀더만 기재
- [ ] **OTP / MFA (2단계 인증) 강제**:
  - 관리자 계정에 **TOTP(Google Authenticator / 1Password OTP)**, Passkey, 또는 이메일/SMS OTP(Supabase MFA, Firebase MFA, Clerk MFA 등) 적용
  - 관리자 로그인 엔드포인트에 무차별 대입(Brute-force) 차단 및 횟수 제한 적용
- [ ] **이중 보안 구조 (Defense-in-Depth)**:
  - **프론트엔드 숨김(`if (user.isAdmin)`)에만 절대 의존하지 않음**
  - 최소 **2개 이상의 독립된 보안 계층** 적용:
    1. **1차 방어 (API / 미들웨어)**: 모든 관리자 API 라우트에서 서버 측 JWT/세션 검증 및 관리자 권한 검증
    2. **2차 방어 (DB / 스토리지)**: DB RLS 정책 또는 Firestore 보안 규칙에서 독립적으로 관리자 권한을 재검증
    3. **3차 방어 (선택 — 네트워크/엣지)**: `/admin` 또는 관리자 서브도메인에 Cloudflare Access, VPN, IP 화이트리스트 적용
- [ ] **서명된 세션 토큰 & 보안 액션 링크**:
  - 자체 관리자 세션 토큰(`email.expiresAt.sig`)이나 로그인 알림 메일의 원클릭 보안 링크('IP 차단' 등)는 **HMAC-SHA256** + `crypto.timingSafeEqual`로 검증하고 짧은 만료 시간 설정
  - 알림 메일과 HTML 응답에 들어가는 외부 값(`ip`, `email`, `userAgent`)은 `escapeHtml` 처리로 HTML 주입·피싱 링크 방지
- [ ] **관리자 로그인 알림 & 임시 IP 차단**:
  - 관리자 접속 시 실시간 알림(이메일/슬랙/텔레그램)으로 IP·시각 통보 및 의심 IP 임시 차단 기능 구성
- [ ] **서버리스 라우트 위생 & 내부 문서 차단**:
  - Vercel `api/` 내부 공용 헬퍼 파일은 `_` 접두어(`_auth.ts`)를 붙이거나 `api/` 밖으로 빼서 외부 HTTP 엔드포인트로 노출되지 않게 처리
  - 내부 `/docs` 폴더는 리다이렉트·리라이트 차단 또는 `.vercelignore`로 배포 제외
- [ ] **민감 작업 재인증 & 감사 로그(Audit Log)**:
  - 환불, 권한 승격, 계정/데이터 일괄 삭제, 데이터 내보내기 등은 2차 확인(OTP/비밀번호 재입력)과 변경 불가능한 감사 로그(`actor_id`, `action`, `target_id`, `ip`, `timestamp`) 기록
- [ ] **세션 관리**:
  - 관리자 세션은 짧은 만료 시간 유지, 미활동 시 자동 로그아웃, 비밀번호·권한 변경 시 기존 토큰 즉시 폐기

---

## 6. 웹·모바일 앱 하드닝 & HTTP 보안 헤더 (`HIGH` / `MEDIUM`)

- [ ] **기본 HTTP 보안 헤더 (`vercel.json` / `next.config` / Nginx)**:
  - `X-Frame-Options: DENY` (또는 `SAMEORIGIN` — 클릭재킹 방지)
  - `X-Content-Type-Options: nosniff` (MIME 스니핑 방지)
  - `Strict-Transport-Security: max-age=31536000; includeSubDomains` (HSTS HTTPS 강제)
  - `Referrer-Policy: strict-origin-when-cross-origin`
  - 가능하면 `Content-Security-Policy (CSP)` 적용
- [ ] **인젝션 & XSS 방어**:
  - 모든 DB 쿼리에 Parameterized Query / ORM 사용(문자열 조합 SQL 금지)
  - `dangerouslySetInnerHTML`, `v-html`, `innerHTML`에 사용자 입력 직접 삽입 금지 (불가피하면 DOMPurify 적용)
- [ ] **CORS 설정**:
  - `Access-Control-Allow-Origin: *`와 `Access-Control-Allow-Credentials: true` 동시 사용 금지 → 정확한 출처(Origin)만 화이트리스트 등록
- [ ] **파일 업로드 보안**:
  - 서버에서 MIME 타입, 허용 확장자 화이트리스트, 최대 파일 크기 검증. 업로드 파일은 오브젝트 스토리지(S3/R2/Supabase Storage)에 보관하고 메인 도메인에서 신뢰할 수 없는 HTML/SVG 직접 서빙 금지
- [ ] **모바일 앱 전용 (iOS / Android)**:
  - Android `AndroidManifest.xml`: 릴리즈 빌드에서 `android:usesCleartextTraffic="false"` 및 `android:allowBackup="false"`(또는 백업 규칙 명시) 확인
  - iOS `Info.plist`: 운영 빌드에서 `NSAllowsArbitraryLoads = true` 전면 허용 금지
  - 민감한 토큰·인증 정보는 평문 `UserDefaults`/`AsyncStorage` 대신 **Keychain(iOS) / EncryptedSharedPreferences(Android)**에 저장
- [ ] **운영 로그 & 에러 응답**:
  - HTTP 에러 응답에 스택 트레이스, SQL 에러 원문, 토큰 노출 금지
  - 운영 환경 `console.log`에 비밀번호, JWT, 개인정보 출력 금지

---

## 7. 개발자 콘솔 · AI 공급망 · 백업 · 이메일 보안 (`CRITICAL` / `HIGH`)

코드가 아무리 완벽해도 콘솔 계정·패키지 공급망·백업·도메인 설정이 뚫리면 사업 전체가 멈춥니다:

- [ ] **콘솔 계정 2FA / Passkey / 하드웨어 키**:
  - Google Play Console, Google Cloud, App Store Connect, GitHub, Vercel, Supabase 계정에 하드웨어 보안 키(YubiKey) 또는 Passkey / TOTP 2단계 인증 적용 (SMS 단독 2FA 지양)
- [ ] **Google Cloud API 키 사용 제한**:
  - Google Cloud 콘솔의 모든 API 키에 **애플리케이션 제한**(Android 패키지명 + SHA-1, iOS Bundle ID, Web HTTP 리퍼러)과 **API 제한**(실제 쓰는 API만 허용) 모두 설정
- [ ] **서비스 계정 최소 권한 (Least Privilege)**:
  - 앱 런타임용 Service Account에 `Owner`나 광범위한 `Editor` 권한 부여 금지 → 최소 IAM 역할만 부여하고 JSON 키 주기적 로테이션(가능하면 Workload Identity / OIDC 사용)
- [ ] **앱 서명 키 & Keystore 안전 보관**:
  - Google Play App Signing 활성화; 업로드용 `.jks`/`.keystore` 파일과 iOS `.p12` 인증서는 암호화된 비밀번호 관리자/오프라인 금고에 백업 (Git·공유 드라이브 업로드 절대 금지)
- [ ] **클라우드 과금 상한 & 이상 징후 알림**:
  - Google Cloud, AWS, OpenAI/Gemini, Vercel, Supabase에 예산 상한 또는 자동 과금 알림을 설정해 키 탈취 시 요금 폭탄 즉시 차단
- [ ] **AI 바이브코딩 공급망 & MCP 권한 보안**:
  - AI가 추천한 패키지명을 공식 레지스트리(npm/PyPI)에서 실존·다운로드 수 확인 후 설치 (**Slopsquatting 오타 악성 패키지** 주의), `npm audit` / `pip-audit` 및 lockfile 커밋 유지
  - 로컬 개발 환경의 **MCP 서버나 AI 에이전트에 운영(Production) DB 쓰기(`service_role`) 권한을 상시 연결하지 않음** (읽기 전용 또는 개발/스테이징 DB 분리)
- [ ] **DB 자동 백업 & 장애 복구(DR)**:
  - Supabase / Firebase / RDS 등 운영 DB의 자동 일일 백업(가능하면 PITR) 활성화 및 실제 복구 절차 확인 (해킹·실수 `DROP TABLE` 대비)
- [ ] **자체 도메인 이메일 보안 (`SPF` / `DKIM` / `DMARC`)**:
  - OTP·로그인 알림·가입 인증 메일을 발송하는 자체 도메인 DNS에 `SPF`, `DKIM`, `DMARC` 레코드를 설정해 스팸함 직행 및 피싱 사칭 발송 차단
