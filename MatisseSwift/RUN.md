# MatisseSwift 运行指南

## 环境要求

- **macOS** 13.0+ (Ventura 或更高)
- **Xcode** 15.0+
- **iOS** 16.0+ (部署目标) / iOS 17.0+ (Demo 运行)
- **Swift** 5.9+

## 快速开始

### 方式一：运行 Demo App (推荐)

Demo app 已经配置好本地 Swift Package 依赖，可以直接打开运行：

```bash
open Demo/MatisseDemo.xcodeproj
```

然后在 Xcode 中：
1. 选择 **MatisseDemo** scheme
2. 选择一个 iOS 16+ 模拟器（例如 iPhone 17）
3. 点击 **Run** (⌘R)

### 方式二：命令行编译（无需打开 Xcode）

在 `MatisseSwift/` 目录下执行：

```bash
# 列出可用的模拟器
xcrun simctl list devices available

# 编译 Demo for iOS Simulator
xcodebuild \
  -project Demo/MatisseDemo.xcodeproj \
  -scheme MatisseDemo \
  -sdk iphonesimulator \
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=26.5' \
  build
```

### 方式三：在其他项目中引用

在你的 `Package.swift` 中添加依赖：

```swift
dependencies: [
    .package(path: "../MatisseSwift") // 本地路径，或者使用你的 git URL
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: ["MatisseSwift"]
    )
]
```

## 首次运行配置

### Info.plist 权限

在你的 app target 的 `Info.plist` 中添加这些键：

| Key | 说明 |
|-----|------|
| `NSPhotoLibraryUsageDescription` | 读取照片/视频需要，例如："Used to select photos and videos from your library." |
| `NSPhotoLibraryAddUsageDescription` | 保存到相册需要（开启相机拍摄时） |
| `NSCameraUsageDescription` | 拍照需要（开启 `.capture(true)` 时） |
| `NSMicrophoneUsageDescription` | 录视频需要（开启相机拍摄时） |

Demo 已经预配置好了这些权限。

## 使用示例

```swift
import SwiftUI
import MatisseSwift

struct ContentView: View {
    @State private var showPicker = false
    @State private var selected: [MediaItem] = []

    var body: some View {
        Button("选择图片") {
            Matisse.choose(.ofImage())
                .countable(true)        // 显示数字编号
                .maxSelectable(9)       // 最多选择 9 张
                .spanCount(3)           // 每行 3 列
                .showPreview(true)      // 允许全屏预览
                .theme(.zhihu)          // 浅色主题，使用 .dracula 为深色
                .onCommit { items, original in
                    self.selected = items
                    // 获取实际文件 URL
                    MediaItem.resolveURLs(for: items) { urls in
                        print("选中文件：", urls)
                    }
                }
                .present(in: $showPicker)
            showPicker = true
        }
        .sheet(isPresented: $showPicker) {
            Matisse.presentedView()
                .ignoresSafeArea()
        }
    }
}
```

更多配置选项参见 [README.md](./README.md)。

## 常见问题

### 1. 编译错误：`no such module 'UIKit'`

这是因为你在 macOS 平台直接执行了 `swift build`。MatisseSwift 是 iOS-only 框架，请使用 Xcode 或者在 `xcodebuild` 中指定 `-sdk iphonesimulator`。

### 2. SPM 错误：`package 'package.swift' is using Swift tools version 3.1.0`

检查 `Package.swift` 文件开头是否有不可见的 UTF-8 BOM 字符。本仓库已经修复此问题，如果你在其他地方遇到，删除开头的 BOM (`EF BB BF`) 即可。

### 3. 模拟器没有显示照片

模拟器默认是空白相册，可以手动添加测试图片：
```bash
# 把图片添加到模拟器相册
xcrun simctl addmedia booted /path/to/your/test.jpg
```

### 4. 重复 raw value 编译错误

本仓库已经移除了重复的 `.mov` case（MOV 文件已经通过 `.quicktime` 处理），如果你自定义 MIME 类型，确保所有 raw value 唯一。

## 项目结构

```
MatisseSwift/
├── Package.swift                    # SPM 包定义
├── README.md                        # 主文档
├── RUN.md                           # 本运行指南
├── Sources/MatisseSwift/
│   ├── Matisse.swift                # 入口 / Builder API
│   ├── Models/                      # 数据模型
│   │   ├── MimeType.swift
│   │   ├── MediaItem.swift
│   │   ├── Album.swift
│   │   └── MatisseConfiguration.swift
│   ├── Loader/MediaLoader.swift     # Photos.framework 封装
│   ├── State/SelectionState.swift   # 选择状态管理
│   ├── Theme/MatisseTheme.swift     # 主题定义
│   ├── Filters/MatisseFilter.swift  # 过滤器协议和内置过滤器
│   └── Views/                       # SwiftUI 视图
│       ├── MatissePicker.swift
│       ├── MediaGrid.swift
│       ├── MediaGridCell.swift
│       ├── TopToolbar.swift
│       ├── BottomToolbar.swift
│       ├── AlbumDropdown.swift
│       ├── CheckView.swift
│       └── PreviewPager.swift
└── Demo/MatisseDemo/                # 完整 Demo App
    └── MatisseDemoApp.swift
```

## 清理构建缓存

如果遇到奇怪的编译问题，可以清理缓存：

```bash
# 清理 Xcode DerivedData
rm -rf ~/Library/Developer/Xcode/DerivedData/MatisseDemo-*

# 清理 SPM 缓存
rm -rf .build
```
