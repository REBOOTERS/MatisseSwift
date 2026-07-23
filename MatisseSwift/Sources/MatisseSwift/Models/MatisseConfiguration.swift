// Copyright 2017 Zhihu Inc.
// Swift port for iOS (SwiftUI) - MatisseSwift

import Foundation
import CoreGraphics

/// Fluent configuration builder mirroring Android SelectionCreator.
public final class MatisseConfiguration {
    public var mimeTypes: Set<MimeType> = .ofImage()
    public var mediaTypeExclusive: Bool = true
    public var countable: Bool = false
    public var maxSelectable: Int = 9
    public var maxImageSelectable: Int = 0
    public var maxVideoSelectable: Int = 0
    public var spanCount: Int = 3
    public var gridExpectedSize: CGFloat = 0
    public var thumbnailScale: CGFloat = 0.85
    public var showPreview: Bool = true
    public var originalable: Bool = false
    public var originalMaxSize: Int = .max
    public var captureEnabled: Bool = false
    public var theme: MatisseTheme = .zhihu
    public var filters: [MatisseFilter] = []

    public init() {}

    @discardableResult
    public func choose(_ types: Set<MimeType>, exclusive: Bool = true) -> Self {
        self.mimeTypes = types
        self.mediaTypeExclusive = exclusive
        return self
    }

    @discardableResult
    public func countable(_ value: Bool) -> Self {
        self.countable = value
        return self
    }

    @discardableResult
    public func maxSelectable(_ count: Int) -> Self {
        self.maxSelectable = count
        return self
    }

    @discardableResult
    public func maxImageSelectable(_ count: Int) -> Self {
        self.maxImageSelectable = count
        return self
    }

    @discardableResult
    public func maxVideoSelectable(_ count: Int) -> Self {
        self.maxVideoSelectable = count
        return self
    }

    @discardableResult
    public func spanCount(_ count: Int) -> Self {
        self.spanCount = max(1, count)
        return self
    }

    @discardableResult
    public func gridExpectedSize(_ size: CGFloat) -> Self {
        self.gridExpectedSize = size
        return self
    }

    @discardableResult
    public func thumbnailScale(_ scale: CGFloat) -> Self {
        self.thumbnailScale = min(1.0, max(0.1, scale))
        return self
    }

    @discardableResult
    public func showPreview(_ value: Bool) -> Self {
        self.showPreview = value
        return self
    }

    @discardableResult
    public func originalable(_ value: Bool, maxSize: Int = .max) -> Self {
        self.originalable = value
        self.originalMaxSize = maxSize
        return self
    }

    @discardableResult
    public func capture(_ enabled: Bool) -> Self {
        self.captureEnabled = enabled
        return self
    }

    @discardableResult
    public func theme(_ theme: MatisseTheme) -> Self {
        self.theme = theme
        return self
    }

    @discardableResult
    public func addFilter(_ filter: MatisseFilter) -> Self {
        self.filters.append(filter)
        return self
    }

    public func singleSelectionMode() -> Bool {
        !countable && maxSelectable == 1
    }

    func maxSelectable(for item: MediaItem) -> Int {
        if item.isImage, maxImageSelectable > 0 { return maxImageSelectable }
        if item.isVideo, maxVideoSelectable > 0 { return maxVideoSelectable }
        return maxSelectable
    }
}
