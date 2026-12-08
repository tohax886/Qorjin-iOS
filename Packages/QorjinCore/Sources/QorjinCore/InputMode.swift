import Foundation

/// 输入模式。原始值与 Windows 版（HKCU\Software\KKTSF\Mode）一致，方便以后同步设置。
public enum InputMode: Int, CaseIterable, Codable {
    case kazakhArabic = 0
    case kazakhCyrillic = 1
    case english = 2
    case uyghur = 3
    case kyrgyz = 4
    case russian = 5

    /// 键盘上显示的名称（该语言自己的写法）
    public var nativeName: String {
        switch self {
        case .kazakhArabic: return "قازاقشا"
        case .kazakhCyrillic: return "Қазақша"
        case .english: return "English"
        case .uyghur: return "ئۇيغۇرچە"
        case .kyrgyz: return "قىرعىزچە"
        case .russian: return "Русский"
        }
    }

    /// 中文名称（宿主 App 里显示）
    public var chineseName: String {
        switch self {
        case .kazakhArabic: return "哈萨克语（阿拉伯字母）"
        case .kazakhCyrillic: return "哈萨克语（西里尔字母）"
        case .english: return "英文"
        case .uyghur: return "维吾尔语"
        case .kyrgyz: return "柯尔克孜语"
        case .russian: return "俄语"
        }
    }

    /// 文字是否从右往左写
    public var isRightToLeft: Bool {
        switch self {
        case .kazakhArabic, .uyghur, .kyrgyz: return true
        default: return false
        }
    }

    /// 对应的补全词库文件名（Keyboard/Resources 下），没有词库的模式为 nil
    public var wordListName: String? {
        switch self {
        case .kazakhArabic: return "words-kk-arab"
        case .kazakhCyrillic: return "words-kk-cyrl"
        case .uyghur: return "words-ug"
        case .kyrgyz: return "words-ky-arab"
        default: return nil
        }
    }

    /// 显示顺序：与 Windows 版模式菜单一致
    public static let displayOrder: [InputMode] = [.kazakhArabic, .kazakhCyrillic, .uyghur, .kyrgyz, .russian, .english]
}
