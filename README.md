# CantoneseMac · 粤语学习 Mac App

一个可离线使用的 macOS 粤语学习应用：通过**词汇闯关**打基础，借助**影视/生活场景对话**学地道表达，并由**本机免费 DeepSeek AI 伴学**随时答疑。核心功能完全离线可用，AI 不可用时自动优雅降级，不影响词卡、测验、发音、场景与统计。

最低系统要求：macOS 14+。使用 Swift 6.3 / SwiftUI / SwiftData / AVFoundation 构建，无第三方依赖。

## 功能一览

- **词汇闯关**：四选一测验，三态掌握度（认识 / 模糊 / 不认识），进度用 SwiftData 持久化。
- **场景对话**：茶餐厅、搭地铁等自包含对话，逐句显示汉字、粤拼与发音按钮。
- **AI 伴学**：讲解、聊天、出题三种模式，支持系统提示词约束「粤语 + 粤拼 + 简短」。
- **自然发音**：使用内置的**微软神经粤语语音**（预先生成的 MP3，音质远好于系统声音，离线可用），发音固定使用此神经语音。音频覆盖全部 400 词与 42 条场景对话，用 `scripts/generate_audio.py` 生成（基于免费的 edge-tts，无需 key）。
- **统计**：掌握度分布与复习次数一目了然。

## 技术亮点

- **自研粤拼引擎**（`JyutpingEngine`）：基于 Trie 的最长匹配标注，支持**词级读音覆盖单字默认读音**（如「行」hang4 / hong4 等多音字场景），独立单元测试覆盖。
- **本机免费 AI 伴学**（`CantoneseCore/AITutor`）：OpenAI 兼容协议接入本机 DeepSeek 代理，默认零成本；端点不可达 / key 失效 / 返回格式异常时返回友好错误而非崩溃。
- **SwiftUI + SwiftData**：声明式 5 标签页界面与本地进度持久化，纯 SwiftPM 组织，不手写 `.xcodeproj`。
- **系统粤语 TTS**（AVFoundation）：固定 `zh-HK` 语音，喂入汉字原文，避免把粤拼罗马字读成乱码。
- **资源随包、内容可扩展**：词库与场景以 JSON 内置，经 `Bundle.module` 读取；损坏或缺失时降级为空集合，App 不崩。

## 运行方式

### 1. 直接运行（SwiftPM）

```bash
cd ~/Projects/CantoneseMac
swift run
```

### 2. 构建并打包成 `.app`

```bash
swift build -c release
./scripts/package-app.sh
# 生成 ./CantoneseMac.app，可直接双击运行，也可传入输出目录：
# ./scripts/package-app.sh /path/to/output
```

打包脚本会执行 release 构建，组装最小 `.app` 结构（`Contents/MacOS`、`Info.plist`），并把 SwiftPM 生成的资源包一并拷入，确保词库/场景随 App 移动后仍可用。

### 3. 用 Xcode 打开

```bash
open Package.swift
```

在 Xcode 中选择 `CantoneseMac` scheme 运行即可。

### 4. 运行测试

```bash
swift test
```

## 给别人用（分发 / 新用户上手）

本项目是纯 SwiftPM 工程，不含第三方依赖。别人拿到后：

1. **源码运行**：`git clone` 本仓库 → `swift run`（或 `open Package.swift` 用 Xcode 运行），要求 macOS 14+。
2. **拿 `.app` 双击**：用 `./scripts/package-app.sh` 生成的 `.app` 当前是 **x86_64** 架构；Intel Mac 可直接运行，Apple Silicon 需安装 Rosetta 2。未签名的 `.app` 首次打开可能被 Gatekeeper 拦截，用右键 →「打开」，或终端执行 `xattr -cr <路径>/CantoneseMac.app` 后打开。
3. **AI 伴学需自行配置**：核心功能（词卡、测验、发音、场景、统计）完全离线可用，无需任何配置。只有 AI 伴学需要有效端点；新用户在「设置」面板选服务商、填自己的 key 即可。

## AI 配置说明

