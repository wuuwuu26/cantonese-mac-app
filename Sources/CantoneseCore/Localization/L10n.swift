import Foundation

/// Entry point for localized UI copy.
///
/// Views read `L10n.current.<key>` at render time so a language change takes
/// effect immediately without caching.
public struct L10n {
    public static var current: Strings {
        Strings(language: AppLanguage.current)
    }
}

/// All user-facing UI copy in three languages.
///
/// Only interface text lives here: learning material (Cantonese words,
/// dialogues and Jyutping) is intentionally not translated.
public struct Strings {
    public let language: AppLanguage

    public init(language: AppLanguage) {
        self.language = language
    }

    /// Picks a value for the active language. Keeps every key a single,
    /// readable three-way switch instead of storing a giant dictionary.
    private func pick<T>(_ simplified: T, _ traditional: T, _ english: T) -> T {
        switch language {
        case .simplified: return simplified
        case .traditional: return traditional
        case .english: return english
        }
    }

    // MARK: - Tab labels

    public var tabWordCard: String {
        pick("词卡", "詞卡", "Word Cards")
    }

    public var tabQuiz: String {
        pick("测验", "測驗", "Quiz")
    }

    public var tabWordBank: String {
        pick("词库", "詞庫", "Word Bank")
    }

    public var tabScenarios: String {
        pick("场景", "場景", "Scenarios")
    }

    public var tabAITutor: String {
        pick("AI 伴学", "AI 伴學", "AI Tutor")
    }

    public var tabStats: String {
        pick("统计", "統計", "Stats")
    }

    // MARK: - Word card

    public var cardSpeak: String {
        pick("发音", "發音", "Speak")
    }

    public var cardShowJyutping: String {
        pick("显示粤拼", "顯示粵拼", "Show Jyutping")
    }

    public var cardHideJyutping: String {
        pick("隐藏粤拼", "隱藏粵拼", "Hide Jyutping")
    }

    public var cardAIExplain: String {
        pick("AI 讲解", "AI 講解", "AI Explain")
    }

    public var cardEmpty: String {
        pick("词库为空", "詞庫為空", "Word bank is empty")
    }

    public var cardAIExplaining: String {
        pick("AI 讲解生成中…", "AI 講解生成中…", "Generating AI explanation…")
    }

    public var cardAIError: String {
        pick(
            "AI 暂时不可用，请稍后再试。核心学习功能仍可正常使用。",
            "AI 暫時不可用，請稍後再試。核心學習功能仍可正常使用。",
            "AI is temporarily unavailable. Please try again later. Core learning features still work."
        )
    }

    public var cardUnknown: String {
        pick("不认识", "不認識", "Don't know")
    }

    public var cardFuzzy: String {
        pick("模糊", "模糊", "Fuzzy")
    }

    public var cardKnown: String {
        pick("认识", "認識", "Know")
    }

    // MARK: - Quiz

    public var quizPrompt: String {
        pick("这个词是什么意思？", "這個詞是什麼意思？", "What does this word mean?")
    }

    public var quizCorrect: String {
        pick("答对了！", "答對了！", "Correct!")
    }

    /// Short form without the correct answer, e.g. for a badge.
    public var quizIncorrect: String {
        pick("答错了", "答錯了", "Incorrect!")
    }

    /// Full feedback including the correct answer.
    public func quizIncorrect(correctAnswer: String) -> String {
        pick(
            "答错了，正确答案：\(correctAnswer)",
            "答錯了，正確答案：\(correctAnswer)",
            "Incorrect! Correct answer: \(correctAnswer)"
        )
    }

    public var quizNext: String {
        pick("下一题", "下一題", "Next Question")
    }

    public var quizEmpty: String {
        pick("词库为空", "詞庫為空", "Word bank is empty")
    }

    // MARK: - Word bank

    public var bankSearchPlaceholder: String {
        pick("搜索单词、粤拼或释义…", "搜尋單詞、粵拼或釋義…", "Search words, Jyutping or meanings…")
    }

    public var bankAll: String {
        pick("全部", "全部", "All")
    }

    public var bankNoMatch: String {
        pick("没有找到匹配的单词", "沒有找到匹配的單詞", "No matching words found")
    }

    public var bankUnlearned: String {
        pick("未学", "未學", "Unlearned")
    }

