# Localization + WordBank + Scenarios Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 全 UI 三语言（简体/繁体/English）本地化 + AI 用"我的语言"讲解 + 新增词库标签页 + 场景扩到 6/40+ 句。

**Architecture:** 在 `CantoneseCore` 新增 `Localization/`（AppLanguage + L10n/Strings 集中式文案表），各视图把硬编码文案替换为 `L10n.current.xxx`。AI 提示词按语言生成。CantoneseMac 新增 WordBankView 并接导航。数据层只改 scenarios.json。

**Tech Stack:** Swift 6.3.2 / SwiftUI / SwiftData / Swift Testing，macOS 14+，SwiftPM。

**Spec:** `../specs/2026-12-20-localization-and-wordbank-design.md`

## Global Constraints

- macOS 14+，SwiftPM，MIT，无新依赖，无版权素材。
- 语言 key：`zh-Hans`(简体) / `zh-Hant`(繁体) / `en`(English)，存 `UserDefaults` key `app.language`，默认 `zh-Hans`。
- AI keys：`ai.baseURL`/`ai.apiKey`/`ai.model`（已有）。
- 学习材料（词条/对话/粤拼）保持粤语，不翻译。
- 全量 `swift test` 不回归（现有 36 + 新测试）；`.app` 可打包启动。
- 注意：工作树中已有一个处于 RED 的测试 `Tests/CantoneseMacTests/WordBankFilterTests.swift`，引用尚未创建的 `WordBankView.filter`——Task 3 会实现它使其转 GREEN，期间不要删除该测试。

## Review Focus

- **语言切换即时生效** → 切换后所有 tab 文案跟着变：Task 1 测试 `Strings(language:)` 各语言值；Task 5 各视图均读 `L10n.current`（非缓存）。
- **AI 讲解语言错误** → 选英文时 AI 必须用英文讲解（仍附粤拼）：Task 2 测试 `systemPrompt(for: .english)` 含英文指令、`systemPrompt(for: .simplified)` 含"简体中文"。
- **学习材料被误翻译** → 词条/对话原文必须仍是粤语：Task 4 场景测试断言 text/jyutping 非空且为粤语内容（结构性，不真正翻译）。
- **词库搜索/筛选叠加 + 无结果** → 空结果显示占位、两条件串联：Task 3 已有 WordBankFilterTests 覆盖叠加/分类/搜索。
- **API Key 配置即时生效** → 设置面板改 key 后 AI 下次请求用新值：Task 5 保留 `AIConfigStore.load()` 每次请求读取的模式，不回归。

---

### Task 1: 本地化框架（AppLanguage + L10n/Strings）

**Files:**
- Create: `Sources/CantoneseCore/Localization/AppLanguage.swift`
- Create: `Sources/CantoneseCore/Localization/L10n.swift`
- Test: `Tests/CantoneseCoreTests/LocalizationTests.swift`

**Interfaces:**
- Produces:
  - `public enum AppLanguage: String, CaseIterable, Identifiable { case simplified="zh-Hans", traditional="zh-Hant", english="en" }`，`public var displayName: String`，`public static var current: AppLanguage`（读 UserDefaults `app.language`，默认 simplified），`public static func setCurrent(_:) `（写 UserDefaults）。
  - `public struct Strings` 含全部 UI 文案计算属性（见 design 清单），`public init(language: AppLanguage)`；`public struct L10n { public static var current: Strings }`。

- [ ] **Step 1: 写失败测试**

`LocalizationTests`：`AppLanguage(rawValue:"en") == .english`；默认 current==simplified（注意测试间 UserDefaults 污染，先清理 key）；`Strings(language:.english).tabWordCard == "Word Cards"`（具体 key 名由实现定，但三语言同一 key 值不同）；`Strings(language:.traditional).tabWordCard` 为繁体；`AppLanguage.setCurrent(.english)` 后 current==english。

- [ ] **Step 2: 跑测试确认失败**

Run: `swift test --filter LocalizationTests`
Expected: FAIL（类型未定义）。

- [ ] **Step 3: 实现 AppLanguage + L10n**

