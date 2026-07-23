// Copyright 2017 Zhihu Inc.
// Swift port for iOS (SwiftUI) - MatisseSwift

import Foundation

/// Result of a filter check.
public enum FilterResult: Equatable {
    case passed
    case failed(reason: String)
}

/// Protocol for custom media filters (e.g. size limits).
public protocol MatisseFilter {
    func filter(item: MediaItem) -> FilterResult
}

/// Built-in GIF / image size filter (like the sample GifSizeFilter).
public struct GifSizeFilter: MatisseFilter {
    public let minWidth: Int
    public let minHeight: Int
    public let maxSizeInBytes: Int64

    public init(minWidth: Int = 320, minHeight: Int = 320, maxSizeInBytes: Int64 = 5 * 1024 * 1024) {
        self.minWidth = minWidth
        self.minHeight = minHeight
        self.maxSizeInBytes = maxSizeInBytes
    }

    public func filter(item: MediaItem) -> FilterResult {
        guard item.isGif else { return .passed }
        if item.pixelWidth < minWidth || item.pixelHeight < minHeight {
            return .failed(reason: "Under quality")
        }
        if item.fileSize > maxSizeInBytes {
            return .failed(reason: "Over quality")
        }
        return .passed
    }
}

/// Max-file-size filter for any media type.
public struct MaxSizeFilter: MatisseFilter {
    public let maxSizeInBytes: Int64

    public init(maxSizeInBytes: Int64) {
        self.maxSizeInBytes = maxSizeInBytes
    }

    public func filter(item: MediaItem) -> FilterResult {
        if item.fileSize > maxSizeInBytes {
            return .failed(reason: "Over quality")
        }
        return .passed
    }
}
