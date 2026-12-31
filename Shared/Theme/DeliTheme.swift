import SwiftUI

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

public struct DeliPalette {
    public let canvas: Color
    public let surface: Color
    public let subtle: Color
    public let muted: Color
    public let inkPrimary: Color
    public let inkSecondary: Color
    public let inkTertiary: Color
    public let hairline: Color
    public let softBorder: Color
    public let accent: Color
    public let accentStrong: Color
    public let accentSoft: Color
    public let accentInk: Color
    public let isDark: Bool

    /// Strictly pure White (#FFFFFF) background with the 4-color brand palette (#6B2138, #263343, #F3E7D7, #B7D9FE).
    public static func resolved(for _: ColorScheme = .light, accent: DeliAccent) -> DeliPalette {
        let (acc, accStrong, accSoft, accInk) = accentColors(accent)

        return DeliPalette(
            canvas: Color(hex: 0xFFFFFF),
            surface: Color(hex: 0xFFFFFF),
            subtle: Color(hex: 0xFFFFFF),
            muted: Color(hex: 0xF3E7D7).opacity(0.45),
            inkPrimary: Color(hex: 0x263343),
            inkSecondary: Color(hex: 0x536070),
            inkTertiary: Color(hex: 0x8C96A4),
            hairline: Color(hex: 0x263343).opacity(0.10),
            softBorder: Color(hex: 0x263343).opacity(0.17),
            accent: acc,
            accentStrong: accStrong,
            accentSoft: accSoft,
            accentInk: accInk,
            isDark: false
        )
    }

    public func categoryColor(_ cat: DeliCategory) -> Color {
        switch cat {
        case .sage: return Color(hex: 0x6B2138) // Burgundy
        case .clay: return Color(hex: 0x263343) // Navy on Sky Blue
        case .mist: return Color(hex: 0x263343) // Midnight Navy
        case .sand: return Color(hex: 0x6B2138) // Burgundy on Almond
        case .rose: return Color(hex: 0x872C49) // Rose Bordeaux
        case .moss: return Color(hex: 0x263343) // Navy on Powder Sky
        }
    }

    public func categoryDotColor(_ cat: DeliCategory) -> Color {
        switch cat {
        case .sage: return Color(hex: 0x6B2138)
        case .clay: return Color(hex: 0x79B4F2)
        case .mist: return Color(hex: 0x263343)
        case .sand: return Color(hex: 0xD5B895)
        case .rose: return Color(hex: 0x872C49)
        case .moss: return Color(hex: 0x5A9AE0)
        }
    }

    public func categoryBackground(_ cat: DeliCategory) -> Color {
        switch cat {
        case .sage: return Color(hex: 0x6B2138).opacity(0.10)
        case .clay: return Color(hex: 0xB7D9FE).opacity(0.48)
        case .mist: return Color(hex: 0x263343).opacity(0.085)
        case .sand: return Color(hex: 0xF3E7D7).opacity(0.82)
        case .rose: return Color(hex: 0xF3E7D7).opacity(0.52)
        case .moss: return Color(hex: 0xB7D9FE).opacity(0.34)
        }
    }

    public func moodColor(_ mood: DeliMood) -> Color {
        switch mood {
        case .rested: return Color(hex: 0x79B4F2)
        case .focused: return Color(hex: 0x6B2138)
        case .steady: return Color(hex: 0x263343)
        case .tender: return Color(hex: 0xD5B895)
        case .low: return inkTertiary
        }
    }

    private static func accentColors(_ accent: DeliAccent) -> (Color, Color, Color, Color) {
        switch accent {
        case .sage: // Burgundy (#6B2138)
            return (
                Color(hex: 0x6B2138),
                Color(hex: 0x6B2138),
                Color(hex: 0x6B2138).opacity(0.09),
                Color(hex: 0xFFFFFF)
            )
        case .slate, .stone: // Midnight (#263343)
            return (
                Color(hex: 0x263343),
                Color(hex: 0x263343),
                Color(hex: 0x263343).opacity(0.085),
                Color(hex: 0xFFFFFF)
            )
        case .ochre: // Almond (#F3E7D7) paired with #6B2138 ink
            return (
                Color(hex: 0xF3E7D7),
                Color(hex: 0x6B2138),
                Color(hex: 0xF3E7D7).opacity(0.62),
                Color(hex: 0x6B2138)
            )
        case .terracotta: // Sky Blue (#B7D9FE) paired with #263343 ink
            return (
                Color(hex: 0xB7D9FE),
                Color(hex: 0x263343),
                Color(hex: 0xB7D9FE).opacity(0.38),
                Color(hex: 0x263343)
            )
        }
    }
}

public enum DeliTypography {
    /// Resolves Poppins when bundled in the target, falling back cleanly to Apple system fonts.
    public static func display(
        size: CGFloat,
        weight: Font.Weight = .medium,
        pairing: DeliFontPairing = .sans
    ) -> Font {
        switch pairing {
        case .sans:
            return poppinsOrSystem(size: size, weight: weight, design: .default)
        case .editorial:
            return .system(size: size, weight: weight, design: .serif)
        case .rounded:
            return .system(size: size, weight: weight, design: .rounded)
        }
    }

    public static func body(
        size: CGFloat,
        weight: Font.Weight = .regular,
        pairing: DeliFontPairing = .sans
    ) -> Font {
        switch pairing {
        case .sans, .editorial:
            return poppinsOrSystem(size: size, weight: weight, design: .default)
        case .rounded:
            return .system(size: size, weight: weight, design: .rounded)
        }
    }

    private static func poppinsOrSystem(size: CGFloat, weight: Font.Weight, design: Font.Design) -> Font {
        let fontName: String
        switch weight {
        case .semibold, .bold, .heavy, .black:
            fontName = "Poppins-SemiBold"
        case .medium:
            fontName = "Poppins-Medium"
        default:
            fontName = "Poppins-Regular"
        }

        #if canImport(UIKit)
        if UIFont(name: fontName, size: size) != nil {
            return .custom(fontName, size: size)
        }
        #elseif canImport(AppKit)
        if NSFont(name: fontName, size: size) != nil {
            return .custom(fontName, size: size)
        }
        #endif
        return .system(size: size, weight: weight, design: design)
    }
}

public extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}
