<p align="center">
  <img src="docs/images/app-icon.png" alt="粤学粤爱 App Icon" width="140" />
</p>

<h1 align="center">粤学粤爱 · YueXue YueAi</h1>

<p align="center">
  <strong>离线优先的 macOS 粤语学习应用 —— 用「我的语言」学粤语。</strong>
</p>

<p align="center">
  <a href="README.md">English</a> · macOS 14+ · Swift 6.3 · MIT License
</p>

---

## 关于

**粤学粤爱** 是一款原生 macOS 粤语学习应用，内置 400 词词库、6 个配图生活场景对话、预生成的神经粤语发音，以及可选的 AI 伴学伙伴——默认完全离线可用。

它的特别之处在于：**界面与 AI 讲解跟随「我的语言」**（简体中文 / 繁體中文 / English），而学习材料始终保持地道粤语并附粤拼。你可以用英文看讲解、把界面切到繁体、或随时回到简体，粤语原文与粤拼不会丢失。

核心学习闭环轻量且完全离线：词卡、四选一测验、可搜索词库、带发音的场景对话、本地进度统计。AI 聊天、讲解与动态出题是可选项，不可用时优雅降级，不影响其他功能。

---

## 界面截图

<p align="center">
  <img src="docs/images/screenshot-word-card.jpg" alt="词卡界面" width="100%" />
</p>
<p align="center"><em>词卡：插画、粤拼开关、神经发音、AI 讲解、三态掌握度。</em></p>

<p align="center">
  <img src="docs/images/screenshot-scenarios.jpg" alt="场景对话界面" width="100%" />
</p>
<p align="center"><em>场景对话：茶餐厅插画与逐句粤拼、发音按钮。</em></p>

<p align="center">
  <img src="docs/images/screenshot-ai-tutor.jpg" alt="AI 伴学界面" width="100%" />
</p>
<p align="center"><em>AI 伴学：用你选择的语言讲解、聊天与动态出题。</em></p>

---

## 功能一览

- **词卡与闯关测验**：400 个精选词，12 个分类，每词含粤拼、释义、例句与专属插画；三态掌握度（认识 / 模糊 / 不认识）用 SwiftData 持久化。
- **可搜索词库**：按分类筛选，按汉字 / 粤拼 / 释义搜索，一眼看到掌握度，点按即发音。
- **生活场景对话**：6 个自编粤语场景（茶餐厅、搭地铁、买票、问路、购物、睇戏），共 42 句，逐句显示粤拼与发音。
- **自然神经发音**：内置 442 个用微软免费神经粤语语音（`zh-HK-HiuGaaiNeural`）预生成的 MP3——不用系统声音、不联网、无需 key。
- **三语言界面**：简体中文 / 繁體中文 / English，切换后主窗口立即刷新。
- **AI 伴学（可选）**：词语讲解、自由对话、动态出题，用你选的语言回答并始终附粤拼；支持 Anthropic 原生 Messages API、任意 OpenAI Chat Completions 兼容服务。

## 技术亮点

- **自研粤拼引擎**（`JyutpingEngine`）：基于 Trie 的最长匹配标注，支持词级读音覆盖单字默认读音，独立单元测试覆盖。
- **统一 AI 客户端**（`CantoneseCore/AITutor`）：一套接口支持两种协议——OpenAI 兼容 Chat Completions 与 Anthropic 原生 Messages API（`x-api-key` + `anthropic-version`）。所有失败都映射为非抛出的 `Result`，端点不可达也不会崩溃。
- **集中式本地化**（`L10n`）：可注入语言、可测试的文案表，渲染时读取，`AppLanguage` 持久化到 `UserDefaults`。
- **资源随包**（`Bundle.module`）：JSON 内容、442 个音频、406 张插画均由 SwiftPM 资源处理，通过 `ImageLoader` / `OnlineAudioPlayer` 加载。
- **纯 SwiftPM**：无第三方依赖，不手写 `.xcodeproj`；18 个测试套件共 84 个单元测试。

## 运行方式

### 1. 从源码运行

```bash
git clone https://github.com/wuuwuu26/cantonese-mac-app.git
cd cantonese-mac-app
swift run
```

### 2. 打包成 `.app`

```bash
./scripts/package-app.sh
# 生成 ./CantoneseMac.app（显示名：粤学粤爱）
# 可指定输出目录：./scripts/package-app.sh /path/to/output
```

脚本会执行 release 构建，必要时从 `Assets/AppIcon.png` 生成 `AppIcon.icns`，并拷入 SwiftPM 资源包，确保移动 `.app` 后内容仍可用。

### 3. 用 Xcode 打开

```bash
open Package.swift
```

选择 `CantoneseMac` scheme 运行。

### 4. 运行测试

```bash
swift test
```

> **分发说明**：当前二进制是 x86_64，Apple Silicon 需安装 Rosetta 2。App 未签名，首次打开请右键 →「打开」，或执行 `xattr -cr /path/to/CantoneseMac.app`。

## AI 配置说明

在 App 的「设置」标签页中，两个精简选项覆盖所有主流服务：

| 选项 | 说明 |
|---|---|
| **Anthropic Claude** | 原生 Messages API（`https://api.anthropic.com/v1/messages`），`x-api-key` + `anthropic-version: 2023-06-01`，默认 `claude-3-5-haiku-latest`，在 console.anthropic.com 申请 key。 |
| **OpenAI 兼容（自定义）** | 任意兼容 Chat Completions 的服务：OpenAI、DeepSeek、通义千问、智谱 GLM、Kimi、硅基流动、Groq、本地 Ollama，或 Gemini 兼容代理。填入地址、模型与密钥即可。 |

项目中**不内置任何 API Key 或个人端点**，需要由你在设置面板自行填写。设置保存到 `UserDefaults`，下次 AI 请求即生效；所有非 AI 功能完全离线可用。

## 词库 / 配图 / 音频扩展

- `Sources/CantoneseCore/Resources/words.json`：400 词条（`id / word / jyutping / meaning / example / category`）。
- `Sources/CantoneseCore/Resources/scenarios.json`：6 个场景（`id / title / imageName / lines`）。
- `Sources/CantoneseCore/Resources/Images/`：场景图按 `imageName` 命名（如 `cafe.jpg`），词卡图按词 `id` 命名（如 `w134.jpg` 对应「水」）。详见 [配图生成指南](docs/IMAGE_GENERATION_GUIDE.md) 与 [完整词表](docs/WORDLIST.md)。
- `Sources/CantoneseCore/Resources/Audio/`：按词/句 `id` 命名的神经音频 MP3，可用 `python3 scripts/generate_audio.py` 重新生成（需 `pip install edge-tts`）。

## 项目结构

```
Sources/
  JyutpingEngine/    # 粤拼 Trie 引擎（技术内核，独立单测）
  CantoneseCore/     # Content / Speech / Persistence / AITutor / Localization
  CantoneseMac/      # SwiftUI 可执行 App（7 标签页）
Tests/               # Swift Testing 单元测试
Assets/              # AppIcon.png + 生成的 AppIcon.icns
docs/                # 指南、词表、README 图片
scripts/             # package-app.sh、generate_audio.py、make_icon.swift
```

## 许可

MIT，详见 [LICENSE](LICENSE)。所有插画、对话与粤拼映射均为原创，不含 GPL / CC-BY-SA 受限数据。
