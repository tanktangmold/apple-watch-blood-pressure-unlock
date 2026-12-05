#!/usr/bin/env bash
#
# setup.sh — 下载并安装 iap2loc（bundled 版，内置 MFi 身份）
#
# 作用：把 iap2loc-macos-*-bundled.dmg 下载到缓存目录、挂载、提取 .app。
# 之后需要你手动双击一次 .app 来授予蓝牙权限（脚本无法代劳）。
#
set -euo pipefail

VERSION="v0.2.3"
CACHE_DIR="$HOME/Library/Caches/accessory-location"

# 自动识别 CPU 架构
ARCH=$(uname -m)
if [[ "$ARCH" == "arm64" ]]; then
    DMG_NAME="iap2loc-macos-arm64-bundled.dmg"
else
    DMG_NAME="iap2loc-macos-x64-bundled.dmg"
fi
DMG_URL="https://github.com/D1ngtalk/iap2loc/releases/download/${VERSION}/${DMG_NAME}"
DMG_PATH="$CACHE_DIR/$DMG_NAME"
APP_PATH="$CACHE_DIR/iap2loc.app"
BIN_PATH="$CACHE_DIR/iap2loc"

mkdir -p "$CACHE_DIR"

if [[ -x "$BIN_PATH" && -d "$APP_PATH" ]]; then
    echo "✓ iap2loc 已安装：$APP_PATH"
    exit 0
fi

echo "=== 下载 iap2loc ${VERSION} (${ARCH}) ==="
if [[ ! -f "$DMG_PATH" ]]; then
    curl -L -C - --retry 3 --retry-delay 5 --progress-bar \
        -o "$DMG_PATH.part" "$DMG_URL"
    mv "$DMG_PATH.part" "$DMG_PATH"
fi
echo "✓ 下载完成：$DMG_PATH"

echo "=== 挂载 DMG ==="
MOUNT_POINT=$(hdiutil attach "$DMG_PATH" -nobrowse -readonly 2>/dev/null \
    | grep "/Volumes" | sed 's/.*\(\/Volumes\/.*\)/\1/' | head -1)
if [[ -z "$MOUNT_POINT" || ! -d "$MOUNT_POINT" ]]; then
    echo "错误：挂载失败"; exit 1
fi
echo "✓ 挂载于：$MOUNT_POINT"

echo "=== 提取 iap2loc.app ==="
if [[ ! -d "$MOUNT_POINT/iap2loc.app" ]]; then
    echo "错误：DMG 中找不到 iap2loc.app"
    hdiutil detach "$MOUNT_POINT" -quiet 2>/dev/null || true
    exit 1
fi
rm -rf "$APP_PATH"
cp -R "$MOUNT_POINT/iap2loc.app" "$APP_PATH"
ln -sf "$APP_PATH/Contents/MacOS/iap2loc" "$BIN_PATH"
hdiutil detach "$MOUNT_POINT" -quiet 2>/dev/null || true
echo "✓ 已安装到：$APP_PATH"

cat <<EOF

=== 接下来要手动做两步（脚本无法代劳）===

1. 移除 Gatekeeper 隔离标记：
     xattr -dr com.apple.quarantine "$APP_PATH"

2. 双击打开 .app 一次，授予蓝牙权限：
     open "$CACHE_DIR"
   在 Finder 里双击 iap2loc.app → 弹出安全提示点"打开"
   （或 系统设置 > 隐私与安全性 > 底部"仍要打开"）→ 允许蓝牙权限

   成功后会自动打开浏览器控制台 http://127.0.0.1:8737/

完成后运行：  sh scripts/locate.sh 香港
EOF
