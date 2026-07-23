// Copyright 2017 Zhihu Inc.
// Swift port for iOS (SwiftUI) - MatisseSwift

import SwiftUI
import Photos

public final class SelectionState: ObservableObject {
    @Published public private(set) var items: [MediaItem] = []
    @Published public var originalEnabled: Bool = false
    public let config: MatisseConfiguration

    /// Called when selection changes.
    public var onChanged: (([MediaItem]) -> Void)?
    /// Called when user toggles original.
    public var onOriginalToggled: ((Bool) -> Void)?
    /// Called when user taps Apply / Done.
    public var onCommit: (([MediaItem], Bool) -> Void)?
    /// Called when user cancels.
    public var onCancel: (() -> Void)?

    /// Temporary toast message surfaced to the UI (e.g. over-limit errors).
    @Published public var toastMessage: String?

    public init(config: MatisseConfiguration = .init()) {
        self.config = config
    }

    // MARK: - Queries

    public var count: Int { items.count }

    public func contains(_ item: MediaItem) -> Bool {
        items.contains(item)
    }

    public func index(of item: MediaItem) -> Int? {
        items.firstIndex(of: item)
    }

    public func isSelected(_ item: MediaItem) -> Bool {
        contains(item)
    }

    // MARK: - Mutations

    @discardableResult
    public func toggle(_ item: MediaItem) -> Bool {
        if let idx = items.firstIndex(of: item) {
            items.remove(at: idx)
            onChanged?(items)
            return false
        } else {
            // Run filters
            for f in config.filters {
                if case let .failed(reason) = f.filter(item: item) {
                    toastMessage = reason
                    return false
                }
            }
            // Enforce limits
            if items.count >= config.maxSelectable(for: item) {
                toastMessage = "You can only select up to \(config.maxSelectable(for: item)) media files"
                return false
            }
            // Enforce media-type exclusivity
            if config.mediaTypeExclusive, let existing = items.first {
                let newIsImage = item.isImage
                let oldIsImage = existing.isImage
                if newIsImage != oldIsImage {
                    toastMessage = "Can't select images and videos at the same time"
                    return false
                }
            }
            items.append(item)
            onChanged?(items)
            return true
        }
    }

    public func clear() {
        items.removeAll()
    }

    public func commit() {
        onCommit?(items, originalEnabled)
    }

    public func cancel() {
        onCancel?()
    }
}
