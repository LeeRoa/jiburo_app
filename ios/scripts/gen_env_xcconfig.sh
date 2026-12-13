#!/bin/sh
# 프로젝트 루트의 .env에서 iOS용 ios/Flutter/Env.xcconfig를 만든다 (Info.plist의 $(KAKAO_NATIVE_APP_KEY)에 사용).
# iOS 빌드 전에 실행: sh ios/scripts/gen_env_xcconfig.sh   (.env를 바꾼 뒤에도 다시 실행)
set -e
cd "$(dirname "$0")/../.."
[ -f .env ] || { echo "ERROR: .env가 없습니다. cp .env.example .env 후 값을 채우세요." >&2; exit 1; }
KEY=$(grep -E '^KAKAO_NATIVE_APP_KEY=' .env | head -1 | cut -d= -f2- | tr -d '\r' | sed 's/[[:space:]]*$//')
[ -n "$KEY" ] || { echo "ERROR: .env의 KAKAO_NATIVE_APP_KEY가 비어 있습니다." >&2; exit 1; }
printf 'KAKAO_NATIVE_APP_KEY=%s\n' "$KEY" > ios/Flutter/Env.xcconfig
echo "ios/Flutter/Env.xcconfig 생성 완료"
