# 青珩 · 湖月

为 ChatGPT 制作的国风动态皮肤与开场动画，包含 macOS 窗口画层和 Chrome / Edge 扩展。可在本地预览抬眸、眨眼和微笑等表情。

![离线模拟会话预览](Preview.png)

[有声开场](media/青珩湖月.mp4) · [皮肤演示](Demo.mp4) · [Mac 完整恢复包](https://github.com/kuangyh8/QingHeng-Studio/releases/latest) · [使用说明](使用说明.md)

## 快速体验

- **离线预览**　下载并解压完整仓库，用浏览器打开 `Preview.html`，可模拟发送消息和重播开场。
- **Mac**　Apple 芯片机型可从 Release 下载应用。应用仅做本地签名，未经 Apple 公证。也可安装 Xcode 命令行工具，在项目根目录执行 `zsh source/build.sh`，打开生成的「青珩湖月.app」。表情联动需单独授权辅助功能。
- **网页**　在 Chrome 或 Edge 扩展管理页打开开发者模式，加载已解压的 `web` 文件夹，刷新 chatgpt.com。

## 换到新 Mac

1. 先安装桌面客户端。原机的 ChatGPT.app 标识为 `com.openai.codex`。播放器与画层依赖这个标识，其他标识的客户端可使用网页版皮肤。播放器要求 macOS 13 或更新版本。
2. Apple 芯片 Mac 从 [Releases](https://github.com/kuangyh8/QingHeng-Studio/releases/latest) 下载 **QingHeng-Restore-arm64.zip**，完整解压。也可下载源码，在装有 Xcode 命令行工具的 Mac 上从项目根目录运行 `bash Restore.command` 本地构建并安装。两款应用均为本地签名，未经 Apple 公证。如被系统阻止，请使用源码构建，保留系统安全设置。
3. 双击解压目录的 **Restore.command**。它把两款应用装入当前用户的 Applications，复制配乐版视频和配置至 `~/Library/Application Support/DragonCodexBoot/`，注册播放器登录项，将画层浓度设为 50%，关闭画层自带的无声开场。遇到已有安装文件会停止，避免覆盖。仅检查可运行 `bash Restore.command --check`，源码版会先构建。
4. 在青珩面板按需开启表情联动，换机后需要重新授予辅助功能权限。点击「启用并打开 ChatGPT」。保存工作后完全退出客户端，再点原图标验证有声开场。登录后播放器自动运行，画层需单独打开并启用。
5. 移除播放器可在解压目录运行 `bash player/scripts/uninstall-codex-integration.sh`，会保留视频和配置。退出青珩后可单独移除皮肤应用。

[DragonCodexBoot 播放器源码](player/) 按 [MIT 许可](player/LICENSE) 分发，随包视频已换为 [青珩湖月有声版](media/青珩湖月.mp4)（14 秒，1920 × 1080）。该许可不涵盖青珩人物、配乐或视频。

Mac 画层与网页扩展内置的是无声动画。另存有 [无声开场](Lake.mp4)、[配乐 WAV](media/湖月.wav) 和 [配乐 MP3](media/湖月.mp3)。人物图层与动画逻辑在 `web/`，Mac 源码和构建脚本在 `source/`。

## 可选开发工具

在根目录安装 Node.js 依赖 `npm install --no-save playwright`，再执行 `npx playwright install chromium`。运行 `node source/test.cjs` 可测试预览和模拟网页。安装 FFmpeg 后执行 `zsh source/render.sh` 会重新生成并覆盖无声版 Lake.mp4。

本项目为个人定制作品，与 OpenAI 无隶属关系。预览使用模拟对话。图标许可见 [Lucide LICENSE](source/Lucide-LICENSE.txt)。
