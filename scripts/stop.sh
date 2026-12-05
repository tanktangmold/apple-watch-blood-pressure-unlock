#!/usr/bin/env bash
#
# stop.sh — 停止坐标推送并退出 iap2loc
#
set -euo pipefail

API="http://127.0.0.1:8737"

echo "=== 停止所有坐标推送 ==="
curl -s -X POST "$API/api/stop-all" -H 'Content-Type: application/json' >/dev/null 2>&1 \
    && echo "✓ 推送已停止" || echo "（控制台未运行，跳过）"

echo "=== 退出 iap2loc ==="
if pgrep -f "iap2loc.app/Contents/MacOS/iap2loc" >/dev/null 2>&1; then
    pkill -f "iap2loc.app/Contents/MacOS/iap2loc" && echo "✓ iap2loc 已退出"
else
    echo "（iap2loc 未运行）"
fi

cat <<'EOF'

=== 收尾提醒 ===
在 iPhone 上：
  1. 关掉飞行模式（如果开了）
  2. 打开"地图"确认定位恢复到真实位置

功能维护：
  - 前 30 天为基线采集期，手表后台收集数据，期间不会有通知
  - 不要手动关闭已开通的功能开关（关了再开需重跑本流程）
  - 系统大版本更新后若被重置，重新运行 sh scripts/locate.sh 香港 即可
EOF
