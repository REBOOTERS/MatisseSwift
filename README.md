<p align="center">
  <img src="image/banner.png" width="80%" alt="Matisse" />
</p>

<h1 align="center">MatisseSwift</h1>

<p align="center">
  <strong>A modern, native SwiftUI port of the acclaimed Android Matisse media picker</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/iOS-16.0+-007AFF.svg?style=flat-square&logo=apple&logoColor=white" alt="iOS 16.0+" />
  <img src="https://img.shields.io/badge/Swift-5.9+-FA7343.svg?style=flat-square&logo=swift&logoColor=white" alt="Swift 5.9+" />
  <img src="https://img.shields.io/badge/SwiftUI-Ready-00D1AA.svg?style=flat-square&logo=swift&logoColor=white" alt="SwiftUI" />
  <img src="https://img.shields.io/badge/SPM-Compatible-3E863D.svg?style=flat-square&logo=swift&logoColor=white" alt="SPM Compatible" />
  <img src="https://img.shields.io/badge/License-Apache--2.0-E784AC.svg?style=flat-square" alt="License Apache 2.0" />
  <img src="https://img.shields.io/badge/Dependencies-Zero-8E44AD.svg?style=flat-square" alt="Zero Dependencies" />
</p>

<p align="center">
  <strong>English</strong> | <a href="./README.zh-CN.md">简体中文</a>
</p>

---

## ✨ Overview

**MatisseSwift** brings the elegance and power of Zhihu's [Matisse](https://github.com/zhihu/Matisse) image/video selector to iOS — reimagined *natively* in **100% SwiftUI** using the modern **Photos framework**, with *zero third-party dependencies*.

Built for iOS 16+, it delivers the same polished experience Android developers have loved for years, but crafted with Swift's type-safety and SwiftUI's declarative nature at its core.

```swift
Matisse.choose(.ofImage())
    .countable(true)
    .maxSelectable(9)
    .theme(.zhihu)
    .spanCount(3)
    .showPreview(true)
    .originalable(true, maxSizeMB: 10)
    .addFilter(GifSizeFilter(minWidth: 320, minHeight: 320, maxSizeInBytes: 5 * .M))
    .onCommit { items, isOriginal in
        self.selectedMedia = items
    }
    .present(in: $showPicker)
```

---

## 🚀 Key Features

| Category | Features |
|----------|----------|
| 📱 **Native SwiftUI** | Entirely SwiftUI views — no UIKit wrappers, designed for modern iOS |
| 🖼️ **Media Support** | Images: JPEG, PNG, GIF, HEIC, HEIF, WebP, BMP, TIFF<br>Videos: MP4, MOV, MPEG, 3GP, MKV, AVI |
| 🎨 **Beautiful Themes** | Built-in **Zhihu** (light blue) & **Dracula** (dark) themes; fully customizable `MatisseTheme` |
| 🔢 **Smart Selection** | Total / per-image / per-video limits, numbered badges, type-exclusive mode |
| 🔍 **Full Preview** | Built-in full-screen pager preview — no additional configuration needed |
| 📐 **Flexible Grid** | Configure fixed span count *or* dynamic expected cell size; adjustable thumbnail scale |
| 📸 **Camera Support** | Optional capture tile in first grid cell (uses system camera) |
| 🏞️ **Original Quality** | "Original" toggle with configurable max-size cap for high-resolution selections |
| 🔌 **Extensible Filters** | Built-in `GifSizeFilter` / `MaxSizeFilter`; easily conform to `MatisseFilter` for custom rules |
| 🪶 **Zero Dependencies** | No external libraries — uses only Photos, SwiftUI, and AVFoundation from Apple's SDKs |

---

## 📸 Screenshots

| Zhihu Theme (Light) | Dracula Theme (Dark) | Preview Pager |
|:-------------------:|:--------------------:|:-------------:|
| ![](image/screenshot_zhihu.png) | ![](image/screenshot_dracula.png) | ![](image/screenshot_preview.png) |

---

## ⚙️ Requirements

