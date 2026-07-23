// Copyright 2017 Zhihu Inc.
// Swift port for iOS (SwiftUI) - MatisseSwift

import SwiftUI
import Photos

/// Entry point for the Matisse image/video picker, mirroring the Android API.
///
/// Usage:
/// ```swift
/// @State var showPicker = false
/// @State var selected: [MediaItem] = []
///
/// Button("Pick") {
///     Matisse.choose(.ofImage())
///         .maxSelectable(9)
///         .countable(true)
///         .theme(.zhihu)
///         .onCommit { items, original in self.selected = items }
///         .present(in: $showPicker)
/// }
/// .sheet(isPresented: $showPicker) {
///     Matisse.presentedView()
/// }
/// ```
public final class MatisseBuilder {
    public let config: MatisseConfiguration
    public fileprivate(set) var onCommitHandler: (([MediaItem], Bool) -> Void)?
    public fileprivate(set) var onCancelHandler: (() -> Void)?
    public fileprivate(set) var onChangeHandler: (([MediaItem]) -> Void)?
    public fileprivate(set) var onOriginalHandler: ((Bool) -> Void)?

    init(config: MatisseConfiguration) { self.config = config }

    @discardableResult
    public func countable(_ v: Bool = true) -> Self { config.countable = v; return self }

    @discardableResult
    public func maxSelectable(_ n: Int) -> Self { config.maxSelectable = n; return self }

    @discardableResult
    public func maxImageSelectable(_ n: Int) -> Self { config.maxImageSelectable = n; return self }

    @discardableResult
    public func maxVideoSelectable(_ n: Int) -> Self { config.maxVideoSelectable = n; return self }

    @discardableResult
    public func spanCount(_ n: Int) -> Self { config.spanCount(n); return self }

    @discardableResult
    public func gridExpectedSize(_ s: CGFloat) -> Self { config.gridExpectedSize(s); return self }

    @discardableResult
    public func thumbnailScale(_ s: CGFloat) -> Self { config.thumbnailScale(s); return self }

    @discardableResult
    public func showPreview(_ v: Bool) -> Self { config.showPreview = v; return self }

    @discardableResult
    public func originalable(_ v: Bool = true, maxSizeMB: Int = .max) -> Self {
        config.originalable(v, maxSize: maxSizeMB == .max ? .max : maxSizeMB * 1024 * 1024)
        return self
    }

    @discardableResult
    public func capture(_ v: Bool = true) -> Self { config.capture(v); return self }

    @discardableResult
    public func theme(_ t: MatisseTheme) -> Self { config.theme = t; return self }

    @discardableResult
    public func addFilter(_ f: MatisseFilter) -> Self { config.filters.append(f); return self }

    @discardableResult
    public func mediaTypeExclusive(_ v: Bool) -> Self { config.mediaTypeExclusive = v; return self }

    @discardableResult
    public func onCommit(_ handler: @escaping ([MediaItem], Bool) -> Void) -> Self {
        onCommitHandler = handler; return self
    }

    @discardableResult
    public func onCancel(_ handler: @escaping () -> Void) -> Self {
        onCancelHandler = handler; return self
    }

    @discardableResult
    public func onChanged(_ handler: @escaping ([MediaItem]) -> Void) -> Self {
        onChangeHandler = handler; return self
    }

    @discardableResult
    public func onOriginal(_ handler: @escaping (Bool) -> Void) -> Self {
        onOriginalHandler = handler; return self
    }

    /// Builds a SelectionState wired with the configured callbacks.
    public func build() -> SelectionState {
        let state = SelectionState(config: config)
        state.onCommit = onCommitHandler
        state.onCancel = onCancelHandler
        state.onChanged = onChangeHandler
        state.onOriginalToggled = onOriginalHandler
        return state
    }

    /// Convenience: builds the state and assigns it to `Matisse.sharedState` so
    /// that `Matisse.presentedView()` can render it. Use with `.sheet`/`.fullScreenCover`.
    public func present(in binding: Binding<Bool>) -> Self {
        Matisse.sharedState = build()
        return self
    }
}

/// Global namespace matching the Android `Matisse` entry class.
public enum Matisse {
    /// The most-recently-built selection state used by `presentedView()`.
    public static var sharedState: SelectionState?

    /// Start the picker for the given MIME types (the fluent entry).
    public static func choose(_ types: Set<MimeType>, exclusive: Bool = true) -> MatisseBuilder {
        let cfg = MatisseConfiguration()
        cfg.choose(types, exclusive: exclusive)
        return MatisseBuilder(config: cfg)
    }

    /// SwiftUI view to present via sheet / fullScreenCover after calling `present(in:)`.
    @ViewBuilder
    public static func presentedView() -> some View {
        if let state = sharedState {
            NavigationStack {
                MatissePicker(selection: state)
                    .navigationBarHidden(true)
            }
        }
    }
}

// MARK: - Convenience: PHAsset access

public extension MediaItem {
    /// Obtain the underlying PHAsset identifiers for the selected items.
    static func identifiers(from items: [MediaItem]) -> [String] {
        items.compactMap { $0.asset?.localIdentifier }
    }

    /// Obtain URLs asynchronously for selected items (calls completion on main queue).
    static func resolveURLs(for items: [MediaItem],
                            completion: @escaping ([URL?]) -> Void) {
        let manager = PHImageManager.default()
        var results: [URL?] = Array(repeating: nil, count: items.count)
        let group = DispatchGroup()
        for (idx, item) in items.enumerated() {
            guard let asset = item.asset else { continue }
            group.enter()
            let options = PHVideoRequestOptions()
            let isVideo = item.isVideo
            if isVideo {
                options.isNetworkAccessAllowed = true
                manager.requestAVAsset(forVideo: asset, options: options) { av, _, _ in
                    if let urlAsset = av as? AVURLAsset {
                        results[idx] = urlAsset.url
                    }
                    group.leave()
                }
            } else {
                let resources = PHAssetResource.assetResources(for: asset)
                if let first = resources.first {
                    let filename = first.originalFilename
                    let tmp = FileManager.default.temporaryDirectory
                        .appendingPathComponent(UUID().uuidString)
                        .appendingPathComponent(filename)
                    try? FileManager.default.createDirectory(at: tmp.deletingLastPathComponent(),
                                                             withIntermediateDirectories: true)
                    let opts = PHAssetResourceRequestOptions()
                    opts.isNetworkAccessAllowed = true
                    PHAssetResourceManager.default().writeData(for: first, toFile: tmp, options: opts) { err in
                        if err == nil { results[idx] = tmp }
                        group.leave()
                    }
                } else { group.leave() }
            }
        }
        group.notify(queue: .main) { completion(results) }
    }
}

