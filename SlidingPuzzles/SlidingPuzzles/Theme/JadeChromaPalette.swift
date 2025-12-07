//
//  JadeChromaPalette.swift
//  SlidingPuzzles
//
//  Color palette for mahjong-themed UI
//

import UIKit

struct JadeChromaPalette {
    // Primary colors - Mahjong green theme
    static let jadePrimary = UIColor(red: 0.13, green: 0.55, blue: 0.45, alpha: 1.0)       // #218B73
    static let jadeSecondary = UIColor(red: 0.16, green: 0.65, blue: 0.53, alpha: 1.0)    // #29A688
    static let jadeTertiary = UIColor(red: 0.10, green: 0.42, blue: 0.35, alpha: 1.0)     // #196B5A

    // Background colors
    static let feltGreen = UIColor(red: 0.06, green: 0.30, blue: 0.25, alpha: 1.0)        // #0F4D40
    static let darkFelt = UIColor(red: 0.04, green: 0.22, blue: 0.18, alpha: 1.0)         // #0A382E
    static let lightFelt = UIColor(red: 0.08, green: 0.38, blue: 0.32, alpha: 1.0)        // #146152

    // Tile colors
    static let ivoryWhite = UIColor(red: 0.98, green: 0.96, blue: 0.92, alpha: 1.0)       // #FAF5EB
    static let tileBackground = UIColor(red: 0.95, green: 0.93, blue: 0.88, alpha: 1.0)   // #F2EDE1
    static let tileShadow = UIColor(red: 0.75, green: 0.72, blue: 0.65, alpha: 1.0)       // #BFB8A6

    // Accent colors
    static let goldAccent = UIColor(red: 0.85, green: 0.65, blue: 0.20, alpha: 1.0)       // #D9A633
    static let crimsonAccent = UIColor(red: 0.80, green: 0.15, blue: 0.15, alpha: 1.0)    // #CC2626
    static let emeraldAccent = UIColor(red: 0.20, green: 0.70, blue: 0.45, alpha: 1.0)    // #33B373

    // Text colors
    static let ivoryText = UIColor(red: 0.98, green: 0.96, blue: 0.92, alpha: 1.0)
    static let darkText = UIColor(red: 0.15, green: 0.15, blue: 0.15, alpha: 1.0)
    static let subtleText = UIColor(red: 0.70, green: 0.68, blue: 0.62, alpha: 1.0)

    // Button colors
    static let buttonPrimary = UIColor(red: 0.85, green: 0.65, blue: 0.20, alpha: 1.0)
    static let buttonSecondary = UIColor(red: 0.20, green: 0.60, blue: 0.50, alpha: 1.0)
    static let buttonDisabled = UIColor(red: 0.50, green: 0.48, blue: 0.45, alpha: 1.0)

    // Gradient arrays for layer usage
    static var primaryGradientColors: [CGColor] {
        return [jadePrimary.cgColor, jadeTertiary.cgColor]
    }

    static var backgroundGradientColors: [CGColor] {
        return [darkFelt.cgColor, feltGreen.cgColor]
    }

    static var goldGradientColors: [CGColor] {
        return [
            UIColor(red: 0.95, green: 0.80, blue: 0.40, alpha: 1.0).cgColor,
            goldAccent.cgColor,
            UIColor(red: 0.70, green: 0.50, blue: 0.15, alpha: 1.0).cgColor
        ]
    }
}

// MARK: - Font Styles
struct OrientalTypography {
    static func monumentalTitle(ofSize size: CGFloat) -> UIFont {
        return UIFont.systemFont(ofSize: size, weight: .black)
    }

    static func prominentHeading(ofSize size: CGFloat) -> UIFont {
        return UIFont.systemFont(ofSize: size, weight: .bold)
    }

    static func standardBody(ofSize size: CGFloat) -> UIFont {
        return UIFont.systemFont(ofSize: size, weight: .medium)
    }

    static func subtleCaption(ofSize size: CGFloat) -> UIFont {
        return UIFont.systemFont(ofSize: size, weight: .regular)
    }
}

// MARK: - Dimension Constants
struct LayoutMetrics {
    static let cornerRadiusSmall: CGFloat = 8
    static let cornerRadiusMedium: CGFloat = 12
    static let cornerRadiusLarge: CGFloat = 16
    static let cornerRadiusXLarge: CGFloat = 24

    static let paddingCompact: CGFloat = 8
    static let paddingStandard: CGFloat = 16
    static let paddingGenerous: CGFloat = 24
    static let paddingExpansive: CGFloat = 32

    static let shadowRadiusSubtle: CGFloat = 4
    static let shadowRadiusModerate: CGFloat = 8
    static let shadowRadiusPronounced: CGFloat = 12

    static let animationSwift: TimeInterval = 0.15
    static let animationStandard: TimeInterval = 0.20
    static let animationDeliberate: TimeInterval = 0.35
}
