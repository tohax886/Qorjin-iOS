import XCTest
@testable import QorjinCore

final class KeyLayoutTests: XCTestCase {
    // 与 Windows 版端到端测试相同的输入：salem → سھلءم，4a → іа，sflfm → سالام，ev → ۅۉ，rjn → кот
    func testMatchesWindowsVersion() {
        func type(_ keys: String, _ mode: InputMode) -> String {
            keys.compactMap { KeyLayout.output(for: $0, mode: mode, shift: false) }.joined()
        }
        XCTAssertEqual(type("salem", .kazakhArabic), "سھلءم")
        XCTAssertEqual(type("4a", .kazakhCyrillic), "іа")
        XCTAssertEqual(type("sflfm", .uyghur), "سالام")
        XCTAssertEqual(type("ev", .kyrgyz), "ۅۉ")
        XCTAssertEqual(type("rjn", .russian), "кот")
        XCTAssertEqual(type("abc", .english), "abc")
    }

    func testShiftLayer() {
        XCTAssertEqual(KeyLayout.output(for: "a", mode: .kazakhArabic, shift: true), "ٵ")
        XCTAssertEqual(KeyLayout.output(for: "q", mode: .kazakhCyrillic, shift: true), "Қ")
        XCTAssertEqual(KeyLayout.output(for: "d", mode: .uyghur, shift: true), "ژ")
        XCTAssertEqual(KeyLayout.output(for: "1", mode: .kazakhCyrillic, shift: false), "ә")
        XCTAssertEqual(KeyLayout.output(for: "1", mode: .kazakhCyrillic, shift: true), "Ә")
    }

    func testEveryLetterKeyHasOutput() {
        for mode in InputMode.allCases {
            for row in KeyLayout.letterRows {
                for key in row {
                    XCTAssertNotNil(KeyLayout.output(for: key, mode: mode, shift: false), "\(mode) \(key)")
                }
            }
        }
    }
}

final class SuggestEngineTests: XCTestCase {
    let cyrillic = "# test\nқазақ\t900\nқазақстан\t800\nқазан\t50\nмен\t1000\nменің\t300\n"
    let arabic = "قازاق\t900\nءبىر\t700\nءبىرىنشى\t200\n"

    func testPrefixOrderedByFrequency() {
        let engine = SuggestEngine(mode: .kazakhCyrillic, text: cyrillic)
        XCTAssertEqual(engine.count, 5)
        XCTAssertEqual(engine.suggestions(for: "қаза", limit: 3), ["қазақ", "қазақстан", "қазан"])
        XCTAssertEqual(engine.suggestions(for: "мен"), ["менің"]) // 完全相同的词不作为补全
    }

    func testCaseFollowsInput() {
        let engine = SuggestEngine(mode: .kazakhCyrillic, text: cyrillic)
        XCTAssertEqual(engine.suggestions(for: "Қаза", limit: 1), ["Қазақ"])
        XCTAssertEqual(engine.suggestions(for: "ҚАЗА", limit: 1), ["ҚАЗАҚ"])
    }

    // 键盘 Shift+A 打出的 ٵ 与词库里的 ءا 视为相同；补全只接上剩余部分
    func testArabicHamzaNormalization() {
        let engine = SuggestEngine(mode: .kazakhArabic, text: arabic)
        XCTAssertEqual(engine.suggestions(for: "ءبى", limit: 2), ["ءبىر", "ءبىرىنشى"])
        XCTAssertEqual(SuggestEngine.normalize("ٵ", mode: .kazakhArabic), "ءا")
        XCTAssertEqual(engine.remainder(of: "قازاق", typed: "قاز"), "اق")
    }
}
