#!/usr/bin/env bash
# K-app-checklist quick_scan.sh
# 1인 개발자·인디 메이커를 위한 의존성 0개 출시 전 정적 보안 스캐너
# 사용법: bash quick_scan.sh [프로젝트_경로]

set -euo pipefail

TARGET="${1:-.}"

if [ ! -d "$TARGET" ]; then
  echo "[오류] 디렉터리를 찾을 수 없습니다: $TARGET" >&2
  exit 1
fi

python3 - "$TARGET" << 'PYEOF'
import os
import re
import subprocess
import sys

target = os.path.abspath(sys.argv[1])

EXCLUDE_DIRS = {
    ".git", "node_modules", ".next", "dist", "build", ".venv", "venv",
    "Pods", ".dart_tool", "coverage", "__pycache__", ".turbo", ".nuxt"
}
EXCLUDE_FILES = {
    "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "quick_scan.sh"
}
BINARY_EXTS = {
    ".png", ".jpg", ".jpeg", ".gif", ".webp", ".ico", ".pdf", ".zip", ".gz",
    ".tar", ".mp4", ".mp3", ".mov", ".woff", ".woff2", ".ttf", ".otf",
    ".heic", ".epub", ".hwp", ".exe", ".dll", ".so", ".dylib", ".jar"
}

RULES = [
    ("CRITICAL", "하드코딩된 API 키 또는 비밀키 의심",
     re.compile(r"(sk-[a-zA-Z0-9]{20,}|sk_live_[a-zA-Z0-9]{16,}|AIza[0-9A-Za-z_-]{35}|ghp_[0-9A-Za-z]{36}|AKIA[0-9A-Z]{16}|-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----)")),
    ("CRITICAL", "하드코딩된 JWT Fallback 토큰 (Fail-Closed 위반 위험)",
     re.compile(r"\|\|\s*['\"]eyJ[a-zA-Z0-9_-]{20,}")),
    ("CRITICAL", "클라이언트 공개 환경변수(NEXT_PUBLIC_/VITE_ 등)에 비밀키 노출 의심",
     re.compile(r"(NEXT_PUBLIC|VITE|EXPO_PUBLIC|REACT_APP)_[A-Z0-9_]*(SECRET|SERVICE_ROLE|PRIVATE_KEY|ADMIN_KEY)")),
    ("CRITICAL", "하드코딩된 관리자/대시보드 비밀번호 또는 토큰 의심",
     re.compile(r"(admin_?pass(?:word)?|dashboard_?pass(?:word)?|ADMIN_SECRET|ADMIN_TOKEN)\s*[:=]\s*['\"][^'\"]{3,}['\"]", re.I)),
    ("CRITICAL", "전면 개방된 Firebase 보안 규칙 (allow ... if true)",
     re.compile(r"allow\s+(?:read|write|read,\s*write):\s*if\s+true")),
    ("HIGH", "Supabase service_role 키 참조 (반드시 서버 전용인지 확인)",
     re.compile(r"SUPABASE_SERVICE_ROLE_KEY|service_role")),
    ("HIGH", "시스템 프롬프트 문자열 결합 의심 (프롬프트 인젝션 위험)",
     re.compile(r"(?:role['\"]?\s*:\s*['\"]system['\"].*\$\{|systemPrompt.*\+.*(?:req\.body|input|query|user))")),
    ("HIGH", "Android 평문 HTTP 통신 허용 (usesCleartextTraffic=\"true\")",
     re.compile(r'usesCleartextTraffic\s*=\s*"true"')),
    ("HIGH", "iOS 임의 HTTP 통신 허용 (NSAllowsArbitraryLoads)",
     re.compile(r"NSAllowsArbitraryLoads")),
    ("MEDIUM", "프론트엔드 관리자 권한 체크 감지 (서버 API·DB 이중 보안 확인 필요)",
     re.compile(r"(?:isAdmin|role\s*===\s*['\"]admin['\"])")),
    ("MEDIUM", "잠재적 XSS 위험 지점 (dangerouslySetInnerHTML / v-html)",
     re.compile(r"dangerouslySetInnerHTML|v-html")),
    ("MEDIUM", "와일드카드 CORS 설정 (Access-Control-Allow-Origin: *)",
     re.compile(r"Access-Control-Allow-Origin['\"]?\s*[:=,]\s*['\"]?\*")),
]

print("==========================================")
print(" K-app-checklist 빠른 보안 스캔")
print(f" 대상 경로: {target}")
print("==========================================\n")