    /// Localized display label for a word-bank category key from words.json.
    /// The raw key stays the stable Picker tag / filter value; only the label
    /// follows the active UI language. Unknown keys pass through unchanged so
    /// future categories remain displayable without a mapping here.
    public func categoryName(_ key: String) -> String {
        switch key {
        case "Greetings":   return pick("问候语", "問候語", "Greetings")
        case "Basics":      return pick("基础", "基礎", "Basics")
        case "Pronouns":    return pick("代词", "代詞", "Pronouns")
        case "Verbs":       return pick("动词", "動詞", "Verbs")
        case "Nouns":       return pick("名词", "名詞", "Nouns")
        case "Time":        return pick("时间", "時間", "Time")
        case "People":      return pick("人物", "人物", "People")
        case "Adjectives":  return pick("形容词", "形容詞", "Adjectives")
        case "Numbers":     return pick("数字", "數字", "Numbers")
        case "Food":        return pick("饮食", "飲食", "Food")
        case "Places":      return pick("地点", "地點", "Places")
        case "Questions":   return pick("常用问句", "常用問句", "Questions")
        default:            return key
        }
    }

    public func bankSummary(total: Int, learned: Int) -> String {
        pick(
            "共 \(total) 词，已学 \(learned) 词",
            "共 \(total) 詞，已學 \(learned) 詞",
            "\(total) words total, \(learned) learned"
        )
    }

    // MARK: - Scenarios

    public var scenariosTitle: String {
        pick("场景对话", "場景對話", "Scenario Dialogues")
    }

    public var scenariosEmpty: String {
        pick("暂无场景", "暫無場景", "No scenarios yet")
    }

    public var scenariosUnavailable: String {
        pick(
            "场景内容暂时无法载入，其他学习功能仍可正常使用。",
            "場景內容暫時無法載入，其他學習功能仍可正常使用。",
            "Scenarios are temporarily unavailable. Other learning features still work."
        )
    }

    public var scenariosImagePlaceholder: String {
        pick("场景配图", "場景配圖", "Scenario image")
    }

    public var scenariosSpeakHelp: String {
        pick("朗读这句", "朗讀這句", "Read this line aloud")
    }

    // MARK: - AI tutor

    public var aiTitle: String {
        pick("AI 伴学", "AI 伴學", "AI Tutor")
    }

    public var aiWelcome: String {
        pick(
            "你好！我是你的粤语学习伙伴，有什么想问的都可以问我～",
            "你好！我是你的粵語學習夥伴，有什麼想問的都可以問我～",
            "Hi! I'm your Cantonese learning partner — ask me anything you like～"
        )
    }

    public var aiTopic: String {
        pick("主题", "主題", "Topic")
    }

    public var aiInputPlaceholder: String {
        pick("输入你想问的问题…", "輸入你想問的問題…", "Type your question…")
    }

    public var aiSend: String {
        pick("发送", "發送", "Send")
    }

    public var aiDynamicQuestion: String {
        pick("动态出题", "動態出題", "Quiz Me")
    }

    public var aiBusy: String {
        pick("AI 思考中…", "AI 思考中…", "AI is thinking…")
    }

    public var aiError: String {
        pick(
            "AI 暂不可用，请稍后再试。你可以去「设置」检查 AI 地址及密钥；其他学习功能不受影响。",
            "AI 暫不可用，請稍後再試。你可以去「設定」檢查 AI 地址及密鑰；其他學習功能不受影響。",
            "AI is temporarily unavailable. Please try again later. You can check the AI address and key in Settings; other learning features are unaffected."
        )
    }

    /// The user-facing request shown in chat when generating a question.
    public func aiQuestionRequest(category: String) -> String {
        pick(
            "帮我出一条「\(category)」练习题",
            "幫我出一條「\(category)」練習題",
            "Give me a practice question about \"\(category)\""
        )
    }

    /// Picker topics for generated questions (learning-category labels).
    public var aiCategories: [String] {
        pick(
            ["日常会话", "茶餐厅", "搭地铁", "问路", "购物"],
            ["日常會話", "茶餐廳", "搭地鐵", "問路", "購物"],
            ["Daily Conversation", "Cha Chaan Teng", "Taking the MTR", "Asking Directions", "Shopping"]
        )
    }

    // MARK: - Stats

    public var statsTitle: String {
        pick("统计", "統計", "Stats")
    }

    public var statsMastery: String {
        pick("掌握度分布", "掌握度分佈", "Mastery Breakdown")
    }

    public var statsKnown: String {
        pick("认识", "認識", "Known")
    }

    public var statsFuzzy: String {
        pick("模糊", "模糊", "Fuzzy")
    }

