# K-app-checklist 기여 가이드 (Contributing)

`K-app-checklist`는 한국 1인 개발자·인디 메이커들이 **출시 전 보안·법령·스토어 반려(리젝) 실수를 함께 줄이기 위해 만드는 MIT 오픈소스**입니다.  
작은 체크 항목 1줄, 실제 겪은 리젝 사례 1건, 새로운 탐지 패턴 1개도 큰 도움이 됩니다!

---

## 🙌 3분 만에 기여하는 방법

### 이런 기여를 환영합니다
1. **스토어 반려(리젝) 사례 추가** (`references/checklist-store-rejections.md`)
   - App Store / Google Play에서 실제로 겪은 반려 사유와 해결 방법 1건 추가
2. **보안·운영 체크 항목 보강** (`references/checklist-security.md`)
   - 국내 결제사(토스페이먼츠, 포트원, 카카오페이), 소셜 로그인(카카오/네이버/애플), BaaS(Supabase, Firebase), 프레임워크(Next.js, Flutter, React Native 등) 실전 주의사항 추가
3. **법령·규정 업데이트** (`references/checklist-k-compliance.md`)
   - 개인정보보호법(PIPA), 전자상거래법, 위치정보법, GDPR, 스토어 최신 정책 반영
4. **정적 스캐너 규칙 추가** (`scripts/quick_scan.sh`)
   - 새로운 API 키 패턴이나 보안 취약점 탐지 정규식 추가
5. **쉬운 용어 정리집 보강 & 영문 번역** (`README.md`)
   - 초보 개발자를 위한 보안/법률 용어 추가 또는 영문 문서 기여

---

## 🔀 PR(Pull Request) 제출 절차

1. 이 저장소를 **Fork**합니다.
2. 새 브랜치를 만듭니다 (`git checkout -b feat/add-rejection-case`).
3. 해당하는 마크다운 파일 또는 스크립트를 수정합니다.
   - 체크리스트 항목은 **1~3줄로 명확하게 ("무엇이 문제인지 + 어떻게 해결하는지")** 적어주세요.
   - 개인 프로젝트의 민감한 키·도메인·개인정보가 포함되지 않았는지 확인해 주세요.
4. 커밋 후 Push하고 **Pull Request**를 열어주세요!
   ```bash
   git add .
   git commit -m "docs: add App Store subscription rejection case"
   git push origin feat/add-rejection-case
   ```

검토 후 빠르게 Merge해 드립니다. 함께 좋은 오픈소스를 만들어 주셔서 감사합니다! 🛡️
