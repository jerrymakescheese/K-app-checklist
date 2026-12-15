# K-app-checklist 🛡️

> **한국 1인 개발자·앱/SaaS 창업가를 위한 올인원 출시 전 보안 · 규정 · 스토어 반려(리젝) 예방 Agent Skill**  
> 혼자 만들고 배포할 때 놓치기 쉬운 보안 구멍·요금 폭탄·규정 리스크·스토어 심사 반려 사유를 **출시 전 및 전문가 자문 전에 먼저 걸러내기 위해** 만들었습니다.

[![Agent Skills Standard](https://img.shields.io/badge/Agent%20Skills-Standard-blue)](https://agentskills.io)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](./LICENSE)
[![Contributions Welcome](https://img.shields.io/badge/PRs-Welcome-brightgreen.svg)](#-contributing)

---

## 💡 왜 만들었나요?

대기업용 보안 문서는 너무 무겁고, 반대로 1인 개발자가 혼자 앱·SaaS·관리자 대시보드를 배포할 때 실제로 터지는 사고는 아주 명확합니다.

* 실수로 올라간 `.env` · `NEXT_PUBLIC_` 키와 하드코딩된 JWT Fallback·대시보드 계정
* 테스트용으로 열어둔 Supabase RLS / Firebase 규칙과 백업(PITR) 누락
* Rate Limit이 없어 밤사이 터지는 AI API·알림톡 요금 폭탄
* 프롬프트 인젝션, 프론트엔드 숨김에만 의존한 어드민, AI 바이브코딩 패키지 공급망·MCP 권한 사고
* 개정 개인정보보호법(PIPA)·전자상거래법(구독 사전 고지·탈퇴 시 분리보관)·GDPR·스토어 심사·오픈소스 라이선스(GPL/AGPL) 누락

이 스킬은 **1인 기업을 운영하며 직접 겪은 보안·운영·출시 경험**을 토대로 뼈대를 잡았고, 직접 경험하지 못한 세부 영역은 **공식 보안 표준과 검증된 오픈소스 가이드라인을 참고해 보강**했습니다.

---

## 🎯 핵심 목적: 전문가 자문 전, 더 정확한 솔루션을 얻기 위해

변호사·변리사·보안 전문가에게 백지 상태로 자문을 요청하면 기초 현황 파악에만 많은 시간과 비용이 쓰입니다.  
`K-app-checklist`는 **전문가 자문을 대체하지 않습니다.** 대신 자문 전 단계에서 다음을 해결합니다.

1. **명백한 기술적 지뢰 먼저 제거** — 시크릿 유출, 하드코딩, 열린 DB 규칙, OTP/이중보안 누락을 스스로 정리합니다.
2. **내 서비스에 걸리는 쟁점만 압축** — 개인정보·결제·라이선스 중 실제 확인이 필요한 포인트만 뽑아냅니다.
3. **더 알맞은 전문가 솔루션 확보** — 정리된 리포트를 들고 자문을 받으면 훨씬 빠르고 구체적인 답변을 얻을 수 있습니다.

---

## 🛡️ 무엇을 점검하나요? (9대 올인원 영역)

| 영역 | 주요 점검 내용 |
| :--- | :--- |
| **1. 시크릿 & 환경변수** | `.env` Git 추적 여부, 하드코딩된 JWT Fallback(`\|\| 'eyJ...'`), 대시보드 계정 하드코딩, Fail-Closed 검증 |
| **2. 인증·IDOR & BaaS** | Supabase RLS 미설정·잘못된 컬럼 참조, Firebase `if true` 규칙, 타인 데이터 접근(IDOR) |
| **3. 결제 & 요금 폭탄 방어** | 서버 측 금액 검증, 토스·포트원 V2·RevenueCat·스트라이프 웹훅 서명 및 본서버 역조회, AI/SMS Quota & Rate Limit |
| **4. 프롬프트 인젝션 & AI 보안** | 시스템/유저 프롬프트 분리, 외부 문서·크롤링 간접 인젝션 격리, Tool Call 검증, 멀티테넌트 격리 |
| **5. 대시보드 OTP & 이중 보안** | 관리자 OTP(2단계 인증), HMAC-SHA256 + `timingSafeEqual` 서명 토큰·링크, 프론트+API+DB 이중 방어, 로그인 알림·IP 차단, 메일 HTML 이스케이프, `/docs` 차단 |
| **6. 콘솔·공급망·백업·이메일** | Google Play/Cloud·App Store Connect 계정 MFA/Passkey, API 키 제한, 서명 키 보관, AI 바이브코딩 패키지·MCP 권한, DB 자동 백업(PITR), HTTP 보안 헤더, 도메인 `SPF`/`DKIM`/`DMARC` |
| **7. 한국·글로벌 규정** | 개정 PIPA(계약 이행 vs 선택 동의), **탈퇴 시 즉시 파기 vs 5년 분리 보관**, 전자상거래법(구독 14/30일 고지·다크패턴 금지), 위치정보법, GDPR(Google UMP) |
| **8. 스토어 반려(리젝) 사전 예방** | App Store(계정 삭제·데모 계정·IAP 우회·단순 웹뷰·ATT/`PrivacyInfo`·UGC 신고/차단·구독 문구) & Google Play(비공개 테스트·웹 삭제 URL·Data Safety·민감 권한·Target SDK) |
| **9. 오픈소스 라이선스** | 상용 서비스 내 `GPL` / `AGPL` / `SSPL` 전파성 패키지 혼입 여부 |

---

## 🚀 설치 및 실행 (30초)

의존성 0개 구조로, AI 에이전트(Antigravity, Claude Code, Cursor, Codex 등) 어디서나 바로 쓸 수 있습니다.

```bash
# 1) 글로벌 스킬 설치 (Antigravity / Gemini)
cp -r K-app-checklist ~/.gemini/config/skills/k-app-checklist

# 2) 프로젝트 로컬 스킬 설치 (Claude Code / Cursor / Antigravity)
cp -r K-app-checklist ./.agents/skills/k-app-checklist

# 3) AI 없이 터미널에서 단독 빠른 스캔 실행
bash scripts/quick_scan.sh /path/to/your/project
```

### 💬 이렇게 물어보세요
* *"출시 전에 `k-app-checklist`로 내 프로젝트 보안·규정·스토어 반려 사유 전체 점검해 줘"*
* *"관리자 대시보드에 하드코딩, OTP 누락, 이중보안 구멍 없는지 체크해 줘"*
* *"변호사·변리사 자문 전에 개인정보랑 오픈소스 라이선스 쟁점만 정리해 줘"*

---

## 📊 실제 감사 리포트 출력 예시 (Sample Output)

스킬을 실행하면 아래와 같이 심각도별 표와 즉시 수정 TOP 3가 출력됩니다.

| 심각도 | 영역 | 파일 / 위치 | 리스크 요약 | 구체적 해결 방법 |
| :--- | :--- | :--- | :--- | :--- |
| **CRITICAL** | 시크릿/웹훅 | `api/payment-webhook.ts:18` | 시크릿 미설정 시 검증 통과(Fail-Open) | 환경변수 누락 시 HTTP 500 즉시 반환으로 변경 |
| **HIGH** | 대시보드 | `api/admin-users.ts:5` | `SERVICE_ROLE_KEY` 하드코딩 Fallback | 하드코딩 토큰 제거 및 Vercel Env 전용 주입 |
| **MEDIUM** | HTTP 헤더 | `vercel.json` | 클릭재킹·MIME 스니핑 보안 헤더 누락 | `X-Frame-Options`, `HSTS`, `nosniff` 헤더 추가 |

> **출시 준비 판정**: `BLOCKED` (CRITICAL 1건 해결 필요)  
> **최우선 수정 TOP 3**: ① 웹훅 Fail-Closed 전환 → ② 하드코딩 Fallback 제거 → ③ `vercel.json` 보안 헤더 추가

---

## 📁 구조

```text
K-app-checklist/
├── SKILL.md                             # Agent Skill 진입점 (4단계 점검 워크플로우)
├── scripts/
│   └── quick_scan.sh                    # 크로스플랫폼 정적 보안 스캐너 (의존성 없음)
├── references/
│   ├── checklist-security.md            # 보안·프롬프트 인젝션·대시보드·콘솔·공급망·백업 체크리스트
│   ├── checklist-k-compliance.md        # 개정 PIPA·탈퇴 파기·전자상거래법·위치정보법·GDPR·라이선스
│   └── checklist-store-rejections.md    # App Store · Google Play 주요 반려(리젝) 사유 & 해결 가이드
├── CONTRIBUTING.md                      # 3분 PR 기여 가이드
├── README.md
└── LICENSE                              # MIT License
```

---

## 🔗 참고 및 함께 쓰면 좋은 오픈소스 (References & Credits)

본 스킬은 1인 개발 실전 경험을 바탕으로 작성되었으며, 세부 보안·법령·컴플라이언스 기준은 아래 표준 및 오픈소스 생태계를 참고하여 보강했습니다.

* **보안 표준**: [OWASP Top 10](https://owasp.org/www-project-top-ten/) · [OWASP Top 10 for LLM Applications](https://owasp.org/www-project-top-ten-for-large-language-model-applications/)
* **스킬 표준**: [Agent Skills Open Standard (`agentskills.io`)](https://agentskills.io)
* **규정 가이드**: 개인정보보호위원회(개정 PIPA) 가이드라인 · 공정위 전자상거래법/다크패턴 지침 · EU GDPR · Apple/Google 스토어 심사 지침
* **함께 쓰면 좋은 오픈소스 도구**:
  * **라이선스 스캔**: `license-checker` / [`aboutcode-org/scancode-toolkit`](https://github.com/aboutcode-org/scancode-toolkit)
  * **개인정보처리방침 초안**: [`nisrulz/app-privacy-policy-generator`](https://github.com/nisrulz/app-privacy-policy-generator)
  * **한국 법령·특허/상표 사전 조회 (MCP)**: [`chrisryugj/korean-law-mcp`](https://github.com/chrisryugj/korean-law-mcp) · [`chrisryugj/korean-patent-mcp`](https://github.com/chrisryugj/korean-patent-mcp)

---

## 🤝 Contributing

`K-app-checklist`는 1인 개발자 커뮤니티가 함께 키우는 MIT 오픈소스입니다!  
실제로 겪으신 **App Store/Google Play 반려 사례 1줄**, 국내 결제사/BaaS 보안 팁, `quick_scan.sh` 탐지 규칙 등 어떤 작은 PR도 환영합니다. 자세한 방법은 [CONTRIBUTING.md](./CONTRIBUTING.md)를 참고해 주세요.

---

## 📚 쉬운 용어 정리집 (Glossary)

보안·법률 용어가 낯선 1인 개발자도 바로 이해할 수 있도록 핵심 용어를 정리했습니다.

| 용어 | 한 줄 설명 |
| :--- | :--- |
| **MIT 라이선스** | 원저작자 출처만 남기면 수정·상업적 이용·재배포를 자유롭게 할 수 있는 가장 편한 오픈소스 라이선스 |
| **GPL / AGPL / SSPL** | 내 프로젝트에 섞어 쓰면 **내 소스코드까지 전부 공개해야 할 수 있는** 전파성 라이선스 (상용 비공개 앱·SaaS 주의!) |
| **RLS (Row Level Security)** | DB에서 "본인 데이터만 읽고 쓰게" 행 단위로 잠그는 기능 (Supabase 사용 시 필수) |
| **IDOR** | URL이나 API 요청의 `user_id`·`order_id` 숫자만 바꿔서 남의 데이터를 훔쳐볼 수 있는 권한 검증 누락 취약점 |
| **프롬프트 인젝션** | 입력창이나 외부 문서에 악성 지시를 숨겨 AI가 원래 규칙을 무시하거나 내부 데이터를 노출하게 만드는 공격 |
| **OTP / MFA** | 비밀번호 외에 6자리 일회용 인증번호(Google OTP 등)를 한 번 더 입력하게 하는 2단계 인증 |
| **이중 보안 (Defense-in-Depth)** | 화면(프론트)에서만 숨기지 않고 서버 API와 DB에서도 권한을 중복 검증해 한쪽이 뚫려도 막는 구조 |
| **Rate Limit / Quota** | 봇이나 악용자가 AI API·문자 등을 무한 호출해 요금 폭탄을 일으키지 못하게 막는 호출 횟수·사용량 제한 |
| **SPF / DKIM / DMARC** | 내 도메인으로 발송한 메일이 진짜임을 증명해 스팸함 직행과 피싱 사칭을 막는 DNS 보안 설정 |
| **PIPA / GDPR** | 각각 한국의 **개인정보보호법(PIPA)**과 유럽연합의 **개인정보 보호 규정(GDPR)** |
| **ATT / UMP** | iOS 앱 추적 동의 팝업(**Apple ATT**)과 유럽 광고/분석 동의 팝업 무료 도구(**Google UMP**) |

### 🔐 꼭 알아야 할 핵심 보안 용어

| 용어 | 한 줄 설명 | 왜 중요한가 |
| :--- | :--- | :--- |
| **하드코딩 (Hardcoding)** | API 키·비밀번호를 환경변수가 아닌 소스코드에 직접 적어두는 것 | 코드가 GitHub·앱 번들로 퍼지는 순간 키가 그대로 털림 |
| **Fail-Open / Fail-Closed** | 설정이 빠졌을 때 "그냥 통과"시키면 Fail-Open, "막아버리면" Fail-Closed | 보안 검증은 반드시 Fail-Closed여야 함 (모르면 열린 문) |
| **Service Role Key** | Supabase의 RLS를 무시하고 DB 전체를 마음대로 읽고 쓸 수 있는 마스터 키 | 클라이언트에 노출되면 DB 전체가 사실상 공개 상태 |
| **JWT** | 로그인한 사용자임을 증명하는 서명된 토큰 (`eyJ...`로 시작) | 서버에서 서명·만료를 검증하지 않으면 위조 가능 |
| **최소 권한 원칙 (Least Privilege)** | 계정·키·서비스 계정에 꼭 필요한 권한만 주는 원칙 | 하나가 털려도 피해 범위를 최소화 |
| **웹훅 서명 검증** | 결제사가 보낸 알림이 진짜인지 비밀키 서명으로 확인하는 절차 | 안 하면 가짜 "결제 완료" 요청으로 유료 기능 무료 탈취 |
| **멱등성 (Idempotency)** | 같은 요청이 여러 번 와도 결과가 한 번만 반영되게 하는 설계 | 결제·크레딧 중복 지급 사고 방지 |
| **HMAC / timingSafeEqual** | 비밀키로 데이터에 서명(HMAC)하고, 응답 시간 차이 없이 비교(timingSafeEqual)하는 방식 | 토큰·링크 위조 및 타이밍 공격 차단 |
| **XSS (크로스 사이트 스크립팅)** | 입력창 등에 악성 스크립트를 심어 다른 사용자 브라우저에서 실행시키는 공격 | 세션 탈취·계정 도용으로 직결 |
| **SQL Injection** | 입력값에 SQL 명령을 섞어 DB를 조작·유출하는 공격 | 문자열로 쿼리를 조립하면 바로 뚫림 |
| **CSRF** | 로그인된 사용자 모르게 다른 사이트에서 요청을 보내 행동을 대신 실행시키는 공격 | `SameSite` 쿠키·토큰 검증으로 방어 |
| **SSRF** | 서버가 공격자가 지정한 내부 주소로 요청을 보내게 만드는 공격 | 클라우드 내부 메타데이터·키 유출 위험 |
| **CORS** | 어떤 외부 사이트가 내 API를 호출할 수 있는지 정하는 브라우저 규칙 | `*` + 인증 쿠키 조합은 사실상 문 활짝 열기 |
| **클릭재킹 / HSTS** | 내 사이트를 투명하게 덮어 클릭을 훔치는 공격 / HTTPS만 쓰도록 강제하는 헤더 | `X-Frame-Options`·`HSTS` 헤더 몇 줄로 기본 방어 |
| **Slopsquatting (공급망 공격)** | AI가 지어낸 그럴듯한 패키지명을 공격자가 미리 선점해 악성코드를 심는 수법 | AI 추천 `npm install` 한 줄로 `.env` 유출 가능 |
| **MCP 권한** | AI 에이전트가 외부 도구·DB에 접근하도록 연결하는 통로의 권한 범위 | 운영 DB 쓰기 권한을 열어두면 AI 실수 한 번에 데이터 삭제 |
| **PITR (시점 복구)** | DB를 특정 시각 상태로 되돌릴 수 있는 백업 기능 | 해킹·실수로 데이터가 날아가도 복구 가능한 마지막 보험 |
| **감사 로그 (Audit Log)** | 누가·언제·무엇을 했는지 변경 불가능하게 남기는 기록 | 사고 원인 추적과 분쟁 대응의 근거 |

> **⚠️ Disclaimer**: 이 스킬은 출시 전 및 전문가 자문 전 기술적·관리적 리스크를 사전에 점검·정리하기 위한 도구이며, 공식적인 법률·보안 자문을 대체하지 않습니다. 최종 법적 판단은 반드시 변호사·변리사 등 전문가의 검토를 받으시기 바랍니다.