    public var statsUnknown: String {
        pick("不认识", "不認識", "Unknown")
    }

    public var statsWordsLearned: String {
        pick("已学单词", "已學單詞", "Words Learned")
    }

    public var statsStudyDays: String {
        pick("学习天数", "學習天數", "Study Days")
    }

    // MARK: - Settings

    public var settingsTitle: String {
        pick("设置", "設定", "Settings")
    }

    public var settingsLanguage: String {
        pick("语言", "語言", "Language")
    }

    /// Section header for the language picker. Kept distinct from
    /// `settingsLanguage` so the Picker's inline label and the header don't
    /// render the same word twice.
    public var settingsLanguageHeader: String {
        pick("界面语言", "介面語言", "Interface Language")
    }

    public var settingsProvider: String {
        pick("服务商", "服務商", "Provider")
    }

    public var settingsSpeechRate: String {
        pick("发音语速", "發音語速", "Speech Rate")
    }

    public var settingsSpeechRateHeader: String {
        pick("粤语发音", "粵語發音", "Cantonese Pronunciation")
    }

    public var settingsPronunciationSource: String {
        pick("发音来源", "發音來源", "Audio Source")
    }

    public var settingsSourceNeural: String {
        pick("神经语音（推荐）", "神經語音（推薦）", "Neural voice (recommended)")
    }

    public var settingsSourceSystem: String {
        pick("系统声音", "系統聲音", "System voice")
    }

    public var settingsRateSlow: String {
        pick("慢速（适合学习）", "慢速（適合學習）", "Slow (for learning)")
    }

    public var settingsRateNormal: String {
        pick("正常", "正常", "Normal")
    }

    /// Localized display name for an AI provider, independent of the stored
    /// `rawValue` (which stays stable as the picker tag / persistence key).
    public func settingsProviderName(_ provider: AIProvider) -> String {
        switch provider {
        case .localProxy: return pick("本机代理", "本機代理", "Local Proxy")
        case .deepSeek:   return pick("DeepSeek 官方", "DeepSeek 官方", "DeepSeek Official")
        case .openRouter: return "OpenRouter"
        }
    }

    /// Localized key hint for an AI provider. Does not touch `AIProvider.keyHint`
    /// (which remains the Chinese fallback for non-UI use).
    public func settingsProviderHint(_ provider: AIProvider) -> String {
        switch provider {
        case .localProxy:
            return pick(
                "本机 OpenCode 代理的演示 key，无需真实密钥。",
                "本機 OpenCode 代理的演示 key，無需真實密鑰。",
                "Demo key for the local OpenCode proxy — no real key needed."
            )
        case .deepSeek:
            return pick(
                "在 platform.deepseek.com 申请 API Key。",
                "在 platform.deepseek.com 申請 API Key。",
                "Get an API Key at platform.deepseek.com."
            )
        case .openRouter:
            return pick(
                "在 openrouter.ai 申请 API Key。",
                "在 openrouter.ai 申請 API Key。",
                "Get an API Key at openrouter.ai."
            )
        }
    }

    public var settingsChooseProvider: String {
        pick("选择服务商", "選擇服務商", "Choose a provider")
    }

    public var settingsBaseURL: String {
        pick("服务地址", "服務地址", "Base URL")
    }

    public var settingsAPIKey: String {
        pick("密钥", "密鑰", "API Key")
    }

    public var settingsAPIKeyPlaceholder: String {
        pick("粘贴你的 API Key", "貼上你的 API Key", "Paste your API Key")
    }

    public var settingsModel: String {
        pick("模型", "模型", "Model")
    }

    public var settingsReset: String {
        pick("恢复默认设置", "恢復預設設定", "Reset to Defaults")
    }

    public var settingsAIHint: String {
        pick(
            "核心功能（词卡、测验、发音、场景、统计）无需 AI 即可使用。AI 伴学需要有效的服务地址与密钥；连接失败时会显示友好提示，不影响其他功能。",
            "核心功能（詞卡、測驗、發音、場景、統計）無需 AI 即可使用。AI 伴學需要有效的服務地址與密鑰；連接失敗時會顯示友好提示，不影響其他功能。",
            "Core features (word cards, quiz, speech, scenarios, stats) work without AI. AI Tutor needs a valid base URL and API key; connection failures show a friendly message and don't affect other features."
        )
    }

    /// Section header grouping the AI provider/URL/key/model fields.
    public var settingsAISection: String {
        pick("AI 伴学设置", "AI 伴學設定", "AI Tutor Settings")
    }
}
