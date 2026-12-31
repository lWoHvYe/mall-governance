#!/usr/bin/env bash
# mall-governance 机械 guard（L1.8 红线，试点方案 §8）
# 1) 禁契约本体副本：无 contracts/ 目录、无 .proto/.proto.baseline/openapi 制品
# 2) 仓内 Markdown 相对链接可达
# 本地手跑；推远程后挂入必需检查。
set -euo pipefail
cd "$(dirname "$0")/.."
fail=0

# --- 1. 契约副本检查 ---
if [ -d contracts ]; then
  echo "FAIL: 根目录存在 contracts/ —— 本仓不存契约本体（L1.8）"; fail=1
fi
while IFS= read -r f; do
  echo "FAIL: 发现契约制品副本: $f"; fail=1
done < <(find . -path ./.git -prune -o -type f \( -name '*.proto' -o -name '*.proto.baseline.json' -o -path '*/openapi/*.yaml' -o -path '*/openapi/*.json' \) -print)

# --- 2. 相对链接检查 ---
while IFS= read -r doc; do
  dir=$(dirname "$doc")
  grep -oE '\]\([^)]+\)' "$doc" 2>/dev/null | sed -e 's/^](//' -e 's/)$//' | while IFS= read -r link; do
    case "$link" in
      http*|"#"*|mailto:*|*':*'*) continue ;;
    esac
    target="${link%%#*}"
    [ -z "$target" ] && continue
    if [ ! -e "$dir/$target" ]; then
      echo "FAIL: 断链 $doc -> $link"
      exit 42
    fi
  done && true
  if [ $? -eq 42 ]; then fail=1; fi
done < <(find . -path ./.git -prune -o -type f -name '*.md' -print)

if [ "$fail" -ne 0 ]; then
  echo "guard: FAILED"; exit 1
fi
echo "guard: OK（无契约副本，相对链接全部可达）"