# 1. Git 추적 민감 파일 점검
print(">>> 1. Git에 추적 중인 민감 파일 점검...")
if os.path.isdir(os.path.join(target, ".git")):
    try:
        out = subprocess.check_output(["git", "-C", target, "ls-files"], text=True, stderr=subprocess.DEVNULL)
        sens_re = re.compile(r"(^\.env$|\.env\.|serviceAccountKey|firebase-adminsdk|\.pem$|\.p12$|\.jks$|id_rsa)")
        tracked = [f for f in out.splitlines() if sens_re.search(f)]
        if tracked:
            print("[CRITICAL] Git에 민감 파일이 추적되고 있습니다:")
            for f in tracked[:15]:
                print(f"  - {f}")
        else:
            print("[양호] Git에 추적 중인 .env 또는 인증서 키 파일이 없습니다.")
    except Exception:
        print("[안내] git ls-files 조회에 실패했습니다.")
else:
    print("[안내] Git 저장소가 아닙니다 (git ls-files 점검 생략).")
print("")

# 2. 정적 패턴 스캔
findings = {title: (sev, []) for sev, title, _ in RULES}

for root, dirs, files in os.walk(target):
    dirs[:] = [d for d in dirs if d not in EXCLUDE_DIRS]
    for fname in files:
        if fname in EXCLUDE_FILES or fname.endswith(".lock"):
            continue
        ext = os.path.splitext(fname)[1].lower()
        if ext in BINARY_EXTS:
            continue
        fpath = os.path.join(root, fname)
        try:
            if os.path.getsize(fpath) > 2 * 1024 * 1024:
                continue
            with open(fpath, "r", encoding="utf-8", errors="ignore") as f:
                for lineno, line in enumerate(f, 1):
                    for sev, title, regex in RULES:
                        if len(findings[title][1]) >= 10:
                            continue
                        if regex.search(line):
                            rel = os.path.relpath(fpath, target)
                            snippet = line.strip()[:100]
                            findings[title][1].append(f"{rel}:{lineno}: {snippet}")
        except Exception:
            continue

print(">>> 2. 정적 보안 패턴 스캔 결과...")
total_hits = 0
for sev, title, _ in RULES:
    hits = findings[title][1]
    if hits:
        total_hits += len(hits)
        print(f"[{sev}] {title}")
        for h in hits:
            print(f"  - {h}")
        print("")

if total_hits == 0:
    print("[양호] 뚜렷한 정적 보안 위험 패턴이 발견되지 않았습니다.\n")

# 3. 프로젝트 매니페스트 및 추가 점검 안내
print(">>> 3. 감지된 프로젝트 스택 및 추가 점검 안내...")
hints = []
if os.path.isfile(os.path.join(target, "package.json")):
    hints.append("Node.js 프로젝트 감지 → 추천 명령어: npx license-checker --summary && npm audit")
if os.path.isfile(os.path.join(target, "vercel.json")):
    try:
        with open(os.path.join(target, "vercel.json"), "r", encoding="utf-8", errors="ignore") as vf:
            vtxt = vf.read()
        if "X-Frame-Options" not in vtxt and "Strict-Transport-Security" not in vtxt:
            hints.append("vercel.json 감지 → 기본 HTTP 보안 헤더(X-Frame-Options, HSTS, X-Content-Type-Options) 누락 여부 점검")
    except Exception:
        pass
if os.path.isfile(os.path.join(target, "pubspec.yaml")):
    hints.append("Flutter/Dart 프로젝트 감지 → PrivacyInfo.xcprivacy 및 AndroidManifest.xml 점검")
if os.path.isfile(os.path.join(target, "requirements.txt")) or os.path.isfile(os.path.join(target, "pyproject.toml")):
    hints.append("Python 프로젝트 감지 → pip-licenses 및 pip-audit 점검")
if os.path.isfile(os.path.join(target, "firebase.json")):
    hints.append("Firebase 감지 → firestore.rules 및 storage.rules 점검")
if os.path.isdir(os.path.join(target, "supabase")):
    hints.append("Supabase 감지 → public 스키마 전체 테이블 RLS 활성화 및 자동 백업(PITR) 점검")

if hints:
    for h in hints:
        print(f"  - {h}")
else:
    print("  - 정적/경량 프로젝트 (루트에 패키지 매니페스트 없음)")

print("\n==========================================")
print(" 스캔 완료. 위 탐지 항목을 검토하세요.")
print("==========================================")
PYEOF