`Strings` 覆盖 design 清单全部文案（tab 标签、词卡/测验/词库/场景/AI/统计/设置文案），每 key 三语言 switch。保持属性名语义清晰（如 `tabWordCard`, `quizPrompt`, `aiWelcome`, `settingsTitle` 等）。

- [ ] **Step 4: 跑测试确认通过**

Run: `swift test --filter LocalizationTests`
Expected: PASS。清理 UserDefaults key 避免污染其他测试。

- [ ] **Step 5: 提交**

`git commit -m "feat: add localization framework"`

---

### Task 2: AI 提示词按语言生成

**Files:**
- Modify: `Sources/CantoneseCore/AITutor/AITutor.swift`
- Test: `Tests/CantoneseCoreTests/AITutorLocalizationTests.swift`

**Interfaces:**
- Consumes: `AppLanguage`（Task 1）。
- Produces: `AITutor.systemPrompt(for language: AppLanguage) -> String`；`explain/chat/makeQuestion` 增加可选 `language: AppLanguage = .current` 参数并用对应 systemPrompt；保留旧 `systemPrompt` 静态属性（= 简体）兼容现有测试。

- [ ] **Step 1: 写失败测试**

断言 `systemPrompt(for:.english)` 含英文讲解指令（如 "English"）且含"Jyutping"；`systemPrompt(for:.simplified)` 含"简体中文"；`systemPrompt(for:.traditional)` 含"繁體中文"。三者都含粤拼相关词（学习目标保留）。

- [ ] **Step 2: 跑测试确认失败**

Run: `swift test --filter AITutorLocalizationTests`
Expected: FAIL（方法未定义）。

- [ ] **Step 3: 实现**

在 AITutor.swift 加 `systemPrompt(for:)`；三个方法签名加 `language:` 参数（默认 `.current`），`complete` 接收 language 并用 `systemPrompt(for:)` 组装 system message。保留 `public static let systemPrompt`（简体）供旧测试。

- [ ] **Step 4: 跑测试确认通过**

Run: `swift test --filter AITutorLocalizationTests`
Expected: PASS；旧 AITutorTests 不回归。

- [ ] **Step 5: 提交**

`git commit -m "feat: localize AI tutor prompts"`

---

### Task 3: 词库标签页 WordBankView + 导航 + 接文案

**Files:**
- Create: `Sources/CantoneseMac/Views/WordBankView.swift`
- Modify: `Sources/CantoneseMac/CantoneseMacApp.swift`
- Test: `Tests/CantoneseMacTests/WordBankFilterTests.swift`（已存在，处于 RED）

**Interfaces:**
- Consumes: `ContentLoader.loadWords()`, `WordEntry`, `SpeechSynthesizer`, `@Query WordProgress`, `L10n` / `Strings`（Task 1）。
- Produces: `WordBankView` + `static func filter(_ words:[WordEntry], search:String, category:String) -> [WordEntry]`（internal，供已有测试）；TabView 第 6 标签。

- [ ] **Step 1: 实现 `filter` 使已有 RED 测试转绿**

实现 `WordBankView.filter`：先按 category（"全部"不过滤），再按 search 匹配 word/jyutping/meaning（lowercased contains），串联。
Run: `swift test --filter WordBankFilterTests` → Expected: PASS（5 测试）。

- [ ] **Step 2: 实现 WordBankView 视图**

按 design：搜索（`.searchable` 或 TextField）、分类 Picker（"全部" + 去重分类）、词表行（汉字/粤拼/释义/掌握度圆点/发音按钮 `speech.speak(word.word)` 喂汉字）、点击展开 example、顶部"共N词·已学M词"、空结果显示占位。所有文案用 `L10n.current`。

- [ ] **Step 3: 接导航**

`CantoneseMacApp.swift` TabView 在词卡后插入 `WordBankView().tabItem { Label(L10n.current.tabWordBank, systemImage: "book.fill") }`（tabItem Label 用字符串）。注意 `@Query` 需在 `.modelContext` 环境下——WordBankView 放同一 TabView 内即可继承。

