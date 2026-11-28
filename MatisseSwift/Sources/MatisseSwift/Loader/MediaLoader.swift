// Copyright 2017 Zhihu Inc.
// Swift port for iOS (SwiftUI) - MatisseSwift

import Foundation
import Photos
import UIKit

public enum MediaLoader {

    // MARK: - Authorization

    public static func requestAuthorizationIfNeeded() async -> PHAuthorizationStatus {
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        if status == .notDetermined {
            return await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        }
        return status
    }

    // MARK: - Albums

    public static func loadAlbums(
        allowedMimeTypes: Set<MimeType> = .ofImage()
    ) async -> [Album] {
        let start = CFAbsoluteTimeGetCurrent()
        let result = await withCheckedContinuation { continuation in
            loadAlbumsSync(allowedMimeTypes: allowedMimeTypes) { albums in
                continuation.resume(returning: albums)
            }
        }
        print(String(format: "[MatissePerf] loadAlbums: %.0f ms, albums: %d, exact mime lookups so far: %d",
                     (CFAbsoluteTimeGetCurrent() - start) * 1000, result.count, MimeType.resourceLookups))
        return result
    }

    private static func loadAlbumsSync(
        allowedMimeTypes: Set<MimeType>,
        completion: @escaping ([Album]) -> Void
    ) {
        DispatchQueue.global(qos: .userInitiated).async {
            let options = makeAssetsOptions(allowedMimeTypes: allowedMimeTypes)
            let smartAlbums = PHAssetCollection.fetchAssetCollections(
                with: .smartAlbum, subtype: .any, options: nil
            )
            let userAlbums = PHAssetCollection.fetchAssetCollections(
                with: .album, subtype: .any, options: nil
            )

            var albums: [Album] = []

            // The mime filter is baked into the fetch options, so the result only
            // contains allowed assets: count/cover need no per-asset enumeration.
            let allResult = PHAsset.fetchAssets(with: options)
            if allResult.count > 0 {
                albums.append(Album.allAlbum(count: allResult.count, cover: allResult.firstObject))
            }

            func process(_ result: PHFetchResult<PHAssetCollection>) {
                result.enumerateObjects { collection, _, _ in
                    let assets = PHAsset.fetchAssets(in: collection, options: options)
                    if assets.count > 0 {
                        albums.append(Album(collection: collection, assets: assets))
                    }
                }
            }

            process(smartAlbums)
            process(userAlbums)

            DispatchQueue.main.async { completion(albums) }
        }
    }

    // MARK: - Assets for an Album

    public static func loadAssets(
        in album: Album?,
        allowedMimeTypes: Set<MimeType> = .ofImage()
    ) async -> [MediaItem] {
        let start = CFAbsoluteTimeGetCurrent()
        let items = await withCheckedContinuation { continuation in
            loadAssetsSync(in: album, allowedMimeTypes: allowedMimeTypes) { items in
                continuation.resume(returning: items)
            }
        }
        print(String(format: "[MatissePerf] loadAssets: %.0f ms, items: %d, exact mime lookups so far: %d",
                     (CFAbsoluteTimeGetCurrent() - start) * 1000, items.count, MimeType.resourceLookups))
        return items
    }

    private static func loadAssetsSync(
        in album: Album?,
        allowedMimeTypes: Set<MimeType>,
        completion: @escaping ([MediaItem]) -> Void
    ) {
        DispatchQueue.global(qos: .userInitiated).async {
            let options = makeAssetsOptions(allowedMimeTypes: allowedMimeTypes)
            let result: PHFetchResult<PHAsset>
            if let album = album, !album.isAll, let collection = album.collection {
                result = PHAsset.fetchAssets(in: collection, options: options)
            } else {
                result = PHAsset.fetchAssets(with: options)
            }

            // The fetch is already filtered by media type; MediaItem reads only
            // materialized PHAsset attributes (no PHAssetResource round trips).
            var items: [MediaItem] = []
            items.reserveCapacity(result.count)
            result.enumerateObjects { asset, _, _ in
                items.append(MediaItem(asset: asset))
            }
            DispatchQueue.main.async { completion(items) }
        }
    }

    // MARK: - Thumbnail / Preview loading

