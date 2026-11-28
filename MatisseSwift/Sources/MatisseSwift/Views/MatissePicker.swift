// Copyright 2017 Zhihu Inc.
// Swift port for iOS (SwiftUI) - MatisseSwift

import SwiftUI
import Photos
import AVFoundation

struct ToastView: View {
    let message: String
    var body: some View {
        Text(message)
            .font(.system(size: 14))
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.black.opacity(0.75))
            .cornerRadius(8)
            .padding(.bottom, 100)
    }
}

public struct MatissePicker: View {
    @ObservedObject public var selection: SelectionState
    @Environment(\.dismiss) private var dismiss

    @State private var albums: [Album] = []
    @State private var selectedAlbum: Album?
    @State private var mediaItems: [MediaItem] = []
    @State private var albumsOpen = false
    @State private var previewSelected = false
    @State private var previewItem: MediaItem?
    @State private var permissionDenied = false
    @State private var showingCamera = false
    @State private var toastTimer: Timer?

    public init(selection: SelectionState) {
        self.selection = selection
    }

    public var body: some View {
        ZStack(alignment: .top) {
            theme.pageBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                TopToolbar(
                    albumTitle: selectedAlbum?.title ?? "All Media",
                    theme: theme,
                    albumsOpen: $albumsOpen,
                    onCancel: { selection.cancel(); dismiss() }
                )

                ZStack(alignment: .top) {
                    MediaGrid(
                        items: mediaItems,
                        selection: selection,
                        theme: theme,
                        showCapture: selection.config.captureEnabled,
                        onCapture: { showingCamera = true },
                        onPreview: { previewItem = $0 }
                    )
                    if albumsOpen {
                        AlbumDropdown(albums: albums,
                                      selected: $selectedAlbum,
                                      theme: theme,
                                      isPresented: $albumsOpen)
                            .frame(maxHeight: 360)
                            .transition(.move(edge: .top).combined(with: .opacity))
                            .zIndex(2)
                    }
                }
                .frame(maxHeight: .infinity)
                // Single-item preview: tapping a grid cell opens just that item;
                // the check button inside still toggles the selection.
                .sheet(item: $previewItem) { item in
                    PreviewPager(
                        items: [item],
                        selection: selection,
                        theme: theme,
                        isPresented: Binding(
                            get: { previewItem != nil },
                            set: { if !$0 { previewItem = nil } }
                        )
                    )
                }

                BottomToolbar(
                    selection: selection,
                    theme: theme,
                    onPreview: { previewSelected = true },
                    onApply: { selection.commit(); dismiss() }
                )
            }

            if let msg = selection.toastMessage {
                VStack {
                    Spacer()
                    ToastView(message: msg)
                }
                .transition(.opacity)
                .zIndex(3)
            }
        }
        .preferredColorScheme(colorScheme)
        .task { await loadAlbums() }
        .onChange(of: selectedAlbum) { _ in Task { await reloadAssets() } }
        .onChange(of: selection.toastMessage) { msg in
            if msg != nil {
                toastTimer?.invalidate()
                toastTimer = Timer.scheduledTimer(withTimeInterval: 1.8, repeats: false) { _ in
                    DispatchQueue.main.async { selection.toastMessage = nil }
                }
            }
        }
        .sheet(isPresented: $previewSelected) {
            let items = selection.items
            if !items.isEmpty {
                PreviewPager(items: items, selection: selection, theme: theme, isPresented: $previewSelected)
            }
        }
        .fullScreenCover(isPresented: $showingCamera) {
            CameraPicker(isShown: $showingCamera)
        }
        .overlay {
            if permissionDenied {
                VStack(spacing: 8) {
                    Text("No media yet").font(.headline).foregroundColor(theme.albumTitleText)
                    Text("Please grant Photos access in Settings")
                        .font(.footnote)
                        .foregroundColor(theme.albumCountText)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(theme.pageBackground)
            }
        }
    }

    private var theme: MatisseTheme { selection.config.theme }

    private var colorScheme: ColorScheme? {
        if theme == .zhihu { return .light }
        if theme == .dracula { return .dark }
        return nil
    }

    private func loadAlbums() async {
        let status = await MediaLoader.requestAuthorizationIfNeeded()
        if status != .authorized && status != .limited {
            permissionDenied = true
            return
        }
        let result = await MediaLoader.loadAlbums(
            allowedMimeTypes: selection.config.mimeTypes
        )
        await MainActor.run {
            albums = result
            selectedAlbum = result.first(where: { $0.isAll }) ?? result.first
        }
    }

    private func reloadAssets() async {
        let items = await MediaLoader.loadAssets(
            in: selectedAlbum,
            allowedMimeTypes: selection.config.mimeTypes
        )
        await MainActor.run { mediaItems = items }
    }
}

// MARK: - Camera Picker wrapper

struct CameraPicker: UIViewControllerRepresentable {
    @Binding var isShown: Bool

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.mediaTypes = ["public.image", "public.movie"]
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(isShown: $isShown) }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        @Binding var isShown: Bool
        init(isShown: Binding<Bool>) { _isShown = isShown }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { isShown = false }
        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            // Camera-captured media is saved to the Photos library by the system;
            // consumers can reload after dismissing.
            isShown = false
        }
    }
}