- [ ] **Step 4: 全量测试 + 构建**

Run: `swift test` 然后 `swift build`
Expected: 全绿（≥41 测试），构建成功。

- [ ] **Step 5: 提交**

`git commit -m "feat: add localized word bank tab"`

---

### Task 4: 场景扩充（2→6 场景，10→40+ 句）

**Files:**
- Modify: `Sources/CantoneseCore/Resources/scenarios.json`
- Test: `Tests/CantoneseCoreTests/ScenarioDataTests.swift`

**Interfaces:**
- Consumes: `ContentLoader.loadScenarios()`。
- Produces: 6 场景，每 6–8 句，≥40 句，每句 jyutping/text 非空，line.id 唯一。

- [ ] **Step 1: 写失败测试**

`ScenarioDataTests`：场景数==6；总句数>=40；每场景 lines 6...8；每句 `!text.isEmpty && !jyutping.isEmpty`；所有 line.id 唯一。

- [ ] **Step 2: 跑测试确认失败**

Run: `swift test --filter ScenarioDataTests`
Expected: FAIL（2 场景 10 句）。

- [ ] **Step 3: 编辑 scenarios.json**

现有 2 场景各加长到 7 句；新增买票/问路/购物/睇戏 4 场景各 6–8 句。自编台词 + 准确粤拼，字段结构不变。

- [ ] **Step 4: 跑测试确认通过**

Run: `swift test --filter ScenarioDataTests`
Expected: PASS。

- [ ] **Step 5: 提交**

`git commit -m "feat: expand scenarios to 6 scenes"`

---

### Task 5: 全部视图文案接本地化 + 设置面板语言选择 + AI 调用传语言

**Files:**
- Modify: `Sources/CantoneseMac/Views/WordCardView.swift`
- Modify: `Sources/CantoneseMac/Views/QuizView.swift`
- Modify: `Sources/CantoneseMac/Views/ScenariosView.swift`
- Modify: `Sources/CantoneseMac/Views/AITutorView.swift`
- Modify: `Sources/CantoneseMac/Views/StatsView.swift`
- Modify: `Sources/CantoneseMac/Views/SettingsView.swift`
- Modify: `Sources/CantoneseMac/CantoneseMacApp.swift`（tab labels 接 L10n）

**Interfaces:**
- Consumes: `L10n` / `Strings`（Task 1）、`AITutor.systemPrompt(for:)` + 语言参数（Task 2）、`AIConfigStore`（已有）。
- Produces: 全部 UI 文案跟随 `AppLanguage.current`；AI 用当前语言讲解；设置面板语言选择即时生效。

- [ ] **Step 1: 替换所有硬编码 UI 文案为 `L10n.current.xxx`**

逐视图处理：WordCard（发音/显示粤拼/隐藏粤拼/AI讲解/空）、Quiz（提问/答对/答错/下一题/空）、Scenarios（空占位）、AI（欢迎语/主题/输入占位/发送/动态出题/忙碌/错误）、Stats（标题/分布/三态/已学/天数）、Settings（新增语言 Picker `@AppStorage("app.language")`，其余文案本地化）、App（tab labels）。

- [ ] **Step 2: AI 调用传当前语言**

WordCardView.requestExplanation 与 AITutorView 的 chat/makeQuestion 调用传 `language: AppLanguage.current`；欢迎语也按语言（可启动时用 `Strings(language:.current).aiWelcome` 初始化，或 `.onChange` 更新）。

- [ ] **Step 3: 全量验证**

Run: `swift test` 然后 `swift build` 然后 `./scripts/package-app.sh`
Expected: 全绿；.app 产出并可启动。

- [ ] **Step 4: 提交**

`git commit -m "feat: localize all UI text and AI language"`

---

## Execution Note

本计划任务间接口依赖强（Localization 框架被后续所有视图消费），推荐 **Subagent-driven** 逐任务实现+审查；但因用户此前已说"直接做"且期望快速看到结果，也可 **Native** 顺序执行并在结束后做一次全分支审查。默认按 Subagent-driven 以保证质量。