| Platform | Minimum Version |
|----------|-----------------|
| iOS | **16.0+** |
| Xcode | **15.0+** |
| Swift | **5.9+** |

---

## 📦 Installation

### Swift Package Manager

Add MatisseSwift to your `Package.swift`:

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

**Or in Xcode:**  
`File → Add Packages...` → paste the repository URL → add to your target.

---

## 🚦 Permissions

Add these keys to your app's `Info.plist`:

```xml
<!-- Required: For reading photos/videos from library -->
<key>NSPhotoLibraryUsageDescription</key>
<string>Select photos and videos to share</string>

<!-- Required only if you enable .capture(true): -->
<key>NSPhotoLibraryAddUsageDescription</key>
<string>Save captured photos to your library</string>
<key>NSCameraUsageDescription</key>
<string>Take photos and videos</string>
<key>NSMicrophoneUsageDescription</key>
<string>Record audio for videos</string>
```

---

## 🎯 Usage

### Basic Implementation

```swift
import SwiftUI
import MatisseSwift

struct ContentView: View {
    @State private var showPicker = false
    @State private var selected: [MediaItem] = []

    var body: some View {
        Button("Select Media") {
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

### Resolving File URLs

After selection, obtain actual file URLs asynchronously:

```swift
MediaItem.resolveURLs(for: selectedItems) { urls in
    for url in urls.compactMap({ $0 }) {
        print("File URL: \(url)")
    }
}
```

---

## ⚙️ Configuration Reference

The fluent builder API supports all these options:

| Method | Default | Description |
|--------|---------|-------------|
| `.choose(_:exclusive:)` | `.ofImage()` | Restrict allowed MIME types; `exclusive: true` prevents mixing images & videos |
| `.countable(_:)` | `false` | Show numbered selection badges (1, 2, 3...) |
| `.maxSelectable(_:)` | `9` | Maximum total selectable items |
| `.maxImageSelectable(_:)` | `0` (unlimited) | Separate limit for images |
| `.maxVideoSelectable(_:)` | `0` (unlimited) | Separate limit for videos |
| `.spanCount(_:)` | `3` | Number of columns in the grid |
| `.gridExpectedSize(_:)` | — | Instead of spanCount, specify approximate cell size |
| `.thumbnailScale(_:)` | `0.85` | Thumbnail quality (0.1 - 1.0) — smaller = faster, lower quality |
| `.showPreview(_:)` | `true` | Enable tap-to-fullscreen-preview pager |
| `.originalable(_:maxSizeMB:)` | `false` | Show "Original" toggle; optionally cap maximum file size |
| `.capture(_:)` | `false` | Show camera tile as first grid cell |
| `.theme(_:)` | `.zhihu` | Choose `.zhihu` (light), `.dracula` (dark), or custom `MatisseTheme` |
| `.addFilter(_:)` | — | Append a custom `MatisseFilter` to validate items |
| `.onCommit(_:)` | — | Called when user confirms selection: `([MediaItem], Bool) -> Void` |
| `.onCancel(_:)` | — | Called when user cancels |
| `.onChanged(_:)` | — | Called on every selection change: `([MediaItem]) -> Void` |

---

## 🎭 MIME Type Presets

Use these convenience set constructors for common filtering:

```swift
.choose(.ofImage())   // All still images
.choose(.ofVideo())   // All video formats
.choose(.ofGif())     // Animated GIFs only
.choose(.ofAll())     // Every supported media type
.choose([.jpeg, .png, .heic]) // Custom subset
```

---

## 🔧 Custom Filters

Create your own validation rules by conforming to `MatisseFilter`:

```swift
struct LandscapeOnlyFilter: MatisseFilter {
    func filter(item: MediaItem) -> FilterResult {
        if item.pixelWidth > item.pixelHeight {
            return .passed
        } else {
            return .failed(reason: "Only landscape photos allowed")
        }
    }
}

