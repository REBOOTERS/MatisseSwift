// Copyright 2017 Zhihu Inc.
// Swift port for iOS (SwiftUI) - MatisseSwift

import SwiftUI

struct BottomToolbar: View {
    @ObservedObject var selection: SelectionState
    let theme: MatisseTheme
    var onPreview: () -> Void
    var onApply: () -> Void

    var body: some View {
        HStack {
            Button(selection.count > 0 ? "Preview" : "Preview") {
                onPreview()
            }
            .disabled(selection.count == 0 || !selection.config.showPreview)
            .foregroundColor(selection.count > 0 && selection.config.showPreview
                             ? theme.previewText : theme.previewTextDisabled)

            if selection.config.originalable {
                Spacer()
                Button(action: {
                    selection.originalEnabled.toggle()
                    selection.onOriginalToggled?(selection.originalEnabled)
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: selection.originalEnabled ? "largecircle.fill.circle" : "circle")
                            .foregroundColor(selection.originalEnabled ? theme.primary : theme.checkOriginalRadioDisabled)
                        Text("Original")
                            .foregroundColor(theme.previewText)
                    }
                }
                .buttonStyle(.plain)
                Spacer()
            } else {
                Spacer()
            }

            Button(action: onApply) {
                Text(applyLabel)
                    .fontWeight(.semibold)
            }
            .disabled(selection.count == 0)
            .foregroundColor(selection.count > 0 ? theme.applyText : theme.applyTextDisabled)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(theme.toolbarBackground.ignoresSafeArea(edges: .bottom))
        .overlay(Rectangle().frame(height: 0.5).foregroundColor(Color.black.opacity(0.1)),
                 alignment: .top)
    }

    private var applyLabel: String {
        if selection.count == 0 { return "Apply" }
        return "Apply(\(selection.count))"
    }
}
