// Copyright 2017 Zhihu Inc.
// Swift port for iOS (SwiftUI) - MatisseSwift

import SwiftUI
import Photos

struct MediaGridCell: View {
    @ObservedObject var item: MediaItem
    @ObservedObject var selection: SelectionState
    let theme: MatisseTheme
    let itemSize: CGSize
    var onPreview: () -> Void

    @State private var requestID: PHImageRequestID?

    var body: some View {
        ZStack(alignment: .topTrailing) {
            ZStack {
                if let img = item.thumbnail {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                } else {
                    Rectangle().fill(theme.itemPlaceholder)
                }
            }
            .frame(width: itemSize.width, height: itemSize.height)
            .clipped()
            .contentShape(Rectangle())
            .onTapGesture { onPreview() }
            .onAppear { loadThumb() }
            .onDisappear { cancelLoad() }

            if item.isVideo, let text = item.durationText {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        HStack(spacing: 2) {
                            Image(systemName: "video.fill")
                                .font(.system(size: 10))
                            Text(text).font(.system(size: 11))
                        }
                        .foregroundColor(.white)
                        .padding(EdgeInsets(top: 2, leading: 4, bottom: 2, trailing: 4))
                    }
                }
            }

            if item.isGif {
                VStack {
                    Spacer()
                    HStack {
                        Text("GIF")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                            .padding(EdgeInsets(top: 2, leading: 5, bottom: 2, trailing: 5))
                            .background(Color.black.opacity(0.5))
                            .cornerRadius(3)
                        Spacer()
                    }
                }
            }

            VStack {
                HStack {
                    Spacer()
                    Button(action: { handleTap() }) {
                        let number: Int? = selection.config.countable
                            ? (selection.index(of: item).map { $0 + 1 })
                            : nil
                        CheckView(
                            selected: selection.isSelected(item),
                            number: number,
                            countable: selection.config.countable,
                            theme: theme
                        )
                        .padding(6)
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            }
        }
        .frame(width: itemSize.width, height: itemSize.height)
    }

    private func loadThumb() {
        item.refineMimeTypeIfNeeded()
        guard !item.isCapture, item.thumbnail == nil else { return }
        requestID = MediaLoader.loadThumbnail(for: item, targetSize: itemSize) { img in
            item.thumbnail = img
        }
    }

    private func cancelLoad() {
        MediaLoader.cancelRequest(requestID)
        requestID = nil
    }

    private func handleTap() {
        guard !item.isCapture else { return }
        selection.toggle(item)
    }
}

struct CaptureGridCell: View {
    let theme: MatisseTheme
    let itemSize: CGSize
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack {
                Rectangle().fill(theme.itemPlaceholder)
                VStack(spacing: 4) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 28))
                        .foregroundColor(theme.captureColor)
                    Text("Camera")
                        .font(.caption)
                        .foregroundColor(theme.captureColor)
                }
            }
            .frame(width: itemSize.width, height: itemSize.height)
        }
        .buttonStyle(.plain)
    }
}
