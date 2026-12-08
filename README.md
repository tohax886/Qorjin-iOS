# Qorjin输入法 iOS 版

iPhone / iPad 自定义键盘，支持哈萨克语（阿拉伯字母、西里尔字母）、维吾尔语、柯尔克孜语、俄语、英文，带词语补全。
键位和词库与 Windows 版（`D:\电脑端应用\KK输入法`）一致。

## 目录

| 路径 | 内容 |
|---|---|
| `project.yml` | 工程描述（XcodeGen）。在 Mac 上运行 `xcodegen generate` 生成 `Qorjin.xcodeproj` |
| `App/` | 宿主 App：用户从 App Store 安装的程序，只放启用说明 |
| `Keyboard/` | 键盘扩展：`KeyboardViewController.swift` 是键盘界面，`Resources/` 是补全词库 |
| `Packages/QorjinCore/` | 核心库：键位映射（`KeyLayout`）、词语补全（`SuggestEngine`），不依赖 UIKit，可单独测试 |
| `.github/workflows/ios.yml` | 云端编译：推送后在 GitHub 的 macOS 机器上测试并编译 |

## 开发流程（没有 Mac）

1. 在 Windows 上用 VS Code 改代码。
2. 提交并推送到 GitHub：`git push`。
3. 在 GitHub 仓库的 **Actions** 页看结果：核心库测试 + 模拟器版编译。编好的模拟器 App 可在该次运行的 Artifacts 里下载。

GitHub Actions 对公开仓库免费；私有仓库每月有免费额度，macOS 机器按 10 倍计时。

### 第一次推送

```bash
cd "D:/电脑端应用/Qorjin-iOS"
git remote add origin https://github.com/<你的用户名>/Qorjin-iOS.git
git push -u origin main
```

## 没有开发者账号时装到自己的 iPhone

1. 在 GitHub Actions 最新一次成功运行的 Artifacts 里下载 `Qorjin-unsigned-ipa`，解压得到 `Qorjin-unsigned.ipa`。
2. Windows 上安装 Sideloadly（https://sideloadly.io ）和 Apple 官方的 iTunes（提供 iPhone 驱动）。
3. 用数据线连接 iPhone，在 Sideloadly 里选择这个 ipa，填你的 Apple ID，点 Start。
4. iPhone 上：设置 → 通用 → VPN 与设备管理 → 信任你的 Apple ID；iOS 16 以上还要打开 设置 → 隐私与安全性 → 开发者模式。
5. 设置 → 通用 → 键盘 → 键盘 → 添加新键盘 → Qorjin。

限制：免费 Apple ID 签名 7 天过期，过期后重新安装即可；同时最多 3 个自签名 App；只能装在自己的设备上。

## 需要 Mac 的环节

云端编译只能证明代码能编过，下面这些必须在一台 Mac 上做（自己的、借的，或租用云 Mac，比如 MacinCloud）：

- 在模拟器或真机上实际打字调试键盘
- 真机安装、上架 App Store

上架还需要 Apple 开发者账号（个人每年 99 美元），拿到 Team ID 后填进 `project.yml` 的 `DEVELOPMENT_TEAM`。

## 本地测试核心库（可选）

装了 Swift 工具链（https://www.swift.org/install/windows/ ）后，可以不经过云端直接测试键位和补全：

```bash
cd Packages/QorjinCore
swift test
```

## 词库来源

`Keyboard/Resources/words-*.txt` 由 Leipzig Corpora Collection（https://wortschatz.uni-leipzig.de）的哈萨克语、维吾尔语、柯尔克孜语语料统计生成。
哈萨克语阿拉伯字母版和柯尔克孜语是由西里尔字母按规则转写的，个别词可能有误。发布前要确认语料的使用许可。
