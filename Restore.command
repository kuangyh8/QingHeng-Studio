#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
for client in /Applications/{ChatGPT,Codex}.app "$HOME"/Applications/{ChatGPT,Codex}.app; do
  if [[ "$(plutil -extract CFBundleIdentifier raw "$client/Contents/Info.plist" 2>/dev/null || true)" == com.openai.codex ]]; then break; fi
  client=""
done
[[ -n "$client" ]] || { echo '请先在 Applications 中安装标识为 com.openai.codex 的客户端。'; exit 1; }
player=player/build/DragonCodexBoot.app
skin=青珩湖月.app
if [[ ! -d "$player" ]]; then bash player/scripts/test-macos.sh; fi
if [[ ! -d "$skin" ]]; then zsh source/build.sh; fi
for app in "$player" "$skin"; do codesign --verify --deep --strict "$app"; done
"$player/Contents/MacOS/DragonCodexBootMac" --self-test
resources="$player/Contents/Resources"
[[ -s "$resources/media/startup.mp4" ]]
if [[ ${1:-} == --check ]]; then echo "检查通过，目标为 ${client}。未安装。"; exit 0; fi
apps="$HOME/Applications"
support="$HOME/Library/Application Support/DragonCodexBoot"
label=community.dragoncodexboot.codex-watcher
plist="$HOME/Library/LaunchAgents/$label.plist"
domain="gui/$(id -u)"
for dest in "$apps/DragonCodexBoot.app" "$apps/$skin" "$plist" "$support/launcher.json" "$support/media/startup.mp4"; do
  if [[ -e "$dest" || -L "$dest" ]]; then echo "检测到已有文件，已停止。请先备份并移走 $dest"; exit 1; fi
done
mkdir -p "$apps" "$support/media"
ditto "$player" "$apps/DragonCodexBoot.app"
ditto "$skin" "$apps/$skin"
cp "$resources/launcher.macos.example.json" "$support/launcher.json"
cp "$resources/media/startup.mp4" "$support/media/startup.mp4"
defaults write studio.qingheng.lake auto -bool false
defaults write studio.qingheng.lake alpha -float 0.50
"$apps/DragonCodexBoot.app/Contents/MacOS/DragonCodexBootMac" --install-integration
launchctl bootstrap "$domain" "$plist"
launchctl print "$domain/$label" >/dev/null
echo '播放器已加入登录项。请打开青珩面板，按需授权表情联动，再点「启用并打开 ChatGPT」。'
open "$apps/$skin"
