// Copyright 2017 Zhihu Inc.
// Swift port for iOS (SwiftUI) - MatisseSwift

import SwiftUI
import Photos

struct MediaGrid: View {
    let items: [MediaItem]
    @ObservedObject var selection: SelectionState
    let theme: MatisseTheme
    let showCapture: Bool
    var onCapture: () -> Void
    var onPreview: (MediaItem) -> Void

    @State private var itemSize: CGSize = .init(width: 100, height: 100)

    private let spacing: CGFloat = 2

    var body: some View {
        GeometryReader { geo in
            let columns = computeColumns(width: geo.size.width)
            let gridWidth = geo.size.width - CGFloat(columns - 1) * spacing
            let cellSize = gridWidth / CGFloat(columns)

            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(cellSize), spacing: spacing),
                                         count: columns),
                          spacing: spacing) {
                    if showCapture {
                        CaptureGridCell(theme: theme,
                                        itemSize: CGSize(width: cellSize, height: cellSize),
                                        onTap: onCapture)
                    }
                    ForEach(items) { item in
                        MediaGridCell(item: item,
                                      selection: selection,
                                      theme: theme,
                                      itemSize: CGSize(width: cellSize, height: cellSize),
                                      onPreview: { onPreview(item) })
                    }
                }
                .padding(spacing)
            }
            .onAppear { itemSize = CGSize(width: cellSize, height: cellSize) }
        }
    }

    private func computeColumns(width: CGFloat) -> Int {
        let cfg = selection.config
        if cfg.gridExpectedSize > 0 {
            return max(1, Int(width / cfg.gridExpectedSize))
        }
        return max(1, cfg.spanCount)
    }
}
