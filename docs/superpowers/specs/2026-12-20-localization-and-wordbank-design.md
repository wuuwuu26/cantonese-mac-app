# 多语言界面 + AI + 词库显示 + 场景扩充 — 设计文档

日期：2026-12-20

## 意图与 Why

用户反馈三类需求：
1. **缺少词库显示**：词卡页一次只显示一张卡，无法浏览/检索全部词。
2. **对话太少**：仅 2 场景共 10 句。
3. **语言本地化（新，核心）**：要能在 app 内配置 API Key（已有，需强化），并选择"我的语言"（简体中文/繁体中文/English），**全部 UI 文案都跟随该语言显示**；AI 伴学和 app 内引导文字**不要用粤语**，要用"我的语言"。

第三点把产品从"粤语界面教粤语"重新定位为"用我的语言教粤语"——学习对象（词条/对话/粤拼）仍是粤语，但界面与讲解语言由用户选择。

## 已确认的决定（用户明确选择）

- 我的语言支持 **简体中文 / 繁体中文 / English** 三种。
- **全部 UI 文案**都跟随语言（选英文时整个界面是英文）。
- 词库显示为**新增第 6 个标签页**。
- 场景**加新场景 + 加长现有**（2→6 场景，10→40+ 句）。
- 学习材料（词条、场景对话、粤拼）保持粤语——这是学习对象，不翻译。

## Goals

1. 建立本地化框架：语言选择（简体/繁体/English）持久化到 `UserDefaults`，全部 UI 文案通过集中式字符串表按语言显示。
2. AI 伴学的系统提示词 + 请求文案按"我的语言"生成，AI 用该语言讲解（保留粤拼标注这一学习目标）。
3. 设置面板：API Key 配置（已有）+ 语言选择，二者都即时生效。
4. 新增「词库」标签页：可搜索、按分类筛选的词表，掌握度标记 + 发音。
5. 场景扩充到 6 个 / 40+ 句。

## Non-goals

- 不翻译学习材料本身（词条、对话原文、粤拼）。
- 不改词卡/测验/AI/统计的核心业务逻辑。
- 不引入新依赖、不引入有版权素材。
- 不中文化分类 key 的数据存储（显示可按语言映射）。

## Constraints

- macOS 14+，Swift 6.3.2，SwiftPM，MIT，无第三方依赖。
- 复用 `ContentLoader`、`SpeechSynthesizer`、`WordProgress`、`AIConfigStore`。
- 全量 `swift test` 不回归；现有测试 36 个 + 新增测试。
- `UserDefaults` keys：AI 用 `ai.baseURL`/`ai.apiKey`/`ai.model`；语言用 `app.language`。

## Approaches

本地化实现方式：
- (A) 集中式 `Strings` 枚举 + 语言枚举，每个 key 提供三语言文案，视图读 `L10n.current.xxx`。**选这个**：纯 Swift、无 `.lproj`/`Localizable.strings` 打包复杂度、易测试、与现有 SwiftPM 结构契合。
- (B) 标准 `.lproj` + `NSLocalizedString`：需建多语言资源目录、处理 Bundle.module 与 SwiftPM 资源，打包脚本要同步；较重。
- (C) 只做 AI 语言、UI 保持中文：不满足"全部 UI 跟随语言"。

AI 语言注入：把"回答语言"作为系统提示词参数（简体→"用简体中文讲解"、繁体→"用繁體中文講解"、English→"explain in English"），始终要求附粤拼 + 简短 + 适合学习者。

## 已定的 How

### 本地化框架（CantoneseCore 新增 `Localization/`）
- `enum AppLanguage: String, CaseIterable, Identifiable { case simplified, traditional, english }`，rawValue 用稳定 key（`zh-Hans`/`zh-Hant`/`en`）；`displayName` 自述名；`static var current` 从 `UserDefaults.string(forKey:"app.language")` 读，默认 `zh-Hans`。
- `struct L10n`：`static var current: Strings { Strings(language: .current) }`；`struct Strings` 用计算属性提供全部文案 key（tab 名、按钮、标题、提示、AI 欢迎语、测验提问、错误提示等三语言版本）。为可测试，`Strings(language:)` 可直接注入语言。
- 覆盖文案清单（三语言）：Tab 标签（词卡/测验/词库/场景/AI 伴学/统计）、词卡页（发音/显示粤拼/隐藏粤拼/AI 讲解/词库为空）、测验页（提问/答对/答错/下一题/词库为空）、词库页（搜索占位/全部/共N词已学M词/无匹配/未学）、场景页（无场景占位）、AI 页（欢迎语/主题/输入占位/发送/动态出题/忙碌/错误提示）、统计页（掌握度分布/认识/模糊/不认识/已学单词/学习天数）、设置页（服务商/服务地址/密钥/模型/AI 伴学设置/恢复默认/各 key 提示/语言选择标题）。

### AI 语言
- `AITutor.systemPrompt(for language: AppLanguage) -> String`：按语言生成"用 X 讲解 + 附粤拼 + 简短 + 适合学习者"的提示词；保留 `systemPrompt` 静态默认（简体）兼容旧调用/测试。
- `explain/chat/makeQuestion` 增加可选 `language:` 参数（默认 `.current`），请求体用 `systemPrompt(for:)`。
- 调用方（WordCardView / AITutorView）传 `AppLanguage.current`。

### 设置面板
- 增加"语言"Picker（AppLanguage.allCases），`@AppStorage("app.language")`；切换即时生效。
- API Key 配置保留现有（服务商预设 + 地址/密钥/模型）。

### 词库标签页
- `WordBankView.swift`（CantoneseMac），复用 `ContentLoader.loadWords()`、`SpeechSynthesizer`、`@Query WordProgress`。
- 搜索 + 分类筛选（"全部"由本地化文案提供）+ 掌握度圆点 + 发音 + 点击展开例句 + 顶部统计。
- 过滤纯函数 `static func filter(_:search:category:)` 供测试。
- 导航插入第 6 标签（词卡之后）。

### 场景扩充
- `scenarios.json`：2→6 场景，10→40+ 句，自编台词 + 逐句粤拼。

## 验证方式

- `swift test` 全绿（现有 36 + 本地化/词库/场景新测试）。
- 本地化测试：`Strings` 三语言关键 key 值正确；`AppLanguage.current` 默认值与持久化。
- 场景测试：6 场景 / ≥40 句 / 每句有 jyutping / line.id 唯一。
- `swift build` + `./scripts/package-app.sh` 产出可启动 .app。
