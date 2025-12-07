//
//  PuzzleStageBlueprint.swift
//  SlidingPuzzles
//
//  Level data model
//

import Foundation

struct PuzzleStageBlueprint: Codable {
    let stageIndex: Int
    let gridDimension: String
    let originArrangement: [String]
    let targetArrangement: [String]
    let optimalMoves: Int
    let designNotes: String?

    var gridRowCount: Int {
        switch gridDimension {
        case "3x3": return 3
        case "4x4": return 4
        case "5x5": return 5
        default: return 3
        }
    }

    var gridColumnCount: Int {
        return gridRowCount
    }

    func retrieveOriginTileAt(row: Int, column: Int) -> CeramicTileVariant {
        let index = row * gridColumnCount + column
        guard index < originArrangement.count else { return .vacant }
        return CeramicTileVariant.fromChineseCharacter(originArrangement[index])
    }

    func retrieveTargetTileAt(row: Int, column: Int) -> CeramicTileVariant {
        let index = row * gridColumnCount + column
        guard index < targetArrangement.count else { return .vacant }
        return CeramicTileVariant.fromChineseCharacter(targetArrangement[index])
    }

    enum CodingKeys: String, CodingKey {
        case stageIndex = "level"
        case gridDimension = "boardSize"
        case originArrangement = "initial"
        case targetArrangement = "target"
        case optimalMoves = "bestSteps"
        case designNotes = "notes"
    }
}
