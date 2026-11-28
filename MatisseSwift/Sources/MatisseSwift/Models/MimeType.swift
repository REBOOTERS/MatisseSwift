// Copyright 2017 Zhihu Inc.
// Swift port for iOS (SwiftUI) - MatisseSwift
// Licensed under the Apache License, Version 2.0

import Foundation
import Photos

/// Enumeration of supported media MIME types, mirroring Android Matisse's MimeType.
public enum MediaKind: Hashable {
    case image
    case video
    case gif
}

public enum MimeType: String, CaseIterable, Hashable {
    // images
    case jpeg = "image/jpeg"
    case png  = "image/png"
    case gif  = "image/gif"
    case bmp  = "image/bmp"
    case webp = "image/webp"
    case heic = "image/heic"
    case heif = "image/heif"
    case tiff = "image/tiff"

    // videos
    case mpeg      = "video/mpeg"
    case mp4       = "video/mp4"
    case quicktime = "video/quicktime"
    case _3gpp     = "video/3gpp"
    case _3gpp2    = "video/3gpp2"
    case mkv       = "video/x-matroska"
    case avi       = "video/x-msvideo"

    public static let imageSet: Set<MimeType> = [.jpeg, .png, .gif, .bmp, .webp, .heic, .heif, .tiff]
    public static let videoSet: Set<MimeType> = [.mpeg, .mp4, .quicktime, ._3gpp, ._3gpp2, .mkv, .avi]
    public static let gifSet: Set<MimeType>   = [.gif]
    public static let all: Set<MimeType>      = Set(MimeType.allCases)

    public static func ofImage() -> Set<MimeType> { imageSet }
    public static func ofVideo() -> Set<MimeType> { videoSet }
    public static func ofGif()   -> Set<MimeType> { gifSet }
    public static func ofAll()   -> Set<MimeType> { all }

    public var kind: MediaKind {
        switch self {
        case .gif: return .gif
        case .mpeg, .mp4, .quicktime, ._3gpp, ._3gpp2, .mkv, .avi: return .video
        default: return .image
        }
    }

    /// Counts how many times the exact per-asset resolution ran — each call is
    /// a synchronous photo-daemon round trip, so this number should stay near
    /// zero during bulk listing and grow only with on-screen cells.
    public static var resourceLookups = 0

    public static func from(asset: PHAsset) -> MimeType? {
        resourceLookups += 1
        let resources = PHAssetResource.assetResources(for: asset)
        if let first = resources.first {
            let ext = (first.originalFilename as NSString).pathExtension.lowercased()
            return MimeType.fromExtension(ext)
        }
        switch asset.mediaType {
        case .image: return .jpeg
        case .video: return .mp4
        default: return nil
        }
    }

    /// Cheap classification from `PHAsset.mediaType` alone — reads only the
    /// materialized attributes carried by the fetch result, so it is safe to
    /// call for every asset while listing media. The exact image subtype
    /// (notably GIF) is resolved later per visible cell via
    /// `MediaItem.refineMimeTypeIfNeeded()`, which pays one photo-daemon
    /// round trip (`PHAssetResource.assetResources(for:)`) — affordable for
    /// dozens of on-screen cells, ruinous for tens of thousands of assets.
    public static func approximate(for mediaType: PHAssetMediaType) -> MimeType? {
        switch mediaType {
        case .image: return .jpeg
        case .video: return .mp4
        default: return nil
        }
    }

    public static func fromExtension(_ ext: String) -> MimeType? {
        switch ext.lowercased() {
        case "jpg", "jpeg": return .jpeg
        case "png":  return .png
        case "gif":  return .gif
        case "bmp":  return .bmp
        case "webp": return .webp
        case "heic": return .heic
        case "heif": return .heif
        case "tif", "tiff": return .tiff
        case "mpg", "mpeg": return .mpeg
        case "mp4", "m4v":  return .mp4
        case "mov": return .quicktime
        case "3gp", "3gpp": return ._3gpp
        case "3g2", "3gpp2": return ._3gpp2
        case "mkv": return .mkv
        case "avi": return .avi
        default: return nil
        }
    }
}

/// Convenience extensions so you can write `.ofImage()` instead of `MimeType.ofImage()`
public extension Set where Element == MimeType {
    static func ofImage() -> Set<MimeType> { MimeType.imageSet }
    static func ofVideo() -> Set<MimeType> { MimeType.videoSet }
    static func ofGif()   -> Set<MimeType> { MimeType.gifSet }
    static func ofAll()   -> Set<MimeType> { MimeType.all }
}
