// Copyright 2017 Zhihu Inc.
// Swift port for iOS (SwiftUI) - MatisseSwift

import SwiftUI
import Photos

struct AlbumRow: View {
    @ObservedObject var album: Album
    let theme: MatisseTheme
    let isSelected: Bool
    let rowHeight: CGFloat = 72

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                if let cover = album.coverImage {
                    Image(uiImage: cover)
                        .resizable()
                        .scaledToFill()
                } else {
                    Rectangle().fill(theme.albumThumbnailPlaceholder)
                }
            }
            .frame(width: 56, height: 56)
            .clipped()
            .cornerRadius(4)

            VStack(alignment: .leading, spacing: 4) {
                Text(album.title)
                    .font(.system(size: 16))
                    .foregroundColor(theme.albumTitleText)
                Text("\(album.count)")
                    .font(.system(size: 12))
                    .foregroundColor(theme.albumCountText)
            }
            Spacer()
            if isSelected {
                Image(systemName: "checkmark")
                    .foregroundColor(theme.primary)
                    .font(.system(size: 14, weight: .bold))
            }
        }
        .padding(.horizontal, 16)
        .frame(height: rowHeight)
        .contentShape(Rectangle())
        .onAppear { loadCover() }
    }

    private func loadCover() {
        guard album.coverImage == nil else { return }
        guard let asset = album.coverAsset else { return }
        let dummy = MediaItem(asset: asset)
        MediaLoader.loadThumbnail(for: dummy, targetSize: CGSize(width: 112, height: 112)) { img in
            album.coverImage = img
        }
    }
}

struct AlbumDropdown: View {
    let albums: [Album]
    @Binding var selected: Album?
    let theme: MatisseTheme
    @Binding var isPresented: Bool

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(albums) { album in
                        AlbumRow(album: album,
                                 theme: theme,
                                 isSelected: selected?.id == album.id)
                            .onTapGesture {
                                selected = album
                                isPresented = false
                            }
                        Divider().overlay(theme.albumTitleText.opacity(0.08))
                    }
                }
            }
        }
        .background(theme.albumPopupBackground)
        .cornerRadius(8)
        .shadow(color: Color.black.opacity(0.15), radius: 10, x: 0, y: 5)
    }
}
