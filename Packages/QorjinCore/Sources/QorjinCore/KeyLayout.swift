import Foundation

/// 键位：按 QWERTY 位置把按键映射成目标文字。
/// 映射表逐项照搬 Windows 版 tsf/KKTSF.cpp（kArabicMap / kCyrillicMap / kUyghurMap / kKyrgyzMap / kRussianMap），
/// 两个平台按同一个键打出同一个字母。
public enum KeyLayout {
    /// QWERTY 三行字母（手机键盘的基础排布）
    public static let letterRows: [[Character]] = [
        Array("qwertyuiop"),
        Array("asdfghjkl"),
        Array("zxcvbnm"),
    ]

    /// 按键输出；shift 为大写层。没有映射时返回 nil（英文模式返回原字母）。
    public static func output(for key: Character, mode: InputMode, shift: Bool) -> String? {
        var base: Character = shift ? Character(key.uppercased()) : Character(key.lowercased())
        // 数字键的 Shift 层与 PC 键盘相同：1→! 2→@ …（西里尔哈萨克语里对应大写的 Ә Ч Ң …）
        if shift, let digit = key.wholeNumberValue, key.isASCII {
            base = Array(")!@#$%^&*(")[digit]
        }
        if mode == .english { return String(base) }
        return table(for: mode)[base]
    }

    public static func table(for mode: InputMode) -> [Character: String] {
        switch mode {
        case .kazakhArabic: return kazakhArabic
        case .kazakhCyrillic: return kazakhCyrillic
        case .uyghur: return uyghur
        case .kyrgyz: return kyrgyz
        case .russian: return russian
        case .english: return [:]
        }
    }

    // 哈萨克语（阿拉伯字母）
    static let kazakhArabic: [Character: String] = [
        "a": "ھ", "b": "ب", "c": "ع", "d": "د", "e": "ء", "f": "ا", "g": "ە", "h": "ى", "i": "ڭ", "j": "ق",
        "k": "ك", "l": "ل", "m": "م", "n": "ن", "o": "و", "p": "پ", "q": "چ", "r": "ر", "s": "س", "t": "ت",
        "u": "ۇ", "v": "ۆ", "w": "ۋ", "x": "ش", "y": "ي", "z": "ز",
        "A": "ٵ", "B": "ب", "C": "ع", "D": "د", "E": "ء", "F": "ف", "G": "گ", "H": "ح", "I": "ڭ", "J": "ج",
        "K": "ك", "L": "ل", "M": "م", "N": "ن", "O": "ٶ", "P": "پ", "Q": "چ", "R": "ر", "S": "س", "T": "ت",
        "U": "ٷ", "V": "ۆ", "W": "ۋ", "X": "ش", "Y": "ي", "Z": "ز",
        ";": "؛", "?": "؟", ",": "،",
    ]

    // 哈萨克语（西里尔字母）：数字键位上的 ә ч ң і ү ө һ э я ю 等在手机上放到第四行
    static let kazakhCyrillic: [Character: String] = [
        "a": "а", "b": "б", "c": "ғ", "d": "д", "e": "е", "f": "ф", "g": "г", "h": "х", "i": "ы", "j": "ж",
        "k": "к", "l": "л", "m": "м", "n": "н", "o": "о", "p": "п", "q": "қ", "r": "р", "s": "с", "t": "т",
        "u": "ұ", "v": "в", "w": "у", "x": "ш", "y": "и", "z": "з",
        "A": "А", "B": "Б", "C": "Ғ", "D": "Д", "E": "Е", "F": "Ф", "G": "Г", "H": "Х", "I": "Ы", "J": "Ж",
        "K": "К", "L": "Л", "M": "М", "N": "Н", "O": "О", "P": "П", "Q": "Қ", "R": "Р", "S": "С", "T": "Т",
        "U": "Ұ", "V": "В", "W": "У", "X": "Ш", "Y": "И", "Z": "З",
        "1": "ә", "!": "Ә", "2": "ч", "@": "Ч", "3": "ң", "#": "Ң", "4": "і", "$": "І",
        "5": "ү", "%": "Ү", "6": "ө", "^": "Ө", "7": "һ", "&": "Һ", "8": "э", "*": "Э",
        "9": "я", "(": "Я", "0": "ю", ")": "Ю", "-": "щ", "_": "Щ", "=": "ц", "+": "Ц",
        "/": "ё", "`": "й", "~": "Й", "'": "ъ",
    ]

