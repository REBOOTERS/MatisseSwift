// Copyright 2017 Zhihu Inc.
// Swift port for iOS (SwiftUI) - MatisseSwift

import SwiftUI
import Photos

struct CheckView: View {
    let selected: Bool
    let number: Int?
    let countable: Bool
    let theme: MatisseTheme

    var body: some View {
        ZStack {
            Circle()
                .strokeBorder(theme.checkCircleBorder, lineWidth: 1.5)
                .background(Circle().fill(selected ? theme.checkCircleBackground : Color.black.opacity(0.2)))
                .frame(width: 24, height: 24)
            if selected {
                if countable, let n = number {
                    Text("\(n)")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                } else {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                }
            }
        }
    }
}
