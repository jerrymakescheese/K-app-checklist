---
name: k-app-checklist
description: >-
  한국 1인 기업·인디 개발자를 위한 올인원 출시 전 보안, 요금 폭탄 방어, 프롬프트 인젝션,
  대시보드 OTP·이중 보안, 개발자 콘솔·공급망·백업·이메일 보안, 한국/글로벌 컴플라이언스
  (개정 PIPA, 전자상거래법, 위치정보법, GDPR, OSS 라이선스) 및 App Store·Google Play
  주요 반려(리젝) 사유 통합 점검 스킬. 사용자가 프로젝트 보안 감사, API 키 유출 점검,
  Supabase RLS/Firebase 규칙 확인, 결제·AI Rate Limit 점검, 앱스토어/플레이스토어 심사
  반려(리젝) 예방 및 출시 전 법률·개인정보·라이선스 사전 체크를 요청할 때 사용.
---

# K-app-checklist (한국 1인 개발자·앱/SaaS 출시 전 올인원 체크리스트 스킬)

한국 및 글로벌 시장에 웹·모바일 앱(iOS/Android/Flutter/RN)이나 Micro-SaaS를 출시하는 1인 개발자·소규모 팀을 위한 **출시 전 및 전문가 자문 전 원클릭 보안·컴플라이언스 점검 워크플로우**입니다.

## 언제 사용하나요?

* 웹·앱·SaaS 출시 직전 종합 보안 및 규정 체크가 필요할 때
* 시크릿 유출, BaaS 보안 구멍(Supabase RLS, Firebase 규칙), 결제 금액 변조, AI API 요금 폭탄 리스크를 점검할 때
* 프롬프트 인젝션, 관리자 대시보드(OTP·이중 보안·하드코딩), 구글/애플 개발자 콘솔, HTTP 보안 헤더, 도메인 이메일(SPF/DKIM/DMARC), DB 백업 및 AI 바이브코딩 공급망·MCP 권한을 확인할 때
* 변호사·변리사 자문 전에 개인정보보호법(PIPA)·전자상거래법·위치정보법·GDPR·스토어 심사·오픈소스 라이선스 쟁점을 미리 정리할 때

## 점검 절차 (4단계)

반드시 1단계부터 순서대로 진행하세요.

### 1단계: 기술 스택 파악 & 1차 자동 정적 스캔

1. 프로젝트 루트에서 기술 스택을 파악합니다(`package.json`, `pubspec.yaml`, `requirements.txt`, `Podfile`, `build.gradle`, `supabase/`, `firebase.json`, `vercel.json` 등).
2. 내장된 읽기 전용 스캐너 스크립트를 대상 프로젝트 루트에 실행합니다:
   ```bash
   bash ./scripts/quick_scan.sh "<PROJECT_ROOT>"
   ```
   *(실행 시 이 `SKILL.md` 기준 절대 경로로 `scripts/quick_scan.sh`를 호출하세요.)*
3. 스크립트 출력에서 `CRITICAL`, `HIGH`, `MEDIUM` 탐지 항목을 모두 수집합니다.

### 2단계: 심층 코드·아키텍처·운영 보안 점검

[references/checklist-security.md](./references/checklist-security.md)를 읽고 해당 프로젝트 스택에 맞는 항목을 점검합니다:

