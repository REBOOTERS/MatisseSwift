<p align="center">
  <img src="image/banner.png" width="80%" alt="Matisse" />
</p>

<h1 align="center">MatisseSwift</h1>

<p align="center">
  <strong>知乎著名 Android 图片选择器 Matisse 的现代原生 SwiftUI 移植版</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/iOS-16.0+-007AFF.svg?style=flat-square&logo=apple&logoColor=white" alt="iOS 16.0+" />
  <img src="https://img.shields.io/badge/Swift-5.9+-FA7343.svg?style=flat-square&logo=swift&logoColor=white" alt="Swift 5.9+" />
  <img src="https://img.shields.io/badge/SwiftUI-原生-00D1AA.svg?style=flat-square&logo=swift&logoColor=white" alt="SwiftUI Native" />
  <img src="https://img.shields.io/badge/SPM-支持-3E863D.svg?style=flat-square&logo=swift&logoColor=white" alt="SPM Compatible" />
  <img src="https://img.shields.io/badge/许可证-Apache--2.0-E784AC.svg?style=flat-square" alt="License Apache 2.0" />
  <img src="https://img.shields.io/badge/依赖-零-8E44AD.svg?style=flat-square" alt="Zero Dependencies" />
</p>

<p align="center">
  <a href="./README.md">English</a> | <strong>简体中文</strong>
</p>

---

## ✨ 项目简介

