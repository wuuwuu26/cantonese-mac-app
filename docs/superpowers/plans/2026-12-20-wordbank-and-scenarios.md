# WordBank & Scenarios Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 新增「词库」标签页让用户浏览/检索全部词，并把场景对话从 2 个扩到 6 个、总句数 10→40+。

**Architecture:** 在 `CantoneseMac` 可执行 target 新增 `WordBankView`（SwiftUI + SwiftData），复用 `CantoneseCore` 的 `ContentLoader` / `SpeechSynthesizer` / `WordProgress`。数据扩充只改 `scenarios.json`（纯数据，无代码接口变化）。主导航 TabView 插入第 6 个标签。

**Tech Stack:** Swift 6.3.2 / SwiftUI / SwiftData / Swift Testing，macOS 14+，SwiftPM。

**Spec:** `../specs/2026-12-20-wordbank-and-scenarios-design.md`

## Global Constraints

- 最低部署目标 macOS 14；SwiftPM 组织；MIT 许可。
- 复用 `ContentLoader.loadWords() -> [WordEntry]`、`ContentLoader.loadScenarios() -> [Scenario]`、`SpeechSynthesizer.speak(汉字)`、`@Query WordProgress`。
- 不引入新依赖、不引入有版权素材：场景台词全部自编，逐句附粤拼。
- 保持现有 36 测试不回归；`swift test` 全绿；`./scripts/package-app.sh` 产出可启动 `.app`。
- 分类用数据里的英文 key（Greetings/Basics/Pronouns/Verbs/Nouns/Time/People），不中文化。

## Review Focus

- **搜索/筛选无结果** → 词表显示空状态而非崩溃或空白：Task 1 过滤逻辑返回空数组时视图显示"无匹配结果"。
- **某词无发音/无粤拼** → 仍显示汉字与释义，发音按钮喂汉字不崩：Task 1 沿用 `speak(word.word)`。
- **掌握度记录缺失** → 圆点显示灰色（未学），不因找不到 WordProgress 崩溃：Task 1 用字典索引 + 默认灰色。
- **场景 JSON 结构错误/缺句** → `ContentLoader` 已有降级（坏数据→[]），新增场景必须每句有 jyutping：Task 2 加测试断言场景数=6、总句≥40、每句 jyutping 非空。
- **分类筛选与搜索叠加** → 两个条件同时生效（先搜索后分类），不是互斥：Task 1 过滤逻辑串联两个条件。

---

### Task 1: 新增「词库」标签页 WordBankView + 导航接线

**Files:**
- Create: `Sources/CantoneseMac/Views/WordBankView.swift`
- Modify: `Sources/CantoneseMac/CantoneseMacApp.swift`
- Test: `Tests/CantoneseMacTests/WordBankFilterTests.swift`（可选纯逻辑测试）

**Interfaces:**
- Consumes: `ContentLoader.loadWords() -> [WordEntry]`（public）、`WordEntry`（id/word/jyutping/meaning/example/category，public）、`SpeechSynthesizer.speak(_ hanzi:)`（public）、`@Query private var progress: [WordProgress]`（public）。
- Produces: `WordBankView: View`；根 TabView 第 6 个标签。

**Implementation decisions (pinned):**
- `@State private var searchText = ""`、`@State private var selectedCategory = "全部"`、`@State private var expandedWordID: String?`。
- 分类选项：`["全部"] + Set(words.map(\.category)).sorted()`。
- 过滤函数（纯静态，便于测试）：`static func filter(_ words: [WordEntry], search: String, category: String) -> [WordEntry]` — 先按 category（"全部"不过滤），再按 search 匹配 word/jyutping/meaning（lowercased contains），两条件串联。
- 掌握度颜色：按 wordID 索引 progress；mastery 2→绿、1→橙、0→红、无记录→灰。
- 每行：`HStack` 汉字 + 粤拼 + 释义 + 掌握度圆点 + 发音按钮（`speech.speak(word.word)`，喂汉字）；`tap` 切换 `expandedWordID` 显示 example。
- 顶部：`Text("共 \(allWords.count) 词 · 已学 \(learnedCount) 词")`，learnedCount = progress 中 mastery>0 的数量。
- `.searchable(text: $searchText)` 或自定义 TextField（用户能搜索即可）。
- 导航：在词卡 Tab 之后插入 `WordBankView().tabItem { Label("词库", systemImage: "book.fill") }`。

