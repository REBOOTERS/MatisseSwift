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
        await withCheckedContinuation { continuation in
            loadAlbumsSync(allowedMimeTypes: allowedMimeTypes) { albums in
                continuation.resume(returning: albums)
            }
        }
    }

    private static func loadAlbumsSync(
        allowedMimeTypes: Set<MimeType>,
        completion: @escaping ([Album]) -> Void
    ) {
        DispatchQueue.global(qos: .userInitiated).async {
            let smartAlbums = PHAssetCollection.fetchAssetCollections(
                with: .smartAlbum, subtype: .any, options: nil
            )
            let userAlbums = PHAssetCollection.fetchAssetCollections(
                with: .album, subtype: .any, options: nil
            )

            var albums: [Album] = []
            let options = makeAssetsOptions()

            // Build "All Media" album first
            let allResult = PHAsset.fetchAssets(with: options)
            var allCover: PHAsset?
            var allCount = 0
            allResult.enumerateObjects { asset, _, stop in
                if shouldInclude(asset: asset, allowedMimeTypes: allowedMimeTypes) {
                    if allCover == nil { allCover = asset }
                    allCount += 1
                }
            }
            if allCount > 0 {
                albums.append(Album.allAlbum(count: allCount, cover: allCover))
            }

            func process(_ result: PHFetchResult<PHAssetCollection>) {
                result.enumerateObjects { collection, _, _ in
                    let assets = PHAsset.fetchAssets(in: collection, options: options)
                    var hasAny = false
                    assets.enumerateObjects { asset, _, _ in
                        if shouldInclude(asset: asset, allowedMimeTypes: allowedMimeTypes) {
                            hasAny = true
                        }
                    }
                    if hasAny {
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
        await withCheckedContinuation { continuation in
            loadAssetsSync(in: album, allowedMimeTypes: allowedMimeTypes) { items in
                continuation.resume(returning: items)
            }
        }
    }

    private static func loadAssetsSync(
        in album: Album?,
        allowedMimeTypes: Set<MimeType>,
        completion: @escaping ([MediaItem]) -> Void
    ) {
        DispatchQueue.global(qos: .userInitiated).async {
            let result: PHFetchResult<PHAsset>
            if let album = album, !album.isAll, let collection = album.collection {
                result = PHAsset.fetchAssets(in: collection, options: makeAssetsOptions())
            } else {
                result = PHAsset.fetchAssets(with: makeAssetsOptions())
            }

            var items: [MediaItem] = []
            result.enumerateObjects { asset, _, _ in
                if shouldInclude(asset: asset, allowedMimeTypes: allowedMimeTypes) {
                    items.append(MediaItem(asset: asset))
                }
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

    // MARK: - Helpers

    private static func makeAssetsOptions() -> PHFetchOptions {
        let options = PHFetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        return options
    }

    private static func shouldInclude(asset: PHAsset, allowedMimeTypes: Set<MimeType>) -> Bool {
        guard let mime = MimeType.from(asset: asset) else { return false }
        return allowedMimeTypes.contains(mime)
    }
}

