#!/usr/bin/env bash
#
# locate.sh — 通过 iap2loc Web API 设置定位并连接 iPhone
#
# 用法：
#   sh scripts/locate.sh 香港           # 预设地点
#   sh scripts/locate.sh 旧金山
#   sh scripts/locate.sh 22.2969 114.1722   # 自定义 纬度 经度
#
# 前提：iap2loc.app 已经通过 GUI 启动过并授予蓝牙权限（见 setup.sh）。
#
set -euo pipefail

API="http://127.0.0.1:8737"
CACHE_DIR="$HOME/Library/Caches/accessory-location"

# ---- 预设地点 ----
case "${1:-}" in
    香港|hk|hongkong)   LAT=22.2969; LON=114.1722; PLACE="香港尖沙咀" ;;
    澳门|macau|macao)   LAT=22.1987; LON=113.5439; PLACE="澳门" ;;
    旧金山|sf|sanfran)  LAT=37.7749; LON=-122.4194; PLACE="美国旧金山" ;;
    纽约|ny|newyork)    LAT=40.7128; LON=-74.0060; PLACE="美国纽约" ;;
    伦敦|london)        LAT=51.5074; LON=-0.1278;  PLACE="英国伦敦" ;;
    "")
        echo "用法: sh scripts/locate.sh <地点|纬度 经度>"
        echo "预设: 香港 澳门 旧金山 纽约 伦敦"
        exit 1 ;;
    *)
        # 自定义坐标
        if [[ -n "${2:-}" ]]; then
            LAT="$1"; LON="$2"; PLACE="自定义 ($LAT, $LON)"
        else
            echo "未知地点 '$1'，或自定义坐标需要两个参数：纬度 经度"
            exit 1
        fi ;;
esac

# ---- 检查控制台是否在运行 ----
if ! curl -s -o /dev/null -w "%{http_code}" "$API/" 2>/dev/null | grep -q 200; then
    echo "错误：iap2loc 控制台未运行（$API）。"
    echo "请先双击打开 iap2loc.app：open \"$CACHE_DIR\""
    exit 1
fi

# ---- 自动获取 iPhone 蓝牙 MAC ----
IPHONE_MAC=$(curl -s "$API/api/devices" 2>/dev/null | python3 -c "
import sys, json
for d in json.load(sys.stdin):
    n = d.get('name','')
    if d.get('likelyApple') and ('iPhone' in n or 'iphone' in n.lower()):
        print(d['address']); break
" 2>/dev/null)

if [[ -z "$IPHONE_MAC" ]]; then
    echo "错误：在已配对蓝牙设备中找不到 iPhone。"
    echo "确认 iPhone 与 Mac 登录同一 Apple ID 且蓝牙已开启。"
    curl -s "$API/api/devices" 2>/dev/null | python3 -m json.tool 2>/dev/null
    exit 1
fi
echo "iPhone 蓝牙 MAC: $IPHONE_MAC"

# ---- 设置目标坐标 ----
echo "设置目标: $PLACE  ($LAT, $LON)"
curl -s -X POST "$API/api/target" -H 'Content-Type: application/json' \
    -d "{\"mode\":\"point\",\"latitude\":$LAT,\"longitude\":$LON,\"quality\":1,\"satellites\":10,\"rate\":250,\"jitterMeters\":2,\"jitterAccuracy\":true,\"accuracyMin\":3,\"accuracyMax\":8}" \
    >/dev/null

# ---- 清掉旧会话，建立新会话 ----
curl -s -X POST "$API/api/stop-all" -H 'Content-Type: application/json' >/dev/null 2>&1 || true
sleep 2
RESULT=$(curl -s -X POST "$API/api/sessions" -H 'Content-Type: application/json' \
    -d "{\"transport\":\"bt\",\"mac\":\"$IPHONE_MAC\",\"identity\":\"\",\"rate\":250,\"label\":\"iPhone\"}" 2>/dev/null)
echo "会话: $RESULT"

# ---- 监控连接状态 ----
echo
echo "监控连接（最多 30 秒）..."
for i in $(seq 1 15); do
    read -r AUTH SUB SENT LINK < <(curl -s "$API/api/state" 2>/dev/null | python3 -c "
import sys, json
d = json.load(sys.stdin)
s = d.get('sessions', [{}])
s = s[0] if s else {}
print(s.get('authenticated'), s.get('subscribed'), s.get('sent'), s.get('link'))
" 2>/dev/null)
    printf "  [%02d] auth=%s subscribed=%s sent=%s link=%s\n" "$i" "$AUTH" "$SUB" "$SENT" "$LINK"
    if [[ "$AUTH" == "True" ]]; then
        break
    fi
    sleep 2
done

cat <<EOF

=== 现在在 iPhone 上操作 ===
1. 设置 > 隐私与安全性 > 定位服务 → 关掉，等 10 秒，再打开
2. 打开"地图"，点定位箭头，确认蓝点跳到 $PLACE
3. 打开"健康" App → 头像 > 健康核对清单 → 把"不可用"的功能逐个点"设置"开通

保持本终端运行。开通完后按 Ctrl+C，或运行 sh scripts/stop.sh 收尾。
EOF
