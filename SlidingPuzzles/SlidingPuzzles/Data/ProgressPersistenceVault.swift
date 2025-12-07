//
//  ProgressPersistenceVault.swift
//  SlidingPuzzles
//
//  Game progress persistence manager using UserDefaults
//

import Foundation

final class ProgressPersistenceVault {
    static let sharedVault = ProgressPersistenceVault()

    private let storageKey = "MahjongPuzzleProgress"
    private let completedStagesKey = "CompletedStages"
    private let highestUnlockedKey = "HighestUnlocked"

    private var completedStages: Set<Int> = []
    private var highestUnlockedStage: Int = 1

    private init() {
        loadPersistedProgress()
    }

    // MARK: - Public Methods
    func isStageUnlocked(_ stageIndex: Int) -> Bool {
        return stageIndex <= highestUnlockedStage
    }

    func isStageCompleted(_ stageIndex: Int) -> Bool {
        return completedStages.contains(stageIndex)
    }

    func markStageCompleted(_ stageIndex: Int) {
        completedStages.insert(stageIndex)

        // Unlock next stage
        let nextStage = stageIndex + 1
        if nextStage > highestUnlockedStage && nextStage <= StageArchiveVault.sharedVault.totalStageCount {
            highestUnlockedStage = nextStage
        }

        persistProgress()
    }

    func retrieveHighestUnlockedStage() -> Int {
        return highestUnlockedStage
    }

    func retrieveCompletedStageCount() -> Int {
        return completedStages.count
    }

    func resetAllProgress() {
        completedStages.removeAll()
        highestUnlockedStage = 1
        persistProgress()
    }

    // MARK: - Private Methods
    private func loadPersistedProgress() {
        let defaults = UserDefaults.standard

        if let savedStages = defaults.array(forKey: completedStagesKey) as? [Int] {
            completedStages = Set(savedStages)
        }

        highestUnlockedStage = defaults.integer(forKey: highestUnlockedKey)
        if highestUnlockedStage == 0 {
            highestUnlockedStage = 1
        }
    }

    private func persistProgress() {
        let defaults = UserDefaults.standard
        defaults.set(Array(completedStages), forKey: completedStagesKey)
        defaults.set(highestUnlockedStage, forKey: highestUnlockedKey)
        defaults.synchronize()
    }
}
