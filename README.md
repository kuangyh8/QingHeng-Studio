# 青珩 · 湖月

为 ChatGPT 制作的国风动态皮肤与开场动画，包含 macOS 窗口画层和 Chrome / Edge 扩展。可在本地预览抬眸、眨眼和微笑等表情。

![离线模拟会话预览](Preview.png)

[有声开场](media/青珩湖月.mp4) · [皮肤演示](Demo.mp4) · [Mac 应用下载](https://github.com/kuangyh8/QingHeng-Studio/releases/tag/v3.0.2) · [使用说明](使用说明.md)

## 快速体验

- **离线预览**　下载并解压完整仓库，用浏览器打开 `Preview.html`，可模拟发送消息和重播开场。
- **Mac**　Apple 芯片机型可从 Release 下载应用。应用仅做本地签名，未经 Apple 公证。也可安装 Xcode 命令行工具，在项目根目录执行 `zsh source/build.sh`，打开生成的「青珩湖月.app」。表情联动需单独授权辅助功能。
- **网页**　在 Chrome 或 Edge 扩展管理页打开开发者模式，加载已解压的 `web` 文件夹，刷新 chatgpt.com。

## 还原带配乐的开场

[青珩湖月.mp4](media/青珩湖月.mp4) 是 14 秒、1920 × 1080 的有声成片。原机由独立的 DragonCodexBoot 播放，播放器本身不在本仓库。已有该组件时，先备份其 `~/Library/Application Support/DragonCodexBoot/media/startup.mp4`，再用成片的副本替换该文件，保持文件名为 `startup.mp4`。关闭青珩面板的冷启动开场，避免重复播放。

Mac 画层与网页扩展内置的是无声动画。另存有 [无声开场](Lake.mp4)、[配乐 WAV](media/湖月.wav) 和 [配乐 MP3](media/湖月.mp3)。人物图层与动画逻辑在 `web/`，Mac 源码和构建脚本在 `source/`。

## 可选开发工具

在根目录安装 Node.js 依赖 `npm install --no-save playwright`，再执行 `npx playwright install chromium`。运行 `node source/test.cjs` 可测试预览和模拟网页。安装 FFmpeg 后执行 `zsh source/render.sh` 会重新生成并覆盖无声版 Lake.mp4。

本项目为个人定制作品，与 OpenAI 无隶属关系。预览使用模拟对话。图标许可见 [Lucide LICENSE](source/Lucide-LICENSE.txt)。