设置面板提供 3 个精简选项，覆盖主流服务：

- **本机代理**：`http://LOCAL_PROXY_URL/v1` + `LOCAL_PROXY_MODEL`，使用本机 OpenCode 演示 key，零成本开箱即用。
- **Anthropic Claude**：原生 **Messages API**（`https://api.anthropic.com/v1/messages`，`x-api-key` + `anthropic-version`），默认 `claude-3-5-haiku-latest`，在 console.anthropic.com 申请 key。
- **OpenAI 兼容（自定义）**：填入任意兼容 Chat Completions 的服务地址、模型与密钥即可，例如 OpenAI、DeepSeek、通义千问、智谱 GLM、Kimi、硅基流动、Groq、本地 Ollama，以及 Gemini 的兼容代理。

设置保存到 `UserDefaults`，AI 伴学下次请求即生效；连接失败时会显示友好提示，不影响其他功能。

默认配置为**本机演示用**：

- `baseURL` = `http://LOCAL_PROXY_URL/v1`（本机 OpenCode 代理端点）
- `model` = `LOCAL_PROXY_MODEL`
- `apiKey` = 内置演示 key（仅用于本机代理，不是真实第三方密钥）

> 这是**开发者本机的演示配置**。公开分发或他人使用时，请务必在 App 的「设置」面板中替换 `baseURL` / `apiKey` / `model` 三项为你自己的配置，避免硬编码的演示 key 被误认为真实密钥。设置会保存到 `UserDefaults`，AI 伴学下次请求即生效；其余功能不依赖 AI。

代码默认值定义在 `Sources/CantoneseCore/AITutor/AIConfig.swift`，设置面板在 `Sources/CantoneseMac/Views/SettingsView.swift`（提供「恢复默认设置」）。

## 词库 / 场景扩展

内容以 JSON 形式内置，修改后重新构建即可生效：

- `Sources/CantoneseCore/Resources/words.json`：词条数组，字段为 `id / word / jyutping / meaning / example / category`。
- `Sources/CantoneseCore/Resources/scenarios.json`：场景数组，字段为 `id / title / imageName / lines`，其中 `lines` 每项为 `id / speaker / text / jyutping`。

`imageName` 对应 `Sources/CantoneseCore/Resources/Images/` 下的本地图片；若图片不存在，场景页会自动使用 SF Symbol 占位图，不会崩溃，因此图片是可选的。

**图片命名约定**（把图片放进 `Sources/CantoneseCore/Resources/Images/` 即自动生效）：
- 场景配图：用 `scenarios.json` 里的 `imageName` 值命名，如 `cafe.png`、`metro.png`、`tickets.png`、`directions.png`、`shop.png`、`cinema.png`。
- 词卡配图：用词条 `id` 命名，如 `w001.png`、`w002.png`；未放图的词会显示按分类自动生成的 SF Symbol 占位图。
- 支持 png/jpg/jpeg/webp/heic/tiff 格式。图片通过 `Bundle.module` 加载（不是 main bundle），务必使用 `ImageLoader`。

请勿引入有版权争议的图片——建议使用原创或免版权插画。

粤拼映射表位于 `Sources/JyutpingEngine/JyutpingEngine.swift`（及其入口），采用自建映射，仅覆盖首版词库/场景涉及的常用字。扩展新词时如需正确显示粤拼，可相应补充词条映射。

## 项目结构

```
Sources/
  JyutpingEngine/    # 粤拼 Trie 引擎（技术内核，独立单测）
  CantoneseCore/     # Content / Speech / Persistence / AITutor
  CantoneseMac/      # SwiftUI 可执行 App（5 标签页）
Tests/               # Swift Testing 单元测试
scripts/package-app.sh
```

## Roadmap

- 扩充词库至 200–400 词、场景至 4–6 个（首版为 30 词 / 2 场景）。
- 为各场景补充原创免版权配图。

## 许可

本项目采用 **MIT License**，详见 [LICENSE](LICENSE)。不引入 GPL / CC-BY-SA 等受限数据；粤拼映射为自建。
