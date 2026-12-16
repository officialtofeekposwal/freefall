import AppKit
import SwiftUI

/// Design tokens generated from brand/tokens.json (single source of truth).
public enum NimbusTokens {
    public enum Hex {
        public static let ink: UInt32 = 0x0E1330
        public static let ultramarine: UInt32 = 0x3A3DF5
        public static let sky: UInt32 = 0xE8EEFF
        public static let paper: UInt32 = 0xFFFFFF
        public static let flare: UInt32 = 0xFFB400
        public static let slate: UInt32 = 0x5A6286
        public static let slateDark: UInt32 = 0xA3AAD0

        public static let success: UInt32 = 0x12A150
        public static let successTextLight: UInt32 = 0x0E7D3E
        public static let warning: UInt32 = 0xC77700
        public static let error: UInt32 = 0xD6334A
        public static let info: UInt32 = 0x3A3DF5

        public static let darkBg: UInt32 = 0x0A0D24
        public static let darkSurface: UInt32 = 0x151A3D
        public static let darkText: UInt32 = 0xE8EEFF
        public static let darkPrimary: UInt32 = 0x7A7DFF

        // Neutral surface hairline derived from Slate at low contrast
        public static let lineLight: UInt32 = 0xD5DCF5
        public static let lineDark: UInt32 = 0x2B325C
    }

    public enum Radius {
        public static let sm: CGFloat = 6
        public static let md: CGFloat = 12
        public static let lg: CGFloat = 20
        public static let pill: CGFloat = 999
    }

    public static func color(light: UInt32, dark: UInt32) -> Color {
        Color(nsColor: NSColor(name: nil) { app in
            let isDark = app.bestMatch(from: [.darkAqua, .vibrantDark, .accessibilityHighContrastDarkAqua]) != nil
            return NSColor(nimbusHex: isDark ? dark : light)
        })
    }

    public static func color(_ hex: UInt32) -> Color {
        Color(nsColor: NSColor(nimbusHex: hex))
    }

    public static let ink = color(light: Hex.ink, dark: Hex.darkText)
    public static let slate = color(light: Hex.slate, dark: Hex.slateDark)
    public static let paper = color(light: Hex.paper, dark: Hex.darkBg)
    public static let sky = color(light: Hex.sky, dark: Hex.darkSurface)
    public static let primary = color(light: Hex.ultramarine, dark: Hex.darkPrimary)
    public static let flare = color(Hex.flare)
    public static let success = color(light: Hex.successTextLight, dark: Hex.success)
    public static let warning = color(Hex.warning)
    public static let error = color(Hex.error)
}

public extension NSColor {
    convenience init(nimbusHex hex: UInt32) {
        self.init(
            srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}
