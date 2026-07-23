// MatisseDemoApp.swift
// Minimal iOS demo for MatisseSwift (SwiftUI)
import SwiftUI
import MatisseSwift

@main
struct MatisseDemoApp: App {
    var body: some Scene {
        WindowGroup {
            DemoView()
        }
    }
}

struct DemoView: View {
    @State private var showPicker = false
    @State private var selected: [MediaItem] = []
    @State private var useDarkTheme = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text("MatisseSwift Demo").font(.largeTitle).bold()
                Text("Selected: \(selected.count) media").foregroundColor(.secondary)
                Toggle("Use Dracula (dark) theme", isOn: $useDarkTheme)
                    .padding(.horizontal)
                Button(action: openPicker) {
                    Text("Pick media")
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding(.horizontal)

                ScrollView {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3)) {
                        ForEach(selected) { item in
                            ZStack {
                                if let thumb = item.thumbnail {
                                    Image(uiImage: thumb).resizable().scaledToFill()
                                } else {
                                    Color.gray.opacity(0.2)
                                }
                            }
                            .frame(height: 100).clipped().cornerRadius(6)
                        }
                    }
                    .padding()
                }
                Spacer()
            }
            .navigationTitle("MatisseSwift")
            .navigationBarTitleDisplayMode(.inline)
        }
        .sheet(isPresented: $showPicker) {
            Matisse.presentedView()
                .ignoresSafeArea()
        }
    }

    private func openPicker() {
        Matisse.choose(.ofImage())
            .countable(true)
            .maxSelectable(9)
            .spanCount(3)
            .showPreview(true)
            .originalable(true)
            .theme(useDarkTheme ? .dracula : .zhihu)
            .addFilter(GifSizeFilter(minWidth: 320, minHeight: 320, maxSizeInBytes: 5 * 1024 * 1024))
            .onCommit { items, original in
                self.selected = items
            }
            .present(in: $showPicker)
        showPicker = true
    }
}
