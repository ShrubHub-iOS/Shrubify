import Foundation

enum LyricsTimingTier: Int, Comparable {
    /// 没有时间轴（Genius 那种纯文本），或者时间轴稀疏到不可用。
    case untimed = 0
    /// 行级时间轴（LRCLIB 的 synced lyrics、没有 yrc 的网易云…）。
    case line = 1
    /// 词级时间轴（Spicy / AMLL / yrc / Petit 的逐字档 / MxM 的 richsync）。
    case word = 2

    static func < (lhs: LyricsTimingTier, rhs: LyricsTimingTier) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    /// 日志用。写死字符串而不是 `\(self)`：反射形式跨 Swift 版本不稳定，日志要能 grep。
    var logName: String {
        switch self {
        case .untimed: return "untimed"
        case .line: return "line-timed"
        case .word: return "word-timed"
        }
    }
}

struct LyricsAutoSelectPick {
    let dto: LyricsDto
    /// **实际**给出这份歌词的源（不是"链路的第几跳"）。
    let source: LyricsSource
    let tier: LyricsTimingTier
    /// 从链路起跑到这份答案到手用了多久（秒）。只用于日志。
    let elapsed: TimeInterval

}

enum LyricsAutoSelect {
    static let totalBudget: TimeInterval = 16
    static let fastSourceTimeout: TimeInterval = 3
    static let slowSourceTimeout: TimeInterval = 5

    static func tier(of dto: LyricsDto) -> LyricsTimingTier {
        if hasUsableWordLevelData(dto) { return .word }
        if hasUsableLineLevelData(dto) { return .line }
        return .untimed
    }

    static func timeout(for source: LyricsSource) -> TimeInterval {
        switch source {
        case .lrcRed:
            // Cold lookups may need a direct-file miss, catalog lookup and TTML download.
            return 7
        case .lrclib, .amllTtml, .spicy:
            return fastSourceTimeout
        case .musixmatch, .petit, .netease, .genius, .appleMusicOfficialTtml,
             .bini, .unison, .qqMusic, .kugou, .lyricsPlus:
            // 这四个新源每个都要**两个**请求（搜索 + 取词），酷狗还可能连试三条候选，
            // 所以一律按"慢源"给 5 秒。
            return slowSourceTimeout
        case .notReplaced, .autoSelect, .amLyrics:
            return 0
        }
    }
}
