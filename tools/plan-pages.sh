#!/bin/sh
# 기획서 PDF 를 쪽 이미지(webp)로 뽑는다. 기획서 상세(plan.html)의
# 좌우로 넘기는 뷰어가 이 그림들을 쓴다.
#
#   sh tools/plan-pages.sh assets/documents/plan/이름.pdf
#   sh tools/plan-pages.sh            (plan 폴더의 PDF 전부)
#
# 나오는 곳: assets/images/plan/이름/01.webp, 02.webp ...
# 중간 PNG 는 한 자리(.plan-page-tmp.png)를 쪽마다 덮어쓴다.
# 사이트 실행에는 필요 없는 보조 스크립트다.
#
# 주의: pdftoppm 에 출력 경로로 "-" 를 주면 표준출력이 아니라 "-.png" 라는
# 파일이 만들어진다. 반드시 아래처럼 실제 경로를 줄 것.
set -e
cd "$(dirname "$0")/.."

TMP=.plan-page-tmp

one() {
  pdf="$1"
  name=$(basename "$pdf" .pdf)
  out="assets/images/plan/$name"
  total=$(pdfinfo "$pdf" | awk '/^Pages:/{print $2}')
  mkdir -p "$out"
  echo "[$name] $total 쪽"
  n=1
  while [ "$n" -le "$total" ]; do
    num=$(printf '%02d' "$n")
    pdftoppm -r 96 -png -f "$n" -l "$n" -singlefile "$pdf" "$TMP" 2>/dev/null
    convert "$TMP.png" -resize 1600x -quality 82 "$out/$num.webp"
    n=$((n + 1))
  done
  echo "[$name] 끝 — $(ls "$out" | wc -l) 장"
}

if [ -n "$1" ]; then
  one "$1"
else
  for p in assets/documents/plan/*.pdf; do one "$p"; done
fi

echo "중간 파일 $TMP.png 는 지워도 됩니다."
