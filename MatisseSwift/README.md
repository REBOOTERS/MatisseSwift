# MatisseSwift

A native iOS port of the Android [Matisse](https://github.com/zhihu/Matisse) media picker, built entirely with **SwiftUI** and the **Photos** framework (iOS 16+).

MatisseSwift is a well-designed local image/video selector. You can:

- Use it in any SwiftUI view via `.sheet` / `.fullScreenCover`
- Select images (JPEG, PNG, GIF, HEIC, WEBP, BMP, TIFF) and videos (MP4, MOV, MPEG, 3GP, MKV, AVI)
- Apply built-in themes: **Zhihu** (light blue) and **Dracula** (dark)
- Set selection limits (total / per image / per video), countable badges, grid span count or expected cell size, thumbnail scale
- Show a full-screen preview pager
- Enable "Original" toggle with a max-size cap
- Add custom filters (e.g. `GifSizeFilter`, `MaxSizeFilter` or your own `MatisseFilter`)
- Optional built-in camera capture tile

## Requirements

- iOS 16.0+
- Swift 5.9+
- Xcode 15+

## Installation

### Swift Package Manager

Add this to your `Package.swift` dependencies:

```swift
.package(path: "../MatisseSwift") // or use your repo URL
```

And add `"MatisseSwift"` as a dependency of your target.

In Xcode: *File → Add Packages…* → add this repository URL.

## Info.plist keys

Add these keys to your app target's `Info.plist`:

- `NSPhotoLibraryUsageDescription` — needed for reading media
- `NSPhotoLibraryAddUsageDescription` — needed if you enable `.capture(true)`
- `NSCameraUsageDescription` / `NSMicrophoneUsageDescription` — needed for camera capture

## Usage

```swift
import SwiftUI
import MatisseSwift

struct ContentView: View {
    @State private var showPicker = false
    @State private var selected: [MediaItem] = []

    var body: some View {
        Button("Pick media") {
            Matisse.choose(.ofImage())              // or .ofVideo(), .ofGif(), .ofAll(), or any custom Set<MimeType>
                .countable(true)                    // show numbered badges
                .maxSelectable(9)                   // total cap
                .spanCount(3)                       // or .gridExpectedSize(120)
                .showPreview(true)                  // full-screen preview
                .originalable(true, maxSizeMB: 10)  // "Original" toggle
                .theme(.zhihu)                      // or .dracula
                .addFilter(GifSizeFilter(minWidth: 320, minHeight: 320,
                                         maxSizeInBytes: 5 * 1024 * 1024))
                .onCommit { items, original in
                    self.selected = items
                    // resolve URLs if you need the actual files
                    MediaItem.resolveURLs(for: items) { urls in
                        print(urls)
                    }
                }
                .onChanged { items in
                    print("Selection changed:", items.count)
                }
                .present(in: $showPicker)
            showPicker = true
        }
        .sheet(isPresented: $showPicker) {
            Matisse.presentedView().ignoresSafeArea()
        }
    }
}
```

### Available configuration methods

| Method | Description |
|---|---|
| `choose(_:exclusive:)` | Restrict selectable MIME types; `exclusive: true` disallows mixing images & videos |
| `countable(_:)` | Show numbered selection badges (default `false`) |
| `maxSelectable(_:)` / `maxImageSelectable(_:)` / `maxVideoSelectable(_:)` | Set limits |
| `spanCount(_:)` / `gridExpectedSize(_:)` | Control grid layout |
| `thumbnailScale(_:)` | Thumbnail quality vs size trade-off (0.1–1.0) |
| `showPreview(_:)` | Enable full-screen preview pager (default `true`) |
| `originalable(_:maxSizeMB:)` | Enable "Original" toggle and max size |
| `capture(_:)` | Show a camera tile in the first grid cell |
| `theme(_:)` | `.zhihu` (light) or `.dracula` (dark), or pass a custom `MatisseTheme` |
| `addFilter(_:)` | Append a `MatisseFilter` that can reject items |
| `onCommit(_:)` / `onCancel(_:)` / `onChanged(_:)` | Callbacks |

### MimeType sets

- `MimeType.ofImage()` — still images
- `MimeType.ofVideo()` — videos
- `MimeType.ofGif()` — animated GIFs only
- `MimeType.ofAll()` — every supported type
- Custom: e.g. `[MimeType.jpeg, .png, .heic]`

### Custom filters

Conform to `MatisseFilter`:

```swift
struct LandscapeFilter: MatisseFilter {
    func filter(item: MediaItem) -> FilterResult {
        item.pixelWidth > item.pixelHeight ? .passed : .failed(reason: "Portrait not allowed")
    }
}
```

## Project structure

```
MatisseSwift/
├── Package.swift
├── Sources/MatisseSwift/
│   ├── Matisse.swift                      # Entry point, fluent builder, URL helpers
│   ├── Models/
│   │   ├── MimeType.swift
│   │   ├── MediaItem.swift
│   │   ├── Album.swift
│   │   └── MatisseConfiguration.swift
│   ├── Loader/MediaLoader.swift           # Photos.framework queries & image requests
│   ├── State/SelectionState.swift         # Observable selection + validation
│   ├── Theme/MatisseTheme.swift           # Zhihu & Dracula palettes
│   ├── Filters/MatisseFilter.swift        # Built-in filters + protocol
│   └── Views/
│       ├── MatissePicker.swift            # Container screen + camera sheet
│       ├── TopToolbar.swift
│       ├── BottomToolbar.swift
│       ├── AlbumDropdown.swift
│       ├── MediaGrid.swift
│       ├── MediaGridCell.swift
│       ├── CheckView.swift
│       └── PreviewPager.swift
└── Demo/MatisseDemo/MatisseDemoApp.swift  # Minimal demo app
```

## License

Apache License 2.0 — same as the original Android Matisse by Zhihu Inc.

## Demo app

A minimal runnable demo app ships under MatisseSwift/Demo/MatisseDemo.xcodeproj. It links MatisseSwift as a **local Swift Package reference** pointing one level up (to MatisseSwift/Package.swift).

Open it in Xcode:

`
open MatisseSwift/Demo/MatisseDemo.xcodeproj
`

Then select the MatisseDemo scheme and run on an iOS 17+ simulator or device. The demo has a toggle to switch between the Zhihu (light) and Dracula (dark) themes and displays the selected thumbnails on the main screen.

The demo source lives in Demo/MatisseDemo/MatisseDemoApp.swift and shows the full fluent API.

