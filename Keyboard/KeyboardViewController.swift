import UIKit
import QorjinCore

/// Qorjin 键盘：QWERTY 位置上显示目标语言字母，上方一行词语补全。
/// 界面全部用代码搭建，不用 storyboard，键位改动只改 QorjinCore/KeyLayout。
final class KeyboardViewController: UIInputViewController {
    private var mode: InputMode = KeyboardSettings.mode
    private var shift = false
    private var engines: [InputMode: SuggestEngine] = [:]

    private let suggestionBar = UIStackView()
    private let keyRows = UIStackView()
    private var heightConstraint: NSLayoutConstraint?

    // MARK: - 生命周期

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear

        suggestionBar.axis = .horizontal
        suggestionBar.distribution = .fillEqually
        suggestionBar.spacing = 1

        keyRows.axis = .vertical
        keyRows.distribution = .fillEqually
        keyRows.spacing = 10

        let stack = UIStackView(arrangedSubviews: [suggestionBar, keyRows])
        stack.axis = .vertical
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 3),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -3),
            stack.topAnchor.constraint(equalTo: view.topAnchor, constant: 4),
            stack.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -4),
            suggestionBar.heightAnchor.constraint(equalToConstant: 36),
        ])
        rebuildKeys()
        refreshSuggestions()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateHeight()
    }

    private func updateHeight() {
        // 第四行（西里尔字母的 ә ң і 等）出现时键盘加高
        let rows = mode == .kazakhCyrillic ? 5 : 4
        let height = CGFloat(36 + 6 + rows * 42 + (rows - 1) * 10 + 8)
        if heightConstraint == nil {
            heightConstraint = view.heightAnchor.constraint(equalToConstant: height)
            heightConstraint?.priority = .defaultHigh
            heightConstraint?.isActive = true
        } else {
            heightConstraint?.constant = height
        }
    }

    override func textDidChange(_ textInput: UITextInput?) {
        super.textDidChange(textInput)
        refreshSuggestions()
    }

    // MARK: - 键盘布局

    private func rebuildKeys() {
        keyRows.arrangedSubviews.forEach { $0.removeFromSuperview() }

        if mode == .kazakhCyrillic {
            keyRows.addArrangedSubview(row(KeyLayout.kazakhCyrillicExtraRow.map { letterKey($0) }))
        }
        let letters = KeyLayout.letterRows
        keyRows.addArrangedSubview(row(letters[0].map { letterKey($0) }))
        keyRows.addArrangedSubview(row(letters[1].map { letterKey($0) }))

        let shiftKey = functionKey(symbol: shift ? "shift.fill" : "shift", action: #selector(toggleShift))
        let deleteKey = functionKey(symbol: "delete.left", action: #selector(deleteBackward))
        keyRows.addArrangedSubview(row([shiftKey] + letters[2].map { letterKey($0) } + [deleteKey]))

        var bottom: [UIView] = []
        if needsInputModeSwitchKey {
            let globe = functionKey(symbol: "globe", action: nil)
            globe.addTarget(self, action: #selector(handleInputModeList(from:with:)), for: .allTouchEvents)
            bottom.append(globe)
        }
        bottom.append(functionKey(title: mode.nativeName, action: #selector(nextLanguage)))
        let space = functionKey(title: "␣", action: #selector(insertSpace))
        space.widthAnchor.constraint(greaterThanOrEqualToConstant: 140).isActive = true
        bottom.append(space)
        bottom.append(functionKey(symbol: "return", action: #selector(insertReturn)))
        let bottomRow = row(bottom)
        bottomRow.distribution = .fillProportionally
        keyRows.addArrangedSubview(bottomRow)
    }

    private func row(_ keys: [UIView]) -> UIStackView {
        let stack = UIStackView(arrangedSubviews: keys)
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.spacing = 5
        return stack
    }

    private func letterKey(_ key: Character) -> UIButton {
        let button = KeyButton(type: .system)
        let text = KeyLayout.output(for: key, mode: mode, shift: shift) ?? String(key)
        button.setTitle(text, for: .normal)
        button.accessibilityIdentifier = String(key)
        button.addTarget(self, action: #selector(letterTapped(_:)), for: .touchUpInside)
        return button
    }

    private func functionKey(title: String? = nil, symbol: String? = nil, action: Selector?) -> UIButton {
        let button = KeyButton(type: .system)
        button.isFunction = true
        if let symbol = symbol { button.setImage(UIImage(systemName: symbol), for: .normal) }
        if let title = title { button.setTitle(title, for: .normal) }
        if let action = action { button.addTarget(self, action: action, for: .touchUpInside) }
        return button
    }

    // MARK: - 按键

    @objc private func letterTapped(_ sender: UIButton) {
        guard let text = sender.title(for: .normal) else { return }
        textDocumentProxy.insertText(text)
        if shift {
            shift = false
            rebuildKeys()
        }
        refreshSuggestions()
    }

    @objc private func toggleShift() {
        shift.toggle()
        rebuildKeys()
    }

    @objc private func deleteBackward() {
        textDocumentProxy.deleteBackward()
        refreshSuggestions()
    }

    @objc private func insertSpace() {
        textDocumentProxy.insertText(" ")
        refreshSuggestions()
    }

    @objc private func insertReturn() {
        textDocumentProxy.insertText("\n")
        refreshSuggestions()
    }

    @objc private func nextLanguage() {
        let order = InputMode.displayOrder
        let index = order.firstIndex(of: mode) ?? 0
        mode = order[(index + 1) % order.count]
        KeyboardSettings.mode = mode
        shift = false
        rebuildKeys()
        updateHeight()
        refreshSuggestions()
    }

    // MARK: - 词语补全

    private func engine(for mode: InputMode) -> SuggestEngine? {
        if let engine = engines[mode] { return engine }
        guard mode.wordListName != nil, let engine = SuggestEngine(mode: mode, bundle: Bundle(for: KeyboardViewController.self)) else {
            return nil
        }
        engines[mode] = engine
        return engine
    }

    /// 光标前正在输入的词
    private var currentWord: String {
        let before = textDocumentProxy.documentContextBeforeInput ?? ""
        let word = before.reversed().prefix { $0.isLetter || $0 == "\u{0621}" || $0 == "\u{0674}" }
        return String(word.reversed())
    }

    private func refreshSuggestions() {
        suggestionBar.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let typed = currentWord
        let words = typed.isEmpty ? [] : (engine(for: mode)?.suggestions(for: typed, limit: 3) ?? [])
        for word in words {
            let button = UIButton(type: .system)
            button.setTitle(word, for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: 17)
            button.setTitleColor(.label, for: .normal)
            button.addAction(UIAction { [weak self] _ in self?.accept(word, typed: typed) }, for: .touchUpInside)
            suggestionBar.addArrangedSubview(button)
        }
        if words.isEmpty { suggestionBar.addArrangedSubview(UIView()) }
    }

    private func accept(_ word: String, typed: String) {
        guard let engine = engine(for: mode) else { return }
        textDocumentProxy.insertText(engine.remainder(of: word, typed: typed) + " ")
        refreshSuggestions()
    }
}

/// 圆角按键：字母键白底，功能键灰底，跟随深浅色
final class KeyButton: UIButton {
    var isFunction = false {
        didSet { updateColors() }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.cornerRadius = 5
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.25
        layer.shadowOffset = CGSize(width: 0, height: 1)
        layer.shadowRadius = 0
        titleLabel?.font = .systemFont(ofSize: 22)
        tintColor = .label
        setTitleColor(.label, for: .normal)
        updateColors()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    override func traitCollectionDidChange(_ previous: UITraitCollection?) {
        super.traitCollectionDidChange(previous)
        updateColors()
    }

    private func updateColors() {
        let dark = traitCollection.userInterfaceStyle == .dark
        if isFunction {
            backgroundColor = dark ? UIColor(white: 0.27, alpha: 1) : UIColor(red: 0.67, green: 0.70, blue: 0.74, alpha: 1)
            titleLabel?.font = .systemFont(ofSize: 15)
        } else {
            backgroundColor = dark ? UIColor(white: 0.42, alpha: 1) : .white
        }
    }
}

/// 键盘扩展自己的设置（当前语言）。以后要和宿主 App 共享设置时改用 App Group。
enum KeyboardSettings {
    private static let key = "QorjinMode"

    static var mode: InputMode {
        get { InputMode(rawValue: UserDefaults.standard.integer(forKey: key)) ?? .kazakhArabic }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: key) }
    }
}
