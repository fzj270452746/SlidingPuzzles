//
//  PuzzleGridSnapshot.swift
//  SlidingPuzzles
//
//  Current game board state
//

import Foundation

class PuzzleGridSnapshot {
    private(set) var tileMatrix: [[CeramicTileVariant]]
    let rowCapacity: Int
    let columnCapacity: Int

    init(rowCapacity: Int, columnCapacity: Int) {
        self.rowCapacity = rowCapacity
        self.columnCapacity = columnCapacity
        self.tileMatrix = Array(repeating: Array(repeating: .vacant, count: columnCapacity), count: rowCapacity)
    }

    init(fromBlueprint blueprint: PuzzleStageBlueprint) {
        self.rowCapacity = blueprint.gridRowCount
        self.columnCapacity = blueprint.gridColumnCount
        self.tileMatrix = Array(repeating: Array(repeating: .vacant, count: columnCapacity), count: rowCapacity)

        for row in 0..<rowCapacity {
            for col in 0..<columnCapacity {
                tileMatrix[row][col] = blueprint.retrieveOriginTileAt(row: row, column: col)
            }
        }
    }

    func retrieveTileAt(row: Int, column: Int) -> CeramicTileVariant {
        guard row >= 0 && row < rowCapacity && column >= 0 && column < columnCapacity else {
            return .vacant
        }
        return tileMatrix[row][column]
    }

    func assignTileAt(row: Int, column: Int, tile: CeramicTileVariant) {
        guard row >= 0 && row < rowCapacity && column >= 0 && column < columnCapacity else {
            return
        }
        tileMatrix[row][column] = tile
    }

    func performSlideInRow(_ row: Int, vector: SlidingVector) -> [(fromCol: Int, toCol: Int, tile: CeramicTileVariant)] {
        guard vector == .portside || vector == .starboard else { return [] }

        var movements: [(fromCol: Int, toCol: Int, tile: CeramicTileVariant)] = []

        if vector == .starboard {
            // Move right: process from right to left, each tile moves ONE cell right if possible
            for col in stride(from: columnCapacity - 2, through: 0, by: -1) {
                let tile = tileMatrix[row][col]
                if tile.isOccupied {
                    let targetCol = col + 1
                    if targetCol < columnCapacity && !tileMatrix[row][targetCol].isOccupied {
                        tileMatrix[row][col] = .vacant
                        tileMatrix[row][targetCol] = tile
                        movements.append((fromCol: col, toCol: targetCol, tile: tile))
                    }
                }
            }
        } else {
            // Move left: process from left to right, each tile moves ONE cell left if possible
            for col in 1..<columnCapacity {
                let tile = tileMatrix[row][col]
                if tile.isOccupied {
                    let targetCol = col - 1
                    if targetCol >= 0 && !tileMatrix[row][targetCol].isOccupied {
                        tileMatrix[row][col] = .vacant
                        tileMatrix[row][targetCol] = tile
                        movements.append((fromCol: col, toCol: targetCol, tile: tile))
                    }
                }
            }
        }

        return movements
    }

    func performSlideInColumn(_ col: Int, vector: SlidingVector) -> [(fromRow: Int, toRow: Int, tile: CeramicTileVariant)] {
        guard vector == .ascend || vector == .descend else { return [] }

        var movements: [(fromRow: Int, toRow: Int, tile: CeramicTileVariant)] = []

        if vector == .descend {
            // Move down: process from bottom to top, each tile moves ONE cell down if possible
            for row in stride(from: rowCapacity - 2, through: 0, by: -1) {
                let tile = tileMatrix[row][col]
                if tile.isOccupied {
                    let targetRow = row + 1
                    if targetRow < rowCapacity && !tileMatrix[targetRow][col].isOccupied {
                        tileMatrix[row][col] = .vacant
                        tileMatrix[targetRow][col] = tile
                        movements.append((fromRow: row, toRow: targetRow, tile: tile))
                    }
                }
            }
        } else {
            // Move up: process from top to bottom, each tile moves ONE cell up if possible
            for row in 1..<rowCapacity {
                let tile = tileMatrix[row][col]
                if tile.isOccupied {
                    let targetRow = row - 1
                    if targetRow >= 0 && !tileMatrix[targetRow][col].isOccupied {
                        tileMatrix[row][col] = .vacant
                        tileMatrix[targetRow][col] = tile
                        movements.append((fromRow: row, toRow: targetRow, tile: tile))
                    }
                }
            }
        }

        return movements
    }

    func matchesTargetArrangement(_ blueprint: PuzzleStageBlueprint) -> Bool {
        for row in 0..<rowCapacity {
            for col in 0..<columnCapacity {
                if tileMatrix[row][col] != blueprint.retrieveTargetTileAt(row: row, column: col) {
                    return false
                }
            }
        }
        return true
    }

    func duplicateSnapshot() -> PuzzleGridSnapshot {
        let copy = PuzzleGridSnapshot(rowCapacity: rowCapacity, columnCapacity: columnCapacity)
        for row in 0..<rowCapacity {
            for col in 0..<columnCapacity {
                copy.tileMatrix[row][col] = tileMatrix[row][col]
            }
        }
        return copy
    }
}
