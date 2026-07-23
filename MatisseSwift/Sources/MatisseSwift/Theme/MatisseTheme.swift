// Copyright 2017 Zhihu Inc.
// Swift port for iOS (SwiftUI) - MatisseSwift

import SwiftUI

/// Built-in theme identifiers. `.zhihu` matches the light-blue Zhihu style;
/// `.dracula` matches the dark Dracula style.
public enum MatisseBuiltinTheme {
    case zhihu
    case dracula
}

/// Full theme color palette matching Android color resources.
public struct MatisseTheme: Equatable {
    // Branding
    public var primary: Color
    public var primaryDark: Color

    // Backgrounds
    public var pageBackground: Color
    public var toolbarBackground: Color
    public var albumPopupBackground: Color
    public var itemPlaceholder: Color
    public var albumThumbnailPlaceholder: Color

    // Text
    public var albumTitleText: Color
    public var albumCountText: Color
    public var emptyView: Color
    public var previewToolbarBackText: Color

    // Buttons / checks
    public var checkCircleBackground: Color
    public var checkCircleBorder: Color
    public var captureColor: Color

    public var applyText: Color
    public var applyTextDisabled: Color
    public var previewText: Color
    public var previewTextDisabled: Color
    public var checkOriginalRadioDisabled: Color

    public var statusBarStyle: UIStatusBarStyle

    /// The light, blue-accent Zhihu theme.
    public static let zhihu = MatisseTheme(
        primary: Color(red: 0x1E/255, green: 0x8A/255, blue: 0xE8/255),
        primaryDark: Color(red: 0x17/255, green: 0x6E/255, blue: 0xB9/255),
        pageBackground: .white,
        toolbarBackground: .white,
        albumPopupBackground: .white,
        itemPlaceholder: Color(red: 0xEA/255, green: 0xEE/255, blue: 0xF4/255),
        albumThumbnailPlaceholder: Color(red: 0xEA/255, green: 0xEE/255, blue: 0xF4/255),
        albumTitleText: Color.black.opacity(0.87),
        albumCountText: Color(white: 0.6),
        emptyView: Color.black.opacity(0.30),
        previewToolbarBackText: .white,
        checkCircleBackground: Color(red: 0x1E/255, green: 0x8A/255, blue: 0xE8/255),
        checkCircleBorder: .white,
        captureColor: Color(white: 0.26),
        applyText: Color(red: 0x00/255, green: 0x77/255, blue: 0xD9/255),
        applyTextDisabled: Color(red: 0x00/255, green: 0x77/255, blue: 0xD9/255).opacity(0.30),
        previewText: Color.black.opacity(0.87),
        previewTextDisabled: Color.black.opacity(0.30),
        checkOriginalRadioDisabled: Color(white: 0.5),
        statusBarStyle: .darkContent
    )

    /// The dark Dracula theme.
    public static let dracula = MatisseTheme(
        primary: Color(red: 0x26/255, green: 0x32/255, blue: 0x37/255),
        primaryDark: Color(red: 0x1D/255, green: 0x28/255, blue: 0x2C/255),
        pageBackground: Color(red: 0x23/255, green: 0x2E/255, blue: 0x32/255),
        toolbarBackground: Color(red: 0x34/255, green: 0x47/255, blue: 0x4E/255),
        albumPopupBackground: Color(red: 0x34/255, green: 0x47/255, blue: 0x4E/255),
        itemPlaceholder: Color(red: 0x37/255, green: 0x47/255, blue: 0x4F/255),
        albumThumbnailPlaceholder: Color(red: 0x45/255, green: 0x5A/255, blue: 0x64/255),
        albumTitleText: Color.white.opacity(0.87),
        albumCountText: Color.white.opacity(0.54),
        emptyView: Color.white.opacity(0.30),
        previewToolbarBackText: .white,
        checkCircleBackground: Color(red: 0x26/255, green: 0x32/255, blue: 0x37/255),
        checkCircleBorder: .white,
        captureColor: .white,
        applyText: Color(red: 0x03/255, green: 0xA9/255, blue: 0xF4/255),
        applyTextDisabled: Color(red: 0x03/255, green: 0xA9/255, blue: 0xF4/255).opacity(0.30),
        previewText: Color.white.opacity(0.87),
        previewTextDisabled: Color.white.opacity(0.30),
        checkOriginalRadioDisabled: Color.white.opacity(0.5),
        statusBarStyle: .lightContent
    )
}