// Use it:
.addFilter(LandscapeOnlyFilter())
```

Built-in filters included:
- `GifSizeFilter(minWidth:minHeight:maxSizeInBytes:)`
- `MaxSizeFilter(maxSizeMB:)`

---

## 🏗️ Architecture

MatisseSwift follows a clean, unidirectional data-flow architecture:

```
┌─────────────────────────────────────────────────────────┐
│                    Matisse (Entry)                      │
│            Fluent builder, global namespace             │
└───────────────────────────┬─────────────────────────────┘
                            │
┌───────────────────────────▼─────────────────────────────┐
│               MatisseConfiguration                      │
│   Immutable (during session) config values + theme      │
└───────────────────────────┬─────────────────────────────┘
                            │
┌───────────────────────────▼─────────────────────────────┐
│                 SelectionState                          │
│ ObservableObject: selected items, validation, callbacks │
└───────────────────────────┬─────────────────────────────┘
                            │
        ┌───────────────────┼───────────────────┐
        ▼                   ▼                   ▼
┌──────────────┐  ┌──────────────────┐  ┌──────────────┐
│  MediaLoader │  │     Views        │  │   Filters    │
│  Photos API  │  │  SwiftUI hierarchy│  │  Validation  │
│  Queries     │  │  Grid, Toolbar,  │  │  Rules       │
│  Image Req   │  │  Pager, Cells    │  │              │
└──────────────┘  └──────────────────┘  └──────────────┘
```

- **`MediaLoader`**: Thin wrapper around `PHCachingImageManager` for performant thumbnail/preview caching
- **`SelectionState`**: Single source of truth — handles toggle, limit enforcement, filter validation
- **Views**: Small, composable SwiftUI components — no view controllers
- **`MatisseTheme`**: Color palette is fully public — design your own appearance

---

## 🧪 Try the Demo

A complete runnable demo is included in `MatisseSwift/Demo/`:

```bash
open MatisseSwift/Demo/MatisseDemo.xcodeproj
```

Select an iOS 16+ simulator and hit Run (⌘R). The demo includes:
- Theme toggle between Zhihu (light) and Dracula (dark)
- Full grid + preview flow
- Selected thumbnails displayed on main screen

---

## 📂 Project Structure

```
MatisseSwift/
├── Package.swift                    # SPM package manifest
├── Sources/MatisseSwift/
│   ├── Matisse.swift                # Entry point, builder, URL resolution helpers
│   ├── Models/
│   │   ├── MimeType.swift           # Media type definitions + presets
│   │   ├── MediaItem.swift          # PHAsset wrapper, Identifiable
│   │   ├── Album.swift              # Album model abstraction
│   │   └── MatisseConfiguration.swift  # All configuration parameters
│   ├── Loader/MediaLoader.swift     # Photos.framework queries + image requests
│   ├── State/SelectionState.swift   # Observable selection state + validation
│   ├── Theme/MatisseTheme.swift     # Zhihu/Dracula palettes + theming protocol
│   ├── Filters/MatisseFilter.swift  # Filter protocol + built-in implementations
│   └── Views/
│       ├── MatissePicker.swift      # Container view, camera sheet
│       ├── TopToolbar.swift         # Cancel / album dropdown
│       ├── BottomToolbar.swift      # Preview / Original / Apply
│       ├── AlbumDropdown.swift      # Album selector menu
│       ├── MediaGrid.swift          # LazyVGrid container
│       ├── MediaGridCell.swift      # Individual cell + checkmark
│       ├── CheckView.swift          # Selection badge (with number)
│       └── PreviewPager.swift       # Full-screen preview pager
└── Demo/MatisseDemo/                # Demo app
```

---

## 📜 License

    Copyright 2017 Zhihu Inc.
    Swift port: Copyright 2026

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

## 🙏 Acknowledgements

This library is a Swift/SwiftUI re-implementation of the original Android [Matisse](https://github.com/zhihu/Matisse) by Zhihu Inc. API design and UX patterns are faithfully adapted for iOS, with permission.

Inspired by [Laevatein](https://github.com/nohana/Laevatein) for the original Android concept.

<p align="center">
  Made with ❤️ using SwiftUI
</p>
