import SwiftUI
import QorjinCore

@main
struct QorjinApp: App {
    var body: some Scene {
        WindowGroup {
            SetupView()
        }
    }
}

/// 宿主 App 首页：告诉用户怎么在系统设置里启用键盘
struct SetupView: View {
    @State private var sample = ""

    var body: some View {
        NavigationView {
            List {
                Section("启用键盘") {
                    Label("打开 设置 → 通用 → 键盘 → 键盘", systemImage: "1.circle")
                    Label("点「添加新键盘…」，选择 Qorjin", systemImage: "2.circle")
                    Label("打字时长按 🌐 切换到 Qorjin", systemImage: "3.circle")
                    Button("打开系统设置") {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    }
                }
                Section("支持的语言") {
                    ForEach(InputMode.displayOrder, id: \.self) { mode in
                        HStack {
                            Text(mode.chineseName)
                            Spacer()
                            Text(mode.nativeName).foregroundColor(.secondary)
                        }
                    }
                }
                Section("试一试") {
                    TextField("在这里切换到 Qorjin 键盘打字", text: $sample)
                }
            }
            .navigationTitle("Qorjin输入法")
        }
    }
}
