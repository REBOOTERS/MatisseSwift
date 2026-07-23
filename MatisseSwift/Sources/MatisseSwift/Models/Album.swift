// Copyright 2017 Zhihu Inc.
// Swift port for iOS (SwiftUI) - MatisseSwift

import Foundation
import Photos
import SwiftUI

/// Represents a photo album backed by a PHAssetCollection.
public final class Album: Identifiable, ObservableObject, Equatable {
    public static let allId = "ALL_MEDIA"
    public static let allName = "All Media"

    public let id: String
    public let collection: PHAssetCollection?
    public let title: String
    public let count: Int
    @Published public var coverImage: UIImage?
    public let coverAsset: PHAsset?

    public var isAll: Bool { id == Album.allId }

    public static func allAlbum(count: Int, cover: PHAsset?) -> Album {
        Album(id: Album.allId, collection: nil, title: Album.allName,
              count: count, coverAsset: cover)
    }

    public init(collection: PHAssetCollection, assets: PHFetchResult<PHAsset>) {
        self.id = collection.localIdentifier
        self.collection = collection
        self.title = collection.localizedTitle ?? ""
        self.count = assets.count
        self.coverAsset = assets.firstObject
    }

    private init(id: String, collection: PHAssetCollection?, title: String, count: Int, coverAsset: PHAsset?) {
        self.id = id
        self.collection = collection
        self.title = title
        self.count = count
        self.coverAsset = coverAsset
    }

    public static func == (lhs: Album, rhs: Album) -> Bool {
        lhs.id == rhs.id
    }
}