    /// 西里尔哈萨克语手机键盘的第四行（Windows 版数字键上的字母）
    public static let kazakhCyrillicExtraRow: [Character] = Array("1234567890")

    // 维吾尔语（标准维吾尔文键盘）
    static let uyghur: [Character: String] = [
        "q": "چ", "w": "ۋ", "e": "ې", "r": "ر", "t": "ت", "y": "ي", "u": "ۇ", "i": "ڭ", "o": "و", "p": "پ",
        "a": "ھ", "s": "س", "d": "د", "f": "ا", "g": "ە", "h": "ى", "j": "ق", "k": "ك", "l": "ل", ";": "؛",
        "z": "ز", "x": "ش", "c": "غ", "v": "ۈ", "b": "ب", "n": "ن", "m": "م", ",": "،", "/": "ئ",
        "D": "ژ", "F": "ف", "G": "گ", "H": "خ", "J": "ج", "K": "ۆ", "?": "؟",
        "Q": "چ", "W": "ۋ", "E": "ې", "R": "ر", "T": "ت", "Y": "ي", "U": "ۇ", "I": "ڭ", "O": "و", "P": "پ",
        "A": "ھ", "S": "س", "L": "ل", "Z": "ز", "X": "ش", "C": "غ", "V": "ۈ", "B": "ب", "N": "ن", "M": "م",
    ]

    // 柯尔克孜语（中国新疆，GB/T 31917）
    static let kyrgyz: [Character: String] = [
        "q": "چ", "w": "ۋ", "e": "ۅ", "r": "ر", "t": "ت", "y": "ي", "u": "ۇ", "i": "ڭ", "o": "و", "p": "پ",
        "a": "ھ", "s": "س", "d": "د", "f": "ا", "g": "ە", "h": "ى", "j": "ق", "k": "ك", "l": "ل", ";": "؛",
        "z": "ز", "x": "ش", "c": "ع", "v": "ۉ", "b": "ب", "n": "ن", "m": "م", ",": "،", "/": "ئ",
        "D": "ح", "F": "ف", "G": "گ", "J": "ج", "?": "؟",
        "Q": "چ", "W": "ۋ", "E": "ۅ", "R": "ر", "T": "ت", "Y": "ي", "U": "ۇ", "I": "ڭ", "O": "و", "P": "پ",
        "A": "ھ", "S": "س", "H": "ى", "K": "ك", "L": "ل", "Z": "ز", "X": "ش", "C": "ع", "V": "ۉ", "B": "ب",
        "N": "ن", "M": "م",
    ]

    // 俄语（ЙЦУКЕН）
    static let russian: [Character: String] = [
        "q": "й", "w": "ц", "e": "у", "r": "к", "t": "е", "y": "н", "u": "г", "i": "ш", "o": "щ", "p": "з",
        "a": "ф", "s": "ы", "d": "в", "f": "а", "g": "п", "h": "р", "j": "о", "k": "л", "l": "д",
        "z": "я", "x": "ч", "c": "с", "v": "м", "b": "и", "n": "т", "m": "ь",
        "[": "х", "]": "ъ", ";": "ж", "'": "э", ",": "б", ".": "ю", "`": "ё",
        "Q": "Й", "W": "Ц", "E": "У", "R": "К", "T": "Е", "Y": "Н", "U": "Г", "I": "Ш", "O": "Щ", "P": "З",
        "A": "Ф", "S": "Ы", "D": "В", "F": "А", "G": "П", "H": "Р", "J": "О", "K": "Л", "L": "Д",
        "Z": "Я", "X": "Ч", "C": "С", "V": "М", "B": "И", "N": "Т", "M": "Ь",
    ]
}
