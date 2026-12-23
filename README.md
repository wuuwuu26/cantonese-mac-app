<p align="center">
  <img src="docs/images/app-icon.png" alt="粤学粤爱 App Icon" width="140" />
</p>

<h1 align="center">YueXue YueAi · 粤学粤爱</h1>

<p align="center">
  <strong>An offline-first Cantonese learning Mac app — learn Cantonese in your own language.</strong>
</p>

<p align="center">
  <a href="README.zh-CN.md">简体中文</a> · macOS 14+ · Swift 6.3 · MIT License
</p>

---

## About

**YueXue YueAi (粤学粤爱)** is a native macOS app for learning Cantonese. It combines a 400-word vocabulary bank, 6 illustrated life-scenario dialogues, pre-generated neural Cantonese pronunciation, and an optional AI study companion — all working offline by default.

What makes it different: the **interface and AI explanations follow *your* language** (Simplified Chinese, Traditional Chinese, or English), while the learning material stays in authentic Cantonese with Jyutping. You can read explanations in English, translate the UI to 繁體中文, or switch to 简体中文 at any time — without ever losing the Cantonese source text.

The core study loop is deliberately lightweight and completely offline: flashcards, a four-choice quiz, a searchable word bank, scenario dialogues with audio, and local progress tracking. AI chat, explanations and dynamic questions are optional enhancements that degrade gracefully when unavailable.

---

## Screenshots

<p align="center">
  <img src="docs/images/screenshot-word-card.jpg" alt="Word card with illustration, Jyutping and audio" width="100%" />
</p>
<p align="center"><em>Word card — illustration, Jyutping toggle, neural pronunciation, AI explain, mastery buttons.</em></p>

<p align="center">
  <img src="docs/images/screenshot-scenarios.jpg" alt="Scenario dialogue view with Cha Chaan Teng illustration" width="100%" />
</p>
<p align="center"><em>Scenario dialogue — illustrated Cha Chaan Teng scene with per-line Jyutping and audio.</em></p>

<p align="center">
  <img src="docs/images/screenshot-ai-tutor.jpg" alt="AI study companion chat" width="100%" />
</p>
<p align="center"><em>AI study companion — explanations, chat and dynamic questions in your chosen language.</em></p>

---

## Features

- **Vocabulary flashcards & quiz** — 400 curated words across 12 categories, each with Jyutping, an English gloss, an example sentence, and its own illustration. Three-state mastery (`Not sure` / `Fuzzy` / `Known`) is persisted with SwiftData.
- **Searchable word bank** — Filter by category, search by Hanzi / Jyutping / meaning, see mastery at a glance, and tap to hear pronunciation.
- **Life-scenario dialogues** — 6 original everyday Cantonese scenes (Cha Chaan Teng, MTR, buying tickets, asking directions, shopping, going to the movies), 42 lines total, with per-line Jyutping and audio.
- **Natural neural pronunciation** — 442 pre-generated MP3 clips using Microsoft's free neural Cantonese voice (`zh-HK-HiuGaaiNeural`), bundled in the app. No system TTS, no network, no API key required for audio.
- **Three-language interface** — Simplified Chinese, Traditional Chinese, and English. Switching language refreshes the entire main window immediately.
- **AI study companion (optional)** — Word explanations, free-form chat, and dynamic quiz questions. Answers in your chosen language while always annotating Jyutping. Supports three backends: local proxy, Anthropic's native Messages API, and any OpenAI Chat Completions-compatible service.

---

## Technical Highlights

- **Custom Jyutping engine (`JyutpingEngine`)** — a Trie-based longest-match annotator with word-level reading precedence over single-character defaults, covered by dedicated unit tests.
- **Unified AI client (`CantoneseCore/AITutor`)** — one interface over two protocols: OpenAI-compatible Chat Completions and Anthropic's native Messages API (`x-api-key` + `anthropic-version`). Every failure maps to a non-throwing `Result`, so an unreachable endpoint never crashes the app.
- **Centralized localization (`L10n`)** — a typed, testable three-language copy table consumed at render time, with `AppLanguage` persisted in `UserDefaults`.
- **Bundled media via `Bundle.module`** — JSON content, 442 audio clips, and 406 illustrations are processed as SwiftPM resources and loaded through `ImageLoader` / `OnlineAudioPlayer`.
- **Pure SwiftPM** — no third-party dependencies, no hand-written `.xcodeproj`; 84 unit tests across 18 suites.

---

## Getting Started

### Run from source

```bash
git clone https://github.com/wuuwuu26/cantonese-mac-app.git
cd cantonese-mac-app
swift run
```

### Build a double-clickable `.app`

```bash
./scripts/package-app.sh
# Produces ./CantoneseMac.app (display name: 粤学粤爱)
# Optional output directory: ./scripts/package-app.sh /path/to/output
```

The script builds in release mode, generates `AppIcon.icns` from `Assets/AppIcon.png` when needed, and copies the SwiftPM resource bundle so content works after moving the `.app`.

### Open in Xcode

```bash
open Package.swift
```

Select the `CantoneseMac` scheme.

### Run tests

```bash
swift test
```

> **Distribution note:** the built binary is x86_64, so Apple Silicon Macs need Rosetta 2. The app is unsigned; on first launch use right-click → **Open**, or `xattr -cr /path/to/CantoneseMac.app`.

---

## AI Configuration

Open the **Settings** tab in the app. Three concise options cover all backends:

| Option | Details |
|---|---|
| **Anthropic Claude** | Native Messages API (`https://api.anthropic.com/v1/messages`), `x-api-key` + `anthropic-version: 2023-06-01`, default `claude-3-5-haiku-latest`. Get a key at console.anthropic.com. |
| **OpenAI-Compatible (Custom)** | Any Chat Completions-compatible endpoint: OpenAI, DeepSeek, Qwen, GLM, Kimi, SiliconFlow, Groq, local Ollama, or a Gemini compatibility proxy. Fill in URL, model and key. |

No API keys or personal endpoints are bundled — you provide your own in Settings. Settings are saved in `UserDefaults` and take effect on the next AI request. All non-AI features work fully offline.

---

## Content & Assets

- `Sources/CantoneseCore/Resources/words.json` — 400 word entries (`id / word / jyutping / meaning / example / category`).
- `Sources/CantoneseCore/Resources/scenarios.json` — 6 scenes (`id / title / imageName / lines`).
- `Sources/CantoneseCore/Resources/Images/` — scene art named by `imageName` (e.g. `cafe.jpg`) and word-card art named by word `id` (e.g. `w134.jpg` for 水). See [IMAGE_GENERATION_GUIDE.md](docs/IMAGE_GENERATION_GUIDE.md) and [WORDLIST.md](docs/WORDLIST.md).
- `Sources/CantoneseCore/Resources/Audio/` — neural MP3s named by word/line `id`. Regenerate with `python3 scripts/generate_audio.py` (requires `pip install edge-tts`).

---

## Project Structure

```
Sources/
  JyutpingEngine/    # Trie-based Jyutping engine (testable core)
  CantoneseCore/     # Content / Speech / Persistence / AITutor / Localization
  CantoneseMac/      # SwiftUI app (7 tabs)
Tests/               # Swift Testing suites
Assets/              # AppIcon.png + generated AppIcon.icns
docs/                # Guides, wordlist, README images
scripts/             # package-app.sh, generate_audio.py, make_icon.swift
```

## License

MIT — see [LICENSE](LICENSE). All illustrations, dialogues, and Jyutping mappings are original; no GPL/CC-BY-SA data.