    @discardableResult
    public static func loadThumbnail(for item: MediaItem, targetSize: CGSize,
                                     completion: @escaping (UIImage?) -> Void) -> PHImageRequestID? {
        guard let asset = item.asset else {
            completion(nil)
            return nil
        }
        let manager = PHCachingImageManager.default()
        let options = PHImageRequestOptions()
        options.isNetworkAccessAllowed = true
        options.deliveryMode = .opportunistic
        options.resizeMode = .fast
        return manager.requestImage(
            for: asset,
            targetSize: CGSize(width: targetSize.width * UIScreen.main.scale,
                               height: targetSize.height * UIScreen.main.scale),
            contentMode: .aspectFill,
            options: options
        ) { image, _ in
            DispatchQueue.main.async { completion(image) }
        }
    }

    @discardableResult
    public static func loadPreview(for item: MediaItem,
                                   completion: @escaping (UIImage?) -> Void) -> PHImageRequestID? {
        guard let asset = item.asset else {
            completion(nil)
            return nil
        }
        let manager = PHCachingImageManager.default()
        let options = PHImageRequestOptions()
        options.isNetworkAccessAllowed = true
        options.deliveryMode = .highQualityFormat
        options.resizeMode = .none
        let screen = UIScreen.main.bounds.size
        return manager.requestImage(
            for: asset,
            targetSize: CGSize(width: screen.width * UIScreen.main.scale,
                               height: screen.height * UIScreen.main.scale),
            contentMode: .aspectFit,
            options: options
        ) { image, _ in
            DispatchQueue.main.async { completion(image) }
        }
    }

    public static func cancelRequest(_ id: PHImageRequestID?) {
        guard let id = id else { return }
        PHImageManager.default().cancelImageRequest(id)
    }

    /// Loads a GIF asset as an animated UIImage. PHImageManager renders only a
    /// single static frame, so the original GIF data is fetched instead and
    /// decoded frame-by-frame with ImageIO.
    @discardableResult
    public static func loadAnimatedGif(for item: MediaItem,
                                       completion: @escaping (UIImage?) -> Void) -> PHImageRequestID? {
        guard let asset = item.asset else {
            completion(nil)
            return nil
        }
        let options = PHImageRequestOptions()
        options.isNetworkAccessAllowed = true
        options.version = .original
        options.deliveryMode = .highQualityFormat
        return PHImageManager.default().requestImageDataAndOrientation(for: asset, options: options) { data, _, _, _ in
            let image = data.flatMap { animatedImage(fromGifData: $0) }
            DispatchQueue.main.async { completion(image) }
        }
    }

    /// Decodes every frame of GIF data into a `UIImage.animatedImage`.
    /// Frame delays are averaged across the total duration, which is close
    /// enough for preview purposes.
    private static func animatedImage(fromGifData data: Data) -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let count = CGImageSourceGetCount(source)
        guard count > 1 else { return UIImage(data: data) }  // single frame: show it statically

        var frames: [UIImage] = []
        var totalDuration: Double = 0
        for index in 0..<count {
            guard let cgImage = CGImageSourceCreateImageAtIndex(source, index, nil) else { continue }
            frames.append(UIImage(cgImage: cgImage))
            if let properties = CGImageSourceCopyPropertiesAtIndex(source, index, nil) as? [CFString: Any],
               let gif = properties[kCGImagePropertyGIFDictionary] as? [CFString: Any],
               let delay = gif[kCGImagePropertyGIFDelayTime] as? Double ?? gif[kCGImagePropertyGIFUnclampedDelayTime] as? Double {
                totalDuration += delay
            }
        }
        guard !frames.isEmpty else { return nil }
        let duration = totalDuration > 0 ? totalDuration : Double(frames.count) * 0.1
        return UIImage.animatedImage(with: frames, duration: duration)
    }

    // MARK: - Helpers

    private static func makeAssetsOptions(allowedMimeTypes: Set<MimeType> = .ofAll()) -> PHFetchOptions {
        let options = PHFetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        options.predicate = makeMediaTypePredicate(for: allowedMimeTypes)
        return options
    }

    /// Filtering at fetch level mirrors Android Matisse's `MEDIA_TYPE IN (...)`
    /// selection: the photo daemon returns only allowed assets, so no per-asset
    /// mime resolution (PHAssetResource) is ever needed while listing media.
    private static func makeMediaTypePredicate(for allowedMimeTypes: Set<MimeType>) -> NSPredicate {
        var mediaTypes = Set<PHAssetMediaType>()
        for mime in allowedMimeTypes {
            switch mime.kind {
            case .video: mediaTypes.insert(.video)
            case .image, .gif: mediaTypes.insert(.image)
            }
        }
        if mediaTypes.isEmpty {
            return NSPredicate(value: false)
        }
        return NSPredicate(format: "mediaType IN %@", mediaTypes.map { $0.rawValue })
    }
}

