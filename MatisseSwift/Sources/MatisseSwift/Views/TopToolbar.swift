// Copyright 2017 Zhihu Inc.
// Swift port for iOS (SwiftUI) - MatisseSwift

import SwiftUI

struct TopToolbar: View {
    let albumTitle: String
    let theme: MatisseTheme
    @Binding var albumsOpen: Bool
    var onCancel: () -> Void

    var body: some View {
        HStack {
            Button("Cancel", action: onCancel)
                .foregroundColor(theme.previewText)
            Spacer()
            Button(action: { albumsOpen.toggle() }) {
                HStack(spacing: 4) {
                    Text(albumTitle)
                        .fontWeight(.semibold)
                        .foregroundColor(theme.albumTitleText)
                        .lineLimit(1)
                    Image(systemName: albumsOpen ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(theme.albumTitleText)
                }
            }
            .buttonStyle(.plain)
            Spacer()
            // Balance layout
            Text("Cancel").opacity(0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(theme.toolbarBackground.ignoresSafeArea(edges: .top))
        .overlay(Rectangle().frame(height: 0.5).foregroundColor(Color.black.opacity(0.1)),
                 alignment: .bottom)
    }
}
