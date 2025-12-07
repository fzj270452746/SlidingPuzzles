//
//  StageArchiveVault.swift
//  SlidingPuzzles
//
//  Level data repository containing all 30 levels
//

import Foundation

final class StageArchiveVault {
    static let sharedVault = StageArchiveVault()

    private(set) var stageCollection: [PuzzleStageBlueprint] = []

    private init() {
        populateStageArchive()
    }

    func retrieveStageAt(index: Int) -> PuzzleStageBlueprint? {
        guard index > 0 && index <= stageCollection.count else { return nil }
        return stageCollection[index - 1]
    }

    var totalStageCount: Int {
        return stageCollection.count
    }

    private func populateStageArchive() {
        stageCollection = [
            // ==================== Level 1-10: 3x3 grid ====================
            // 教学关卡，逐步增加难度

            // Level 1: 教学关 - 移动中到右边 (2步)
            // 起始: 中在左上，目标: 中在右上
            PuzzleStageBlueprint(
                stageIndex: 1,
                gridDimension: "3x3",
                originArrangement: ["中", "", "", "", "", "", "", "", ""],
                targetArrangement: ["", "", "中", "", "", "", "", "", ""],
                optimalMoves: 2,
                designNotes: "Tutorial: move 中 two cells right"
            ),

            // Level 2: 移动中到对角 (3步)
            PuzzleStageBlueprint(
                stageIndex: 2,
                gridDimension: "3x3",
                originArrangement: ["中", "", "", "", "", "", "", "", ""],
                targetArrangement: ["", "", "", "", "", "", "", "", "中"],
                optimalMoves: 4,
                designNotes: "Move 中 to opposite corner"
            ),

            // Level 3: 两个棋子，简单移动 (3步)
            PuzzleStageBlueprint(
                stageIndex: 3,
                gridDimension: "3x3",
                originArrangement: ["中", "", "", "", "", "", "發", "", ""],
                targetArrangement: ["", "", "中", "", "", "", "", "", "發"],
                optimalMoves: 4,
                designNotes: "Move two tiles to corners"
            ),

            // Level 4: 交换位置 (4步)
            PuzzleStageBlueprint(
                stageIndex: 4,
                gridDimension: "3x3",
                originArrangement: ["中", "", "發", "", "", "", "", "", ""],
                targetArrangement: ["發", "", "中", "", "", "", "", "", ""],
                optimalMoves: 4,
                designNotes: "Swap positions of two tiles"
            ),

            // Level 5: 绕过障碍 (5步)
            PuzzleStageBlueprint(
                stageIndex: 5,
                gridDimension: "3x3",
                originArrangement: ["中", "發", "", "", "", "", "", "", ""],
                targetArrangement: ["", "發", "", "", "", "", "中", "", ""],
                optimalMoves: 4,
                designNotes: "Move around blocking tile"
            ),

            // Level 6: 多步移动 (5步)
            PuzzleStageBlueprint(
                stageIndex: 6,
                gridDimension: "3x3",
                originArrangement: ["中", "", "", "", "發", "", "", "", ""],
                targetArrangement: ["", "", "", "", "", "", "", "中", "發"],
                optimalMoves: 5,
                designNotes: "Multiple moves required"
            ),

            // Level 7: 三个棋子 (6步)
            PuzzleStageBlueprint(
                stageIndex: 7,
                gridDimension: "3x3",
                originArrangement: ["中", "", "發", "", "", "", "發", "", ""],
                targetArrangement: ["", "", "", "中", "", "發", "", "", "發"],
                optimalMoves: 5,
                designNotes: "Coordinate three tiles"
            ),

            // Level 8: 复杂交换 (6步)
            PuzzleStageBlueprint(
                stageIndex: 8,
                gridDimension: "3x3",
                originArrangement: ["中", "發", "", "", "", "", "", "", "中"],
                targetArrangement: ["", "", "中", "", "", "", "中", "發", ""],
                optimalMoves: 6,
                designNotes: "Complex swap pattern"
            ),

            // Level 9: 策略移动 (7步)
            PuzzleStageBlueprint(
                stageIndex: 9,
                gridDimension: "3x3",
                originArrangement: ["中", "", "發", "", "中", "", "發", "", ""],
                targetArrangement: ["", "中", "", "發", "", "發", "", "中", ""],
                optimalMoves: 6,
                designNotes: "Strategic movement required"
            ),

            // Level 10: 3x3终极挑战 (8步)
            PuzzleStageBlueprint(
                stageIndex: 10,
                gridDimension: "3x3",
                originArrangement: ["中", "發", "", "發", "", "", "", "", "中"],
                targetArrangement: ["", "", "中", "", "", "發", "中", "發", ""],
                optimalMoves: 7,
                designNotes: "3x3 final challenge"
            ),

            // ==================== Level 11-20: 4x4 grid ====================
            // 引入白板，空间更大，策略更复杂

            // Level 11: 4x4入门 (4步)
            PuzzleStageBlueprint(
                stageIndex: 11,
                gridDimension: "4x4",
                originArrangement: ["中", "", "", "", "", "", "", "", "", "", "", "", "", "", "", ""],
                targetArrangement: ["", "", "", "中", "", "", "", "", "", "", "", "", "", "", "", ""],
                optimalMoves: 3,
                designNotes: "4x4 introduction - simple movement"
            ),

            // Level 12: 对角移动 (6步)
            PuzzleStageBlueprint(
                stageIndex: 12,
                gridDimension: "4x4",
                originArrangement: ["中", "", "", "", "", "", "", "", "", "", "", "", "", "", "", ""],
                targetArrangement: ["", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "中"],
                optimalMoves: 6,
                designNotes: "Move to opposite corner"
            ),

            // Level 13: 引入白板 (5步)
            PuzzleStageBlueprint(
                stageIndex: 13,
                gridDimension: "4x4",
                originArrangement: ["中", "", "", "", "", "白", "", "", "", "", "", "", "", "", "", ""],
                targetArrangement: ["", "", "", "中", "", "", "", "", "", "", "白", "", "", "", "", ""],
                optimalMoves: 6,
                designNotes: "Introduce 白 tile"
            ),

            // Level 14: 三种棋子 (7步)
            PuzzleStageBlueprint(
                stageIndex: 14,
                gridDimension: "4x4",
                originArrangement: ["中", "", "", "", "", "發", "", "", "", "", "白", "", "", "", "", ""],
                targetArrangement: ["", "", "", "", "", "", "", "中", "", "", "", "", "發", "", "", "白"],
                optimalMoves: 8,
                designNotes: "Three tile types"
            ),

            // Level 15: 阻挡与绕行 (8步)
            PuzzleStageBlueprint(
                stageIndex: 15,
                gridDimension: "4x4",
                originArrangement: ["中", "發", "", "", "白", "", "", "", "", "", "", "", "", "", "", ""],
                targetArrangement: ["", "", "", "", "", "", "", "", "", "", "", "中", "", "白", "發", ""],
                optimalMoves: 9,
                designNotes: "Navigate around blocking tiles"
            ),

            // Level 16: 多棋子协调 (9步)
            PuzzleStageBlueprint(
                stageIndex: 16,
                gridDimension: "4x4",
                originArrangement: ["中", "", "發", "", "", "", "", "", "白", "", "", "", "", "", "", ""],
                targetArrangement: ["", "", "", "", "", "白", "", "", "", "", "發", "", "", "", "", "中"],
                optimalMoves: 10,
                designNotes: "Coordinate multiple tiles"
            ),

            // Level 17: 复杂路径 (10步)
            PuzzleStageBlueprint(
                stageIndex: 17,
                gridDimension: "4x4",
                originArrangement: ["中", "發", "", "", "白", "", "", "", "", "", "", "", "", "", "", "發"],
                targetArrangement: ["", "", "", "發", "", "", "", "", "", "", "白", "", "發", "", "", "中"],
                optimalMoves: 10,
                designNotes: "Complex path planning"
            ),

            // Level 18: 密集布局 (11步)
            PuzzleStageBlueprint(
                stageIndex: 18,
                gridDimension: "4x4",
                originArrangement: ["中", "發", "", "", "白", "中", "", "", "", "", "", "", "", "", "", ""],
                targetArrangement: ["", "", "", "", "", "", "中", "發", "", "", "中", "白", "", "", "", ""],
                optimalMoves: 10,
                designNotes: "Dense tile arrangement"
            ),

            // Level 19: 策略挑战 (12步)
            PuzzleStageBlueprint(
                stageIndex: 19,
                gridDimension: "4x4",
                originArrangement: ["中", "", "發", "", "", "白", "", "", "發", "", "", "", "", "", "中", ""],
                targetArrangement: ["", "", "", "", "發", "", "中", "", "", "發", "", "白", "", "", "", "中"],
                optimalMoves: 11,
                designNotes: "Strategic challenge"
            ),

            // Level 20: 4x4终极挑战 (13步)
            PuzzleStageBlueprint(
                stageIndex: 20,
                gridDimension: "4x4",
                originArrangement: ["中", "發", "白", "", "發", "", "", "", "", "", "", "", "", "", "", "中"],
                targetArrangement: ["", "", "", "中", "", "", "", "發", "", "", "發", "", "中", "白", "", ""],
                optimalMoves: 12,
                designNotes: "4x4 final challenge"
            ),

            // ==================== Level 21-30: 5x5 grid ====================
            // 最大棋盘，最高难度

            // Level 21: 5x5入门 (5步)
            PuzzleStageBlueprint(
                stageIndex: 21,
                gridDimension: "5x5",
                originArrangement: ["中", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", ""],
                targetArrangement: ["", "", "", "", "中", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", ""],
                optimalMoves: 4,
                designNotes: "5x5 introduction"
            ),

            // Level 22: 长距离移动 (8步)
            PuzzleStageBlueprint(
                stageIndex: 22,
                gridDimension: "5x5",
                originArrangement: ["中", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", ""],
                targetArrangement: ["", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "中"],
                optimalMoves: 8,
                designNotes: "Long distance movement"
            ),

            // Level 23: 双棋子远移 (10步)
            PuzzleStageBlueprint(
                stageIndex: 23,
                gridDimension: "5x5",
                originArrangement: ["中", "", "", "", "發", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", ""],
                targetArrangement: ["", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "發", "", "", "", "中"],
                optimalMoves: 10,
                designNotes: "Move two tiles far"
            ),

            // Level 24: 三棋子协调 (12步)
            PuzzleStageBlueprint(
                stageIndex: 24,
                gridDimension: "5x5",
                originArrangement: ["中", "", "", "", "", "", "發", "", "", "", "", "", "白", "", "", "", "", "", "", "", "", "", "", "", ""],
                targetArrangement: ["", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "中", "", "", "白", "", "發"],
                optimalMoves: 12,
                designNotes: "Coordinate three tiles"
            ),

            // Level 25: 阻挡迷宫 (13步)
            PuzzleStageBlueprint(
                stageIndex: 25,
                gridDimension: "5x5",
                originArrangement: ["中", "發", "", "", "", "白", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", ""],
                targetArrangement: ["", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "白", "", "發", "", "中"],
                optimalMoves: 14,
                designNotes: "Navigate blocking maze"
            ),

            // Level 26: 多路径选择 (14步)
            PuzzleStageBlueprint(
                stageIndex: 26,
                gridDimension: "5x5",
                originArrangement: ["中", "", "發", "", "", "", "白", "", "", "", "", "", "", "", "", "發", "", "", "", "", "", "", "", "", ""],
                targetArrangement: ["", "", "", "", "", "", "", "", "", "", "", "", "", "發", "", "", "", "", "白", "", "發", "", "", "", "中"],
                optimalMoves: 14,
                designNotes: "Multiple path choices"
            ),

            // Level 27: 复杂交织 (15步)
            PuzzleStageBlueprint(
                stageIndex: 27,
                gridDimension: "5x5",
                originArrangement: ["中", "發", "", "", "", "白", "中", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "發"],
                targetArrangement: ["", "", "", "", "發", "", "", "", "", "", "", "", "白", "", "", "", "", "", "中", "", "發", "", "", "", "中"],
                optimalMoves: 15,
                designNotes: "Complex interwoven moves"
            ),

            // Level 28: 极限策略 (16步)
            PuzzleStageBlueprint(
                stageIndex: 28,
                gridDimension: "5x5",
                originArrangement: ["中", "發", "白", "", "", "發", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "中"],
                targetArrangement: ["", "", "", "", "中", "", "", "", "", "", "", "", "發", "白", "", "", "", "", "", "", "中", "", "", "發", ""],
                optimalMoves: 16,
                designNotes: "Extreme strategy required"
            ),

            // Level 29: 大师挑战 (18步)
            PuzzleStageBlueprint(
                stageIndex: 29,
                gridDimension: "5x5",
                originArrangement: ["中", "發", "", "白", "", "發", "中", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", ""],
                targetArrangement: ["", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "中", "發", "", "白", "中"],
                optimalMoves: 18,
                designNotes: "Master challenge"
            ),

            // Level 30: 终极挑战 (20步)
            PuzzleStageBlueprint(
                stageIndex: 30,
                gridDimension: "5x5",
                originArrangement: ["中", "發", "白", "", "", "發", "中", "", "", "", "白", "", "", "", "", "", "", "", "", "", "", "", "", "", ""],
                targetArrangement: ["", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "中", "發", "白", "發", "中"],
                optimalMoves: 20,
                designNotes: "Ultimate challenge - all tiles to bottom right"
            ),

            // ==================== Level 31-48: 5x5 进阶挑战 ====================
            // 更多棋子，更复杂的布局

            // Level 31: 四棋子入门 (12步)
            PuzzleStageBlueprint(
                stageIndex: 31,
                gridDimension: "5x5",
                originArrangement: ["中", "發", "", "", "", "白", "", "", "", "", "發", "", "", "", "", "", "", "", "", "", "", "", "", "", ""],
                targetArrangement: ["", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "中", "發", "", "", "", "白", "發", ""],
                optimalMoves: 12,
                designNotes: "Four tiles introduction"
            ),

            // Level 32: 对称移动 (14步)
            PuzzleStageBlueprint(
                stageIndex: 32,
                gridDimension: "5x5",
                originArrangement: ["中", "", "", "", "中", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "發", "", "", "", "發"],
                targetArrangement: ["", "", "", "", "", "", "", "", "", "", "", "", "中", "", "中", "", "", "", "", "", "", "", "發", "", "發"],
                optimalMoves: 14,
                designNotes: "Symmetric movement pattern"
            ),

            // Level 33: 螺旋布局 (15步)
            PuzzleStageBlueprint(
                stageIndex: 33,
                gridDimension: "5x5",
                originArrangement: ["中", "發", "白", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "發"],
                targetArrangement: ["", "", "", "", "", "", "", "", "", "", "", "", "發", "白", "中", "", "", "", "", "", "", "", "", "發", ""],
                optimalMoves: 15,
                designNotes: "Spiral layout challenge"
            ),

            // Level 34: 交叉路径 (16步)
            PuzzleStageBlueprint(
                stageIndex: 34,
                gridDimension: "5x5",
                originArrangement: ["中", "", "發", "", "白", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "發", "", "", "", "中"],
                targetArrangement: ["", "", "", "", "", "白", "", "", "", "發", "", "", "中", "", "", "發", "", "", "", "", "", "", "", "", "中"],
                optimalMoves: 16,
                designNotes: "Crossing paths"
            ),

            // Level 35: 五棋子挑战 (17步)
            PuzzleStageBlueprint(
                stageIndex: 35,
                gridDimension: "5x5",
                originArrangement: ["中", "發", "", "", "", "白", "中", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "發"],
                targetArrangement: ["", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "發", "", "", "白", "", "中", "發", "", "", "中"],
                optimalMoves: 17,
                designNotes: "Five tiles challenge"
            ),

            // Level 36: 密集起点 (18步)
            PuzzleStageBlueprint(
                stageIndex: 36,
                gridDimension: "5x5",
                originArrangement: ["中", "發", "白", "", "", "發", "中", "白", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", ""],
                targetArrangement: ["", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "中", "發", "白", "", "", "發", "中", "白"],
                optimalMoves: 18,
                designNotes: "Dense starting position"
            ),

            // Level 37: 分散聚合 (18步)
            PuzzleStageBlueprint(
                stageIndex: 37,
                gridDimension: "5x5",
                originArrangement: ["中", "", "", "", "發", "", "", "", "", "", "", "", "白", "", "", "", "", "", "", "", "發", "", "", "", "中"],
                targetArrangement: ["", "", "", "", "", "", "", "", "", "", "", "中", "發", "白", "", "", "", "發", "中", "", "", "", "", "", ""],
                optimalMoves: 18,
                designNotes: "Scatter to gather"
            ),

            // Level 38: 阶梯移动 (19步)
            PuzzleStageBlueprint(
                stageIndex: 38,
                gridDimension: "5x5",
                originArrangement: ["中", "", "", "", "", "發", "", "", "", "", "白", "", "", "", "", "中", "", "", "", "", "發", "", "", "", ""],
                targetArrangement: ["", "", "", "", "中", "", "", "", "發", "", "", "", "白", "", "", "", "中", "", "", "", "", "發", "", "", ""],
                optimalMoves: 19,
                designNotes: "Staircase movement"
            ),

            // Level 39: 环形布局 (19步)
            PuzzleStageBlueprint(
                stageIndex: 39,
                gridDimension: "5x5",
                originArrangement: ["中", "發", "白", "發", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "中"],
                targetArrangement: ["", "", "", "", "中", "", "", "", "", "發", "", "", "", "", "白", "", "", "", "", "發", "中", "", "", "", ""],
                optimalMoves: 19,
                designNotes: "Ring layout challenge"
            ),

            // Level 40: 六棋子入门 (20步)
            PuzzleStageBlueprint(
                stageIndex: 40,
                gridDimension: "5x5",
                originArrangement: ["中", "發", "白", "", "", "發", "中", "", "", "", "白", "", "", "", "", "", "", "", "", "", "", "", "", "", ""],
                targetArrangement: ["", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "中", "發", "白", "", "", "發", "中", "白", "", ""],
                optimalMoves: 20,
                designNotes: "Six tiles introduction"
            ),

            // Level 41: 对角交换 (21步)
            PuzzleStageBlueprint(
                stageIndex: 41,
                gridDimension: "5x5",
                originArrangement: ["中", "發", "", "", "白", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "白", "", "", "發", "中"],
                targetArrangement: ["白", "", "", "發", "中", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "中", "發", "", "", "白"],
                optimalMoves: 21,
                designNotes: "Diagonal swap challenge"
            ),

            // Level 42: 波浪移动 (21步)
            PuzzleStageBlueprint(
                stageIndex: 42,
                gridDimension: "5x5",
                originArrangement: ["中", "", "發", "", "白", "", "", "", "", "", "中", "", "發", "", "", "", "", "", "", "", "", "", "", "", "白"],
                targetArrangement: ["", "", "", "", "", "白", "", "", "", "中", "", "發", "", "", "", "", "中", "", "發", "", "白", "", "", "", ""],
                optimalMoves: 21,
                designNotes: "Wave movement pattern"
            ),

            // Level 43: 中心聚集 (22步)
            PuzzleStageBlueprint(
                stageIndex: 43,
                gridDimension: "5x5",
                originArrangement: ["中", "", "", "", "發", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "白", "", "", "", "中"],
                targetArrangement: ["", "", "", "", "", "", "", "", "", "", "", "中", "發", "白", "", "", "", "", "", "", "", "", "", "", "中"],
                optimalMoves: 22,
                designNotes: "Gather to center"
            ),

            // Level 44: 七棋子挑战 (23步)
            PuzzleStageBlueprint(
                stageIndex: 44,
                gridDimension: "5x5",
                originArrangement: ["中", "發", "白", "", "", "發", "中", "", "", "", "白", "發", "", "", "", "", "", "", "", "", "", "", "", "", ""],
                targetArrangement: ["", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "中", "發", "白", "", "發", "中", "白", "發"],
                optimalMoves: 23,
                designNotes: "Seven tiles challenge"
            ),

            // Level 45: 迷宫穿越 (24步)
            PuzzleStageBlueprint(
                stageIndex: 45,
                gridDimension: "5x5",
                originArrangement: ["中", "發", "", "白", "", "發", "", "", "", "", "中", "", "", "", "", "", "白", "", "", "", "", "", "", "", "發"],
                targetArrangement: ["", "", "", "", "發", "", "", "中", "", "", "", "發", "", "白", "", "", "", "中", "", "", "", "", "白", "", "發"],
                optimalMoves: 24,
                designNotes: "Maze traversal"
            ),

            // Level 46: 全面移动 (25步)
            PuzzleStageBlueprint(
                stageIndex: 46,
                gridDimension: "5x5",
                originArrangement: ["中", "發", "白", "發", "", "中", "", "", "", "", "白", "", "", "", "", "", "", "", "", "", "", "", "", "", ""],
                targetArrangement: ["", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "中", "發", "白", "發", "", "中", "白", "", ""],
                optimalMoves: 25,
                designNotes: "Full board movement"
            ),

            // Level 47: 大师级挑战 (26步)
            PuzzleStageBlueprint(
                stageIndex: 47,
                gridDimension: "5x5",
                originArrangement: ["中", "發", "白", "", "", "發", "中", "白", "", "", "發", "", "", "", "", "", "", "", "", "", "", "", "", "", ""],
                targetArrangement: ["", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "發", "中", "白", "", "中", "發", "白", "發", ""],
                optimalMoves: 26,
                designNotes: "Master level challenge"
            ),

            // Level 48: 终极大师 (28步)
            PuzzleStageBlueprint(
                stageIndex: 48,
                gridDimension: "5x5",
                originArrangement: ["中", "發", "白", "發", "", "中", "白", "", "", "", "發", "中", "", "", "", "", "", "", "", "", "", "", "", "", ""],
                targetArrangement: ["", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "中", "發", "白", "發", "中", "", "白", "發", "中", ""],
                optimalMoves: 28,
                designNotes: "Ultimate master - maximum complexity"
            )
        ]
    }
}
