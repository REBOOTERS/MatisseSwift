// Copyright 2017 Zhihu Inc.
// Swift port for iOS (SwiftUI) - MatisseSwift

import SwiftUI
import Photos

struct PreviewPager: View {
    let items: [MediaItem]
    @ObservedObject var selection: SelectionState
    let theme: MatisseTheme
    @Binding var isPresented: Bool
    @State private var currentIndex: Int = 0

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                TabView(selection: $currentIndex) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { idx, item in
                        PreviewItemView(item: item, theme: theme)
                            .tag(idx)
                            .frame(width: geo.size.width, height: geo.size.height)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .background(Color.black.ignoresSafeArea())
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Back") { isPresented = false }
                        .foregroundColor(.white)
                }
                ToolbarItem(placement: .principal) {
                    Text(titleText)
                        .foregroundColor(.white)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    let currentItem = items[safe: currentIndex]
                    Button(action: {
                        if let it = currentItem { selection.toggle(it) }
                    }) {
                        let number: Int? = selection.config.countable
                            ? (currentItem.flatMap { selection.index(of: $0) }.map { $0 + 1 })
                            : nil
                        CheckView(
                            selected: currentItem.map { selection.isSelected($0) } ?? false,
                            number: number,
                            countable: selection.config.countable,
                            theme: theme
                        )
                    }
                }
            }
            .toolbarBackground(Color.black.opacity(0.6), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .overlay(alignment: .bottom) {
                HStack {
                    Spacer()
                    Button(action: {
                        if let it = items[safe: currentIndex], selection.isSelected(it) {
                            // keep selection, commit
                        }
                        selection.commit()
                        isPresented = false
                    }) {
                        Text("Apply\(selection.count > 0 ? "(\(selection.count))" : "")")
                            .fontWeight(.semibold)
                            .foregroundColor(selection.count > 0 ? theme.applyText : theme.applyTextDisabled)
                    }
                    .disabled(selection.count == 0)
                    .padding(.trailing, 16)
                    .padding(.bottom, 16)
                }
            }
        }
    }

    private var titleText: String {
        guard items.indices.contains(currentIndex) else { return "" }
        return "\(currentIndex + 1) / \(items.count)"
    }
}

struct PreviewItemView: View {
    @ObservedObject var item: MediaItem
    let theme: MatisseTheme
    @State private var requestID: PHImageRequestID?
    @State private var gifImage: UIImage?

    var body: some View {
        ZStack {
            if item.isGif {
                if let gif = gifImage {
                    GifImageView(image: gif)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                }
            } else if let img = item.previewImage {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFit()
            } else {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
            }
        }
        .onAppear {
            // Grid cells refine lazily, so an item may not know it is a GIF
            // yet until this point.
            item.refineMimeTypeIfNeeded()
            if item.isGif {
                requestID = MediaLoader.loadAnimatedGif(for: item) { img in
                    gifImage = img
                }
            } else {
                requestID = MediaLoader.loadPreview(for: item) { img in
                    item.previewImage = img
                }
            }
        }
        .onDisappear {
            if let id = requestID { MediaLoader.cancelRequest(id); requestID = nil }
        }
    }
}

/// SwiftUI's `Image` renders a `UIImage.animatedImage` as a static frame, so
/// GIF previews need a UIImageView to actually play.
struct GifImageView: UIViewRepresentable {
    let image: UIImage

    func makeUIView(context: Context) -> UIImageView {
        let view = UIImageView()
        view.contentMode = .scaleAspectFit
        view.image = image
        view.backgroundColor = .clear
        return view
    }

    func updateUIView(_ uiView: UIImageView, context: Context) {
        if uiView.image !== image { uiView.image = image }
    }
}

extension Collection {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
