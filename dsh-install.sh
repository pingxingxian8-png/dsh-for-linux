#!/usr/bin/env bash
# DSH for Linux 用户级一键安装/卸载脚本（无需 root）
#
# 安装:  bash dsh-install.sh [--deb <deb路径>]
# 卸载:  bash dsh-install.sh --uninstall
#
# 动作: 解包 deb 到 ~/Applications/dsh-desktop，创建应用菜单项和桌面快捷方式
#       （黄色鲸鱼图标、名称 DSH for Linux），刷新 KDE 菜单缓存。

set -euo pipefail

APP_DIR="$HOME/Applications/dsh-desktop"
BIN_DIR="$APP_DIR/opt/DeepSeek Harness"
DESKTOP_FILE="$HOME/.local/share/applications/deepseek-harness.desktop"
DESKTOP_SHORTCUT="$HOME/桌面/deepseek-harness.desktop"
ICON_DIR="$HOME/.local/share/icons/hicolor/512x512/apps"
ICON_FILE="$ICON_DIR/dsh-for-linux.png"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

UNINSTALL=0
DEB=""
for a in "$@"; do
  case "$a" in
    --uninstall) UNINSTALL=1 ;;
    --deb) DEB=pending ;;
    --deb=*) DEB="${a#--deb=}" ;;
    *) echo "Unknown argument: $a"; exit 2 ;;
  esac
done
if [ "${DEB:-}" = pending ]; then echo "--deb 需要跟一个 deb 路径"; exit 2; fi
if [ "$UNINSTALL" != 1 ] && [ -z "$DEB" ]; then
  # 默认取脚本同目录下的 deb
  DEB="$(ls "$SCRIPT_DIR"/deepseek-harness-*.deb 2>/dev/null | head -1 || true)"
  [ -z "$DEB" ] && { echo "No deb found; pass --deb <path>"; exit 2; }
fi

# 停掉正在运行的实例
PIDS=$(ps -eo pid=,comm= | awk '$2 ~ /^deepseek/ {print $1}')
if [ -n "$PIDS" ]; then echo "Stopping running instance: $PIDS"; kill $PIDS 2>/dev/null || true; sleep 2; fi

if [ "$UNINSTALL" = 1 ]; then
  rm -rf "$APP_DIR"
  rm -f "$DESKTOP_FILE" "$DESKTOP_SHORTCUT" "$ICON_FILE"
  update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
  command -v kbuildsycoca6 >/dev/null && kbuildsycoca6 >/dev/null 2>&1
  echo "Uninstalled (session data ~/.dsh and login cache ~/.config/@deepseek-ai are kept)."
  exit 0
fi

# 1. 解包
[ -f "$DEB" ] || { echo "Cannot find deb: $DEB"; exit 1; }
rm -rf "$APP_DIR"
dpkg-deb -x "$DEB" "$APP_DIR"
[ -x "$BIN_DIR/deepseek-harness" ] || { echo "Main executable missing after extraction"; exit 1; }
echo "Extracted: $(du -sh "$APP_DIR" | cut -f1) → $APP_DIR"

# 2. 图标（包内自带的官方 icon.png 是深色；黄色版优先用包内 resources/icon.png 染色不可行，
#    因此图标由安装包同目录的 dsh-for-linux.png 提供；没有则回退官方深色图标）
mkdir -p "$ICON_DIR"
if [ -f "$SCRIPT_DIR/dsh-for-linux.png" ]; then
  cp "$SCRIPT_DIR/dsh-for-linux.png" "$ICON_FILE"; ICON_NAME=dsh-for-linux
else
  cp "$BIN_DIR/resources/icon.png" "$ICON_FILE"; ICON_NAME=dsh-for-linux
  echo "（未找到黄色图标文件，桌面图标使用官方深色版）"
fi

# 3. 菜单项 + 桌面快捷方式
cat > "$DESKTOP_FILE" <<EOF
[Desktop Entry]
Name=DSH for Linux
Exec="$BIN_DIR/deepseek-harness" --no-sandbox --ozone-platform=x11 --disable-gpu --in-process-gpu %U
Terminal=false
Type=Application
Icon=$ICON_NAME
StartupWMClass=DeepSeek Harness
Comment=DeepSeek Harness desktop client (community Linux port, unsigned)
MimeType=x-scheme-handler/dsh;
Categories=Development;
EOF
cp "$DESKTOP_FILE" "$DESKTOP_SHORTCUT"
chmod +x "$DESKTOP_SHORTCUT"
command -v gio >/dev/null && gio set "$DESKTOP_SHORTCUT" metadata::trusted true 2>/dev/null || true

# 4. 刷新缓存
update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
command -v kbuildsycoca6 >/dev/null && kbuildsycoca6 >/dev/null 2>&1

echo "Installed:"
echo "  menu entry / desktop shortcut: DSH for Linux"
echo "  launch: double-click the desktop icon, or $BIN_DIR/deepseek-harness --no-sandbox --ozone-platform=x11 --disable-gpu --in-process-gpu"
echo "  uninstall: bash $SCRIPT_DIR/$(basename "${BASH_SOURCE[0]}") --uninstall"