**MatisseSwift** 将知乎开源的著名 Android 图片/视频选择器 [Matisse](https://github.com/zhihu/Matisse) 优雅带到 iOS 平台 —— **100% 纯 SwiftUI 原生实现**，基于最新的 **Photos 框架**，**零第三方依赖**。

基于 iOS 16+ 构建，它不仅完美还原了 Android 版本多年来深受开发者喜爱的流畅体验，更充分结合了 Swift 的类型安全和 SwiftUI 声明式编程的优势，为 iOS 开发者提供原生级别的出色体验。

```swift
Matisse.choose(.ofImage())
    .countable(true)                // 显示数字序号
    .maxSelectable(9)               // 最多选择 9 张
    .theme(.zhihu)                  // 知乎浅色主题
    .spanCount(3)                   // 每行 3 列
    .showPreview(true)              // 开启全屏预览
    .originalable(true, maxSizeMB: 10) // 原图开关，最大限制 10MB
    .addFilter(GifSizeFilter(minWidth: 320, minHeight: 320, maxSizeInBytes: 5 * .M))
    .onCommit { items, isOriginal in
        self.selectedMedia = items
    }
    .present(in: $showPicker)
```

---

## 🚀 核心特性

| 分类 | 功能特性 |
|------|----------|
| 📱 **纯 SwiftUI 原生** | 完全基于 SwiftUI 构建，无 UIKit 包装，专为现代 iOS 设计 |
| 🖼️ **完整媒体支持** | 图片: JPEG, PNG, GIF, HEIC, HEIF, WebP, BMP, TIFF<br>视频: MP4, MOV, MPEG, 3GP, MKV, AVI |
| 🎨 **精美内置主题** | 内置 **知乎蓝** (浅色) & **德古拉** (深色) 双主题；支持完全自定义 `MatisseTheme` |
| 🔢 **智能选择限制** | 总数量 / 图片单独限制 / 视频单独限制，支持数字序号徽章、媒体类型互斥模式 |
| 🔍 **全屏预览** | 内置全屏滑动预览，无需额外配置 |
| 📐 **灵活网格布局** | 支持固定列数或动态计算单元格大小，可调节缩略图缩放比例 |
| 📸 **拍摄支持** | 可选在第一个格子显示相机入口，直接调用系统相机拍摄 |
| 🏞️ **原图模式** | 提供"原图"开关，可配置最大文件大小限制 |
| 🔌 **可扩展过滤器** | 内置 `GifSizeFilter` / `MaxSizeFilter`；遵循 `MatisseFilter` 协议即可实现自定义过滤规则 |
| 🪶 **零依赖** | 无任何第三方库，仅使用 Apple 原生 SDK: Photos, SwiftUI, AVFoundation |

---

## 📸 效果预览

| 知乎主题 (浅色) | 德古拉主题 (深色) | 全屏预览 |
|:-----------------:|:------------------:|:--------:|
| ![](image/screenshot_zhihu.png) | ![](image/screenshot_dracula.png) | ![](image/screenshot_preview.png) |

---

## ⚙️ 系统要求

| 平台 | 最低版本 |
|------|----------|
| iOS | **16.0+** |
| Xcode | **15.0+** |
| Swift | **5.9+** |

---

## 📦 安装方式

### Swift Package Manager

在 `Package.swift` 中添加依赖：

```swift
dependencies: [
    .package(url: "https://github.com/your-username/Matisse.git", branch: "master")
],
targets: [
    .target(
        name: "YourApp",
        dependencies: ["MatisseSwift"]
    )
]
```

**Xcode 中安装：**  
打开 `File → Add Packages...` → 粘贴仓库 URL → 添加到你的 target。

---

## 🚦 权限配置

在 App 的 `Info.plist` 中添加以下键值：

```xml
<!-- 必填: 读取相册照片/视频 -->
<key>NSPhotoLibraryUsageDescription</key>
<string>选择照片和视频用于分享</string>

<!-- 开启 .capture(true) 时需要: -->
<key>NSPhotoLibraryAddUsageDescription</key>
<string>保存拍摄的照片到相册</string>
<key>NSCameraUsageDescription</key>
<string>拍摄照片和视频</string>
<key>NSMicrophoneUsageDescription</key>
<string>录制视频音频</string>
```

---

## 🎯 使用示例

### 基础用法

```swift
import SwiftUI
import MatisseSwift

struct ContentView: View {
    @State private var showPicker = false
    @State private var selected: [MediaItem] = []

    var body: some View {
        Button("选择图片") {
            Matisse.choose(.ofImage())
                .countable(true)
                .maxSelectable(9)
                .theme(.zhihu)
                .onCommit { items, original in
                    self.selected = items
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

### 获取文件 URL

选择完成后，异步解析获取实际文件路径：

```swift
MediaItem.resolveURLs(for: selectedItems) { urls in
    for url in urls.compactMap({ $0 }) {
        print("文件路径: \(url)")
    }
}
```

---

## ⚙️ 完整配置列表

链式 Builder API 支持所有以下选项：

| 方法 | 默认值 | 说明 |
|------|--------|------|
| `.choose(_:exclusive:)` | `.ofImage()` | 选择允许的 MIME 类型；`exclusive: true` 禁止图片和视频混选 |
| `.countable(_:)` | `false` | 显示数字序号徽章 (1, 2, 3...) |
| `.maxSelectable(_:)` | `9` | 最大选择总数 |
| `.maxImageSelectable(_:)` | `0` (无限制) | 图片单独选择上限 |
| `.maxVideoSelectable(_:)` | `0` (无限制) | 视频单独选择上限 |
| `.spanCount(_:)` | `3` | 网格列数 |
| `.gridExpectedSize(_:)` | — | 不指定列数，根据期望的单元格大小自动计算列数 |
| `.thumbnailScale(_:)` | `0.85` | 缩略图质量缩放 (0.1 - 1.0)，越小加载越快 |
| `.showPreview(_:)` | `true` | 允许点击进入全屏预览 |
| `.originalable(_:maxSizeMB:)` | `false` | 显示"原图"开关，可指定最大文件大小限制 |
| `.capture(_:)` | `false` | 在第一个格子显示相机拍摄入口 |
| `.theme(_:)` | `.zhihu` | 选择 `.zhihu` (浅色), `.dracula` (深色)，或传入自定义 `MatisseTheme` |
| `.addFilter(_:)` | — | 添加自定义 `MatisseFilter` 对项目进行校验 |
| `.onCommit(_:)` | — | 用户确认选择后回调: `([MediaItem], Bool) -> Void` |
| `.onCancel(_:)` | — | 用户取消选择回调 |
| `.onChanged(_:)` | — | 每次选择变化回调: `([MediaItem]) -> Void` |

---

## 🎭 MIME 类型预设

使用这些便捷构造器快速过滤类型：

```swift
.choose(.ofImage())   // 所有静态图片
.choose(.ofVideo())   // 所有视频格式
.choose(.ofGif())     // 仅 GIF 动图
.choose(.ofAll())     // 支持的所有媒体类型
.choose([.jpeg, .png, .heic]) // 自定义类型子集
```

---

## 🔧 自定义过滤器

遵循 `MatisseFilter` 协议即可创建自己的校验规则：

```swift
struct OnlyLandscapeFilter: MatisseFilter {
    func filter(item: MediaItem) -> FilterResult {
        if item.pixelWidth > item.pixelHeight {
            return .passed
        } else {
            return .failed(reason: "仅允许横版照片")
        }
    }
}

// 使用方式：
.addFilter(OnlyLandscapeFilter())
```

内置过滤器：
- `GifSizeFilter(minWidth:minHeight:maxSizeInBytes:)` - GIF 尺寸/大小过滤
- `MaxSizeFilter(maxSizeMB:)` - 最大文件大小过滤

---

## 🏗️ 架构设计

MatisseSwift 采用清晰的单向数据流架构：

```
┌─────────────────────────────────────────────────────────┐
│                    Matisse (入口)                       │
│               链式 Builder，全局命名空间                │
└───────────────────────────┬─────────────────────────────┘
                            │
┌───────────────────────────▼─────────────────────────────┐
│               MatisseConfiguration                      │
│        会话内不可变配置值 + 主题样式                     │
└───────────────────────────┬─────────────────────────────┘
                            │
┌───────────────────────────▼─────────────────────────────┐
│                 SelectionState                          │
│ ObservableObject: 选中项、校验逻辑、回调分发            │
└───────────────────────────┬─────────────────────────────┘
                            │
        ┌───────────────────┼───────────────────┐
        ▼                   ▼                   ▼
┌──────────────┐  ┌──────────────────┐  ┌──────────────┐
│  MediaLoader │  │     视图层       │  │   过滤器     │
│ Photos API   │  │ SwiftUI 层级     │  │ 校验规则     │
│ 查询 + 缓存  │  │ 网格/工具栏/预览 │  │              │
└──────────────┘  └──────────────────┘  └──────────────┘
```

- **`MediaLoader`**: 轻量封装 `PHCachingImageManager`，高性能缩略图/预览缓存
- **`SelectionState`**: 单一数据源，处理选择切换、数量限制、过滤器校验
- **视图层**: 小巧可组合的 SwiftUI 组件，无视图控制器
- **`MatisseTheme`**: 调色板完全公开，轻松实现自定义外观

---

## 🧪 运行 Demo

`MatisseSwift/Demo/` 目录下包含完整可运行的演示 App：

```bash
open MatisseSwift/Demo/MatisseDemo.xcodeproj
```

选择 iOS 16+ 模拟器，点击运行 (⌘R)。Demo 包含：
- 知乎浅色/德古拉深色主题切换
- 完整网格 + 预览流程演示
- 主屏幕显示已选中缩略图

---

## 📂 项目结构

```
MatisseSwift/
├── Package.swift                    # SPM 包描述
├── Sources/MatisseSwift/
│   ├── Matisse.swift                # 入口类、Builder API、URL 解析工具
│   ├── Models/
│   │   ├── MimeType.swift           # 媒体类型定义 + 预设集合
│   │   ├── MediaItem.swift          # PHAsset 包装，遵循 Identifiable
│   │   ├── Album.swift              # 相册模型抽象
│   │   └── MatisseConfiguration.swift  # 所有配置参数
│   ├── Loader/MediaLoader.swift     # Photos.framework 查询 + 图片请求
│   ├── State/SelectionState.swift   # 可观察选择状态 + 校验逻辑
│   ├── Theme/MatisseTheme.swift     # 主题配色定义
│   ├── Filters/MatisseFilter.swift  # 过滤器协议 + 内置实现
│   └── Views/
│       ├── MatissePicker.swift      # 主容器视图 + 相机 sheet
│       ├── TopToolbar.swift         # 取消/相册选择下拉
│       ├── BottomToolbar.swift      # 预览/原图/确认按钮
│       ├── AlbumDropdown.swift      # 相册选择菜单
│       ├── MediaGrid.swift          # LazyVGrid 容器
│       ├── MediaGridCell.swift      # 单元格 + 选择勾选
│       ├── CheckView.swift          # 选择徽章（支持数字）
│       └── PreviewPager.swift       # 全屏预览分页
└── Demo/MatisseDemo/                # Demo 应用
```

---

## 📜 开源许可

    Copyright 2017 Zhihu Inc.
    Swift 移植版: Copyright 2026

    Licensed under the Apache License, Version 2.0 (the "License");
    you may not use this file except in compliance with the License.
    You may obtain a copy of the License at

       http://www.apache.org/licenses/LICENSE-2.0

    Unless required by applicable law or agreed to in writing, software
    distributed under the License is distributed on an "AS IS" BASIS,
    WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
    See the License for the specific language governing permissions and
    limitations under the License.

---

## 🙏 致谢

本库是基于知乎开源的 Android 版 [Matisse](https://github.com/zhihu/Matisse) 使用 Swift/SwiftUI 重新实现的 iOS 版本。API 设计和用户体验模式均经过适配忠实地还原到 iOS 平台。

Android 版设计灵感来源于 [Laevatein](https://github.com/nohana/Laevatein)。

<p align="center">
  用 ❤️ 和 SwiftUI 打造
</p>
