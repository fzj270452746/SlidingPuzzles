//
//  CeramicTileVariant.swift
//  SlidingPuzzles
//
//  Mahjong tile type enumeration
//

import UIKit

enum CeramicTileVariant: String, Codable, CaseIterable {
    case zhong = "中"
    case faci = "發"
    case baiban = "白"
    case vacant = ""

    var iconAssetIdentifier: String {
        switch self {
        case .zhong: return "zhong"
        case .faci: return "faci"
        case .baiban: return "baiban"
        case .vacant: return ""
        }
    }

    var isOccupied: Bool {
        return self != .vacant
    }

    static func fromChineseCharacter(_ character: String) -> CeramicTileVariant {
        switch character {
        case "中": return .zhong
        case "發": return .faci
        case "白": return .baiban
        default: return .vacant
        }
    }
}