1. **시크릿·환경변수 & Fail-Closed 검증**: 하드코딩된 키/비밀번호/JWT Fallback(`|| 'eyJ...'`), `NEXT_PUBLIC_`·`VITE_`·`EXPO_PUBLIC_` 키 유출, `.env` Git 추적 여부, 환경변수 누락 시 Fail-Closed 처리 여부
2. **인증·IDOR & BaaS 보안**: Supabase RLS 활성화 및 컬럼 정합성, Firebase 보안 규칙(`firestore.rules` 수정이 필요하고 `firestore-rules-author` 서브에이전트가 있으면 위임), 서버 측 소유권 검증(IDOR)
3. **결제 변조 & AI/SMS 요금 폭탄 방어**: 서버 측 가격 검증, 토스·포트원 V2·RevenueCat·스트라이프 웹훅 서명 검증(`crypto.timingSafeEqual`) 및 본서버 역조회, AI/LLM/문자 API Rate Limit 및 사용자별 Quota
4. **프롬프트 인젝션 & AI/LLM 보안**: 시스템/유저 프롬프트 분리, 외부 문서·크롤링·DB 텍스트의 간접 인젝션 격리, LLM Tool Call/SQL/HTML 출력 검증, 멀티테넌트 데이터 격리 및 토큰 상한
5. **관리자 대시보드 OTP·이중 보안(Defense-in-Depth)**: 관리자 OTP/MFA, HMAC-SHA256 + `timingSafeEqual` 서명 토큰·보안 링크, 프론트+API+DB 이중 검증, 로그인 알림·임시 IP 차단, 메일 HTML 이스케이프, 서버리스 라우트 위생(`_` 접두어, `/docs` 차단), 감사 로그
6. **웹·모바일 앱 하드닝 & HTTP 보안 헤더**: OWASP Top 10(XSS, SQLi, SSRF, CORS), `vercel.json`/`next.config` 보안 헤더(`X-Frame-Options`, `HSTS`, `X-Content-Type-Options`, `Referrer-Policy`), 모바일 안전한 로컬 저장소·Cleartext/ATS 설정
7. **개발자 콘솔·공급망(AI 바이브코딩)·백업·이메일 보안**: Google Play/Cloud·App Store Connect·GitHub·Vercel 계정 MFA/Passkey, API 키 제한, 서비스 계정 최소 권한, 서명 키 보관, 과금 상한, AI 추천 패키지 검증(Slopsquatting 방지)·MCP 운영 DB 쓰기 권한 제한, DB 자동 백업(PITR), 자체 도메인 이메일 `SPF`/`DKIM`/`DMARC`

### 3단계: 한국·글로벌 컴플라이언스, 스토어 반려(리젝) 예방 & 오픈소스 라이선스 점검

[references/checklist-k-compliance.md](./references/checklist-k-compliance.md)와 [references/checklist-store-rejections.md](./references/checklist-store-rejections.md)를 읽고 아래 항목을 확인합니다:

1. **한국 최신 법령**: 개정 개인정보보호법(계약 이행 필수 정보 vs 선택 동의, 처리 위탁 고지), **회원 탈퇴 시 즉시 파기(Storage·빌링키·외부 연동) vs 법정 분리 보관(전자상거래법 5년 결제 기록)**, 전자상거래법(통신판매업, 구독 14일/30일 사전 고지, 다크패턴 금지), 위치정보법(서버 전송 기준, 1인 창조기업 1개월 사후 신고 특례)
2. **App Store · Google Play 주요 반려(리젝) 사전 점검**: 앱 내 계정 삭제 & 웹 삭제 URL, 심사관용 데모 계정, 인앱결제(IAP) 우회 여부, 단순 웹뷰(4.2) 리스크, ATT + `PrivacyInfo.xcprivacy`, UGC 신고·차단 기능, 구독 화면 필수 문구, Google Play 데이터 보안·민감 권한·타겟 SDK
3. **오픈소스 라이선스 리스크**: 상용 비공개 앱/SaaS 의존성에 전파성 라이선스(`GPL`, `AGPL`, `SSPL`) 혼입 여부 확인

### 4단계: 실행 가능한 감사 리포트 작성

심각도 순(`CRITICAL` → `HIGH` → `MEDIUM` → `LOW`)으로 정리한 표를 제시합니다:

| 심각도 | 영역 | 파일 / 위치 | 리스크 요약 | 구체적 해결 방법 |
| :--- | :--- | :--- | :--- | :--- |

리포트 마지막에는 반드시 아래 3가지를 포함합니다:
* **출시 준비 판정**: `BLOCKED` (`CRITICAL` 1건 이상), `NEEDS FIX` (`HIGH` 항목 존재), `READY`
* **지금 바로 고쳐야 할 최우선 TOP 3**
* **면책 고지**: 본 점검은 전문가 자문 전 사전 필터링 도구이며 공식 법률 자문을 대체하지 않음을 명시
