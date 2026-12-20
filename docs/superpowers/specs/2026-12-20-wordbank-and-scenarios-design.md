# 词库显示与场景扩充 — 设计文档

日期：2026-12-20

## 意图与 Why

用户看了 App 界面预览后反馈两点：① 缺少词库显示——词卡页一次只显示一张卡，用户无法浏览/检索全部词；② 场景对话太少（仅 2 场景共 10 句）。目标：让用户能浏览检索全部词库，并显著扩充场景对话内容，提升作品的完整度和可演示性。

## 已确认的决定

- 词库显示为**新增第 6 个标签页「词库」**（不是并入词卡/统计页）。
- 场景**既加新场景也加长现有场景**：场景 2→6，总句数 10→40+。
- 分类显示沿用数据里的英文 key（用户未要求中文化；如需中文可后续改）。
- 设计已获用户批准（"可以，直接做"）。

## Goals

1. 新增 `WordBankView`：可搜索、可按分类筛选的词表，每行显示汉字 + 粤拼 + 释义 + 掌握度标记 + 发音按钮，点击展开例句；显示总数与已学数。
2. 扩充 `scenarios.json`：场景 2→6（新增买票/问路/购物/睇戏），每场景 6–8 句，总计 40+ 句，全部自编台词 + 逐句粤拼，零版权风险。
3. 主导航 TabView 增加第 6 个标签「词库」（放在词卡之后）。

## Non-goals

- 不改词卡/测验/AI 伴学/统计的现有逻辑。
- 不改 AI 配置、打包脚本、设置面板。
- 不引入新依赖、不引入有版权素材。
- 不做词表排序（用户未要求）。
- 不中文化分类 key（用户未要求）。

## Constraints

- 复用现有 `ContentLoader.loadWords()`、`SpeechSynthesizer`、SwiftData `@Query WordProgress`。
- 词库数据来源 `Sources/CantoneseCore/Resources/words.json`（30 词，7 分类）。
- 场景数据来源 `Sources/CantoneseCore/Resources/scenarios.json`。
- 最低 macOS 14，Swift 6.3.2，SwiftPM 组织，MIT 许可。
- 全量 `swift test` 必须通过；`.app` 能打包并启动。

## Approaches

- 词库显示三选一：新增标签页 / 并入词卡页 / 并入统计页。选**新增标签页**——独立、可检索、与词卡测验形成"学习→复习→查阅"闭环，用户明确选择。
- 场景扩充三选一：加新场景+加长 / 只加长 / 只新增。选**加新场景+加长**——体量提升最明显，用户明确选择。

## 已定的 How

- `WordBankView.swift`：
  - `@State searchText`、`@State selectedCategory`（"全部"或某分类 key）、`@State expandedWordID`。
  - `ContentLoader.loadWords()` 加载全部词；`@Query private var progress: [WordProgress]` 读掌握度，按 wordID 建索引。
  - 分类选项从词库 `category` 去重生成，含"全部"。
  - 过滤：按搜索文本匹配 word/jyutping/meaning（大小写不敏感），再按分类筛选。
  - 每行：`Text(word)` + `Text(jyutping)` + `Text(meaning)` + 掌握度圆点（按 mastery 0/1/2 → 红/橙/绿，无记录→灰）+ 发音按钮（`speech.speak(word)` 喂汉字）。点击行切换展开显示 example。
  - 顶部统计："共 N 词 · 已学 M 词"。
- `scenarios.json`：6 个场景（茶餐厅、搭地铁、买票、问路、购物、睇戏），每个 6–8 句，id 形如 `s001-l1`；保留现有字段结构（id/title/imageName/lines，line 含 id/speaker/text/jyutping）。imageName 随意（无图时 SF Symbol 占位）。
- `CantoneseMacApp.swift`：TabView 在词卡后插入 WordBankView 标签，图标 `book.fill`，文案"词库"。

## 留给 Builder 的决策

- 场景具体台词内容（自编，符合生活场景即可，粤拼需准确）。
- 掌握度圆点颜色/尺寸等视觉细节。
- 是否需要 WordBankView 的单元测试（纯 UI + 数据过滤，可加一个过滤逻辑测试，但不强制）。

## 验证方式

- `swift test` 全绿（现有 36 测试不回归）。
- `swift build` 成功；`./scripts/package-app.sh` 产出 .app 并可启动。
- 场景 JSON 解析出的场景数=6、总句数≥40、每句有 jyutping（可加一个测试断言）。
