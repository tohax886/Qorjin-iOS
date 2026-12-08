import Foundation

/// 字母模式的词语补全：按前缀在词频表里查词。
/// 词库格式与 Windows 版相同：每行 `词<TAB>词频`，`#` 开头为注释。
public final class SuggestEngine {
    private let mode: InputMode
    private var keys: [String] = []      // 规范化后的词，升序
    private var words: [String] = []
    private var freqs: [Int] = []

    public var count: Int { keys.count }

    public init(mode: InputMode, text: String) {
        self.mode = mode
        var entries: [(key: String, word: String, freq: Int)] = []
        entries.reserveCapacity(130_000)
        text.enumerateLines { line, _ in
            guard !line.isEmpty, !line.hasPrefix("#"), let tab = line.firstIndex(of: "\t") else { return }
            let word = String(line[..<tab])
            guard let freq = Int(line[line.index(after: tab)...]) else { return }
            entries.append((SuggestEngine.normalize(word, mode: mode), word, freq))
        }
        // 按 UTF-16 码元比较，与二分查找一致
        entries.sort { $0.key.utf16.lexicographicallyPrecedes($1.key.utf16) }
        keys = entries.map { $0.key }
        words = entries.map { $0.word }
        freqs = entries.map { $0.freq }
    }

    /// 从 App/扩展包里的资源文件加载
    public convenience init?(mode: InputMode, bundle: Bundle) {
        guard let name = mode.wordListName,
              let url = bundle.url(forResource: name, withExtension: "txt"),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return nil }
        self.init(mode: mode, text: text)
    }

    /// 规范化：西里尔转小写；阿拉伯字母把带 hamza 的合体字母拆成 ء + 字母（与 Windows 版一致）
    public static func normalize(_ text: String, mode: InputMode) -> String {
        if mode == .kazakhCyrillic || mode == .russian { return text.lowercased() }
        var result = ""
        result.reserveCapacity(text.count + 2)
        for scalar in text.unicodeScalars {
            switch scalar.value {
            case 0x0674: result += "\u{0621}"            // ٴ → ء
            case 0x0675: result += "\u{0621}\u{0627}"    // ٵ → ءا
            case 0x0676: result += "\u{0621}\u{0648}"    // ٶ → ءو
            case 0x0677: result += "\u{0621}\u{06C7}"    // ٷ → ءۇ
            case 0x0678: result += "\u{0621}\u{0649}"    // ٸ → ءى
            case 0x0640: break                           // ـ 连接线
            default: result.unicodeScalars.append(scalar)
            }
        }
        return result
    }

    private func lowerBound(_ prefix: String) -> Int {
        var low = 0, high = keys.count
        while low < high {
            let mid = (low + high) / 2
            if keys[mid].utf16.lexicographicallyPrecedes(prefix.utf16) { low = mid + 1 } else { high = mid }
        }
        return low
    }

    /// 以 typed 开头、比它长的词，按词频降序，最多 limit 个；输入的大小写会带到候选上
    public func suggestions(for typed: String, limit: Int = 3) -> [String] {
        let prefix = SuggestEngine.normalize(typed, mode: mode)
        guard prefix.count >= 1, !keys.isEmpty else { return [] }
        var found: [(freq: Int, index: Int)] = []
        var index = lowerBound(prefix)
        var scanned = 0
        while index < keys.count, scanned < 4000, keys[index].hasPrefix(prefix) {
            if keys[index] != prefix { found.append((freqs[index], index)) }
            index += 1
            scanned += 1
        }
        found.sort { $0.freq != $1.freq ? $0.freq > $1.freq : $0.index < $1.index }
        var result: [String] = []
        for item in found where result.count < limit {
            let word = SuggestEngine.applyCase(typed: typed, word: words[item.index])
            if !result.contains(word) { result.append(word) }
        }
        return result
    }

    /// 补全时要接在光标后面的剩余部分（已输入的字母保持不动）
    public func remainder(of word: String, typed: String) -> String {
        let typedLength = SuggestEngine.normalize(typed, mode: mode).count
        guard typedLength < word.count else { return "" }
        return String(word.dropFirst(typedLength))
    }

    static func applyCase(typed: String, word: String) -> String {
        guard let first = typed.first, first.isUppercase else { return word }
        let letters = typed.filter { $0.isLetter }
        if letters.count >= 2, letters.allSatisfy({ $0.isUppercase }) { return word.uppercased() }
        return word.prefix(1).uppercased() + word.dropFirst()
    }
}