- [ ] **Step 1: （可选）写过滤逻辑失败测试**

`WordBankFilterTests`：给定样例 words，断言 `filter(words, search:"", category:"全部").count == words.count`；`filter(words, search:"nei5", category:"全部")` 只返回粤拼含 nei5 的词；`filter(words, search:"", category:"Greetings")` 只返回 Greetings 分类；search+category 叠加时两条件都生效。

- [ ] **Step 2: 跑测试确认失败（如写了测试）**

Run: `swift test --filter WordBankFilterTests`
Expected: FAIL（类型/函数未定义）。

- [ ] **Step 3: 实现 WordBankView 与过滤函数**

按 Implementation decisions 实现；`filter` 标为 `static` 且 internal（测试用 `@testable import CantoneseMac`）。空结果时显示 `ContentUnavailableView` 或 Text("无匹配结果")。

- [ ] **Step 4: 接导航**

修改 `CantoneseMacApp.swift` 的 TabView，插入第 6 个标签。

- [ ] **Step 5: 跑测试与构建**

Run: `swift test` 然后 `swift build`
Expected: 全绿（≥36 测试），构建成功。

- [ ] **Step 6: 提交**

`git commit -m "feat: add searchable word bank tab"`

---

### Task 2: 扩充场景 JSON（2→6 场景，10→40+ 句）

**Files:**
- Modify: `Sources/CantoneseCore/Resources/scenarios.json`
- Test: `Tests/CantoneseCoreTests/ScenarioDataTests.swift`

**Interfaces:**
- Consumes: `ContentLoader.loadScenarios() -> [Scenario]`（public）、`Scenario`（title/imageName/lines）、`DialogueLine`（id/speaker/text/jyutping）。
- Produces: 6 个场景，每场景 6–8 句，总计 ≥40 句，每句 jyutping 非空。

**Content decisions (pinned):**
- 场景 1 茶餐厅、场景 2 搭地铁：各从 5 句加长到 7 句（新增 2 句）。
- 新增场景 3 买票、4 问路、5 购物、6 睇戏（看电影），每个 6–8 句。
- 台词全部自编、生活化、粤语口语，逐句附准确粤拼。
- id 连续：`s001-l1`…`s006-lN`；imageName 用简单英文标识（如 cinema/tickets/shop），无图时 SF Symbol 占位。
- 字段结构不变，不引入版权素材。

- [ ] **Step 1: 写失败测试**

`ScenarioDataTests`：断言 `ContentLoader.loadScenarios().count == 6`；`let total = scenarios.flatMap(\.lines).count; #expect(total >= 40)`；每场景 lines 数在 6...8；每句 `!line.jyutping.isEmpty` 且 `!line.text.isEmpty`；所有 line.id 唯一。

- [ ] **Step 2: 跑测试确认失败**

Run: `swift test --filter ScenarioDataTests`
Expected: FAIL（当前 2 场景 10 句）。

- [ ] **Step 3: 编辑 scenarios.json**

按 Content decisions 扩充到 6 场景 / 40+ 句。

- [ ] **Step 4: 跑测试确认通过**

Run: `swift test --filter ScenarioDataTests`
Expected: PASS。

- [ ] **Step 5: 全量验证**

Run: `swift test` 然后 `./scripts/package-app.sh`
Expected: 全绿；.app 产出并可启动。

- [ ] **Step 6: 提交**

`git commit -m "feat: expand scenarios to 6 dialogue scenes"`
