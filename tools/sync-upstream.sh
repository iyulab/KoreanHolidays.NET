#!/usr/bin/env bash
# 원본(hyunbinseo/holidays-kr)의 연도별 JSON과 tools/HolidayData.Generator/data 를 맞춘다.
#   tools/sync-upstream.sh          원본을 받아 데이터 파일을 갱신하고 C# 코드를 다시 생성한다
#   tools/sync-upstream.sh --check  갱신하지 않고 비교만 한다. 다르면 종료 코드 1
set -euo pipefail
cd "$(dirname "$0")/.."
data=tools/HolidayData.Generator/data
upstream=$(mktemp -d)
trap 'rm -rf "$upstream"' EXIT
git clone --quiet --depth 1 https://github.com/hyunbinseo/holidays-kr.git "$upstream"

shopt -s nullglob
files=("$upstream"/public/[0-9][0-9][0-9][0-9].json)
if [ ${#files[@]} -eq 0 ]; then
  echo "원본에서 연도별 데이터를 찾지 못했습니다 (구조가 바뀌었을 수 있습니다)." >&2
  exit 1
fi

if [ "${1:-}" = "--check" ]; then
  stale=0
  for f in "${files[@]}"; do
    name=$(basename "$f")
    if [ ! -f "$data/$name" ]; then
      echo "원본에만 있음: $name"
      stale=1
    elif ! diff -u --strip-trailing-cr "$data/$name" "$f"; then
      echo "원본과 다름: $name"
      stale=1
    fi
  done
  if [ "$stale" -ne 0 ]; then
    echo "tools/sync-upstream.sh 를 실행해 갱신하고 새 버전을 게시하세요." >&2
    exit 1
  fi
  echo "원본과 같습니다 (${#files[@]}개 연도)."
else
  cp "${files[@]}" "$data/"
  dotnet run --project tools/HolidayData.Generator -- src/KoreanHolidays/Generated/HolidayData.g.cs
fi
