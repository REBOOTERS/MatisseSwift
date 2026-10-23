// Copyright 2017 Zhihu Inc.
// Swift port for iOS (SwiftUI) - MatisseSwift

import Foundation
import Photos
import SwiftUI

/// Represents a single selectable media item in the grid, wrapping a PHAsset.
public final class MediaItem: Identifiable, Hashable, ObservableObject {
    public static let captureId = "MATISSE_CAPTURE"

    public let id: String
    public let asset: PHAsset?
    /// Approximate mime type, later refined to the exact one (e.g. GIF) for
    /// cells that become visible — see `refineMimeTypeIfNeeded()`.
    @Published public var mimeType: MimeType?
    public let isCapture: Bool
    public let duration: TimeInterval
    public let fileSize: Int64
    public let pixelWidth: Int
    public let pixelHeight: Int
    public let creationDate: Date?

    /// Lazily requested thumbnail used by grid cells.
    @Published public var thumbnail: UIImage?
    /// Lazily requested preview image.
    @Published public var previewImage: UIImage?

    public static var capture: MediaItem {
        MediaItem(
            id: MediaItem.captureId,
            asset: nil,
            mimeType: nil,
            isCapture: true,
            duration: 0,
            fileSize: 0,
            pixelWidth: 0,
            pixelHeight: 0,
            creationDate: nil
        )
    }

    public init(asset: PHAsset) {
        self.id = asset.localIdentifier
        self.asset = asset
        self.isCapture = false
        self.duration = asset.duration
        self.pixelWidth = asset.pixelWidth
        self.pixelHeight = asset.pixelHeight
        self.creationDate = asset.creationDate
        self.fileSize = 0
        self.mimeType = MimeType.approximate(for: asset.mediaType)
    }

    private init(id: String, asset: PHAsset?, mimeType: MimeType?, isCapture: Bool,
                 duration: TimeInterval, fileSize: Int64, pixelWidth: Int, pixelHeight: Int,
                 creationDate: Date?) {
        self.id = id
        self.asset = asset
        self.mimeType = mimeType
        self.isCapture = isCapture
        self.duration = duration
        self.fileSize = fileSize
        self.pixelWidth = pixelWidth
        self.pixelHeight = pixelHeight
        self.creationDate = creationDate
    }

    public var isImage: Bool {
        mimeType?.kind == .image || mimeType?.kind == .gif
    }

    public var isVideo: Bool {
        mimeType?.kind == .video
    }

    public var isGif: Bool {
        mimeType?.kind == .gif
    }

    public var durationText: String? {
        guard isVideo, duration > 0 else { return nil }
        let total = Int(duration)
        let minutes = total / 60
        let seconds = total % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    private var mimeRefined = false

    /// Upgrades the approximate mime type to the exact one (image → gif/png/…)
    /// by resolving `PHAssetResource` once. That resolution is a synchronous
    /// photo-daemon round trip, so this must only be called for items whose
    /// grid cell actually became visible — never during bulk listing.
    public func refineMimeTypeIfNeeded() {
        guard !mimeRefined, let asset else { return }
        mimeRefined = true
        guard let refined = MimeType.from(asset: asset), refined != mimeType else { return }
        mimeType = refined
    }

    public static func == (lhs: MediaItem, rhs: MediaItem) -> Bool {
        lhs.id == rhs.id
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
