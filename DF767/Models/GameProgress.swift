//
//  GameProgress.swift
//  DF767
//

import Foundation
import SwiftUI
import Combine

// MARK: - Difficulty
enum Difficulty: String, CaseIterable, Codable {
    case easy = "Easy"
    case normal = "Normal"
    case hard = "Hard"
    
    var levelsCount: Int { 3 }
    
    var color: Color {
        switch self {
        case .easy: return Color("PrimaryAccent")
        case .normal: return Color("SecondaryAccent")
        case .hard: return Color.red.opacity(0.8)
        }
    }
}

// MARK: - Game Type
enum GameType: String, CaseIterable, Codable, Identifiable {
    case pathShiftReflex = "Path Shift Reflex"
    case fusionTilesSequence = "Fusion Tiles Sequence"
    case rhythmOfMovingLines = "Rhythm of Moving Lines"
    
    var id: String { rawValue }
    
    var description: String {
        switch self {
        case .pathShiftReflex:
            return "Align your marker with shifting path segments. Quick reflexes are key."
        case .fusionTilesSequence:
            return "Observe the pattern, then replicate it. Patterns grow more complex."
        case .rhythmOfMovingLines:
            return "Tap precisely when lines cross the center. Timing is everything."
        }
    }
    
    var iconName: String {
        switch self {
        case .pathShiftReflex: return "arrow.left.arrow.right"
        case .fusionTilesSequence: return "square.grid.3x3.fill"
        case .rhythmOfMovingLines: return "waveform.path"
        }
    }
}

// MARK: - Level Progress
struct LevelProgress: Codable, Identifiable {
    var id: String { "\(gameType.rawValue)_\(difficulty.rawValue)_\(level)" }
    let gameType: GameType
    let difficulty: Difficulty
    let level: Int
    var isCompleted: Bool
    var attempts: Int
    var bestScore: Int
    
    init(gameType: GameType, difficulty: Difficulty, level: Int) {
        self.gameType = gameType
        self.difficulty = difficulty
        self.level = level
        self.isCompleted = false
        self.attempts = 0
        self.bestScore = 0
    }
}

// MARK: - Fragment
struct Fragment: Codable, Identifiable {
    let id: UUID
    let earnedFrom: String
    let earnedDate: Date
    
    init(earnedFrom: String) {
        self.id = UUID()
        self.earnedFrom = earnedFrom
        self.earnedDate = Date()
    }
}

// MARK: - Statistics
struct GameStatistics: Codable {
    var totalLevelsCompleted: Int
    var totalAttempts: Int
    var successfulAttempts: Int
    
    var successRate: Double {
        guard totalAttempts > 0 else { return 0 }
        return Double(successfulAttempts) / Double(totalAttempts) * 100
    }
    
    init() {
        self.totalLevelsCompleted = 0
        self.totalAttempts = 0
        self.successfulAttempts = 0
    }
}

// MARK: - Game Progress Manager
class GameProgressManager: ObservableObject {
    static let shared = GameProgressManager()
    
    @Published var hasCompletedOnboarding: Bool {
        didSet { save() }
    }
    
    @Published var levelProgress: [LevelProgress] {
        didSet { save() }
    }
    
    @Published var fragments: [Fragment] {
        didSet { save() }
    }
    
    @Published var statistics: GameStatistics {
        didSet { save() }
    }
    
    private let userDefaultsKey = "GameProgressData"
    
    private init() {
        self.hasCompletedOnboarding = false
        self.levelProgress = []
        self.fragments = []
        self.statistics = GameStatistics()
        load()
        initializeLevelProgress()
    }
    
    private func initializeLevelProgress() {
        for gameType in GameType.allCases {
            for difficulty in Difficulty.allCases {
                for level in 1...difficulty.levelsCount {
                    let id = "\(gameType.rawValue)_\(difficulty.rawValue)_\(level)"
                    if !levelProgress.contains(where: { $0.id == id }) {
                        levelProgress.append(LevelProgress(gameType: gameType, difficulty: difficulty, level: level))
                    }
                }
            }
        }
    }
    
    func getProgress(for gameType: GameType, difficulty: Difficulty, level: Int) -> LevelProgress? {
        levelProgress.first { $0.gameType == gameType && $0.difficulty == difficulty && $0.level == level }
    }
    
    func completeLevel(gameType: GameType, difficulty: Difficulty, level: Int, score: Int) {
        if let index = levelProgress.firstIndex(where: { $0.gameType == gameType && $0.difficulty == difficulty && $0.level == level }) {
            let wasCompleted = levelProgress[index].isCompleted
            levelProgress[index].isCompleted = true
            levelProgress[index].attempts += 1
            if score > levelProgress[index].bestScore {
                levelProgress[index].bestScore = score
            }
            
            statistics.totalAttempts += 1
            statistics.successfulAttempts += 1
            
            if !wasCompleted {
                statistics.totalLevelsCompleted += 1
                // Award fragment
                let fragmentSource = "\(gameType.rawValue) - \(difficulty.rawValue) Level \(level)"
                fragments.append(Fragment(earnedFrom: fragmentSource))
            }
        }
    }
    
    func recordFailedAttempt(gameType: GameType, difficulty: Difficulty, level: Int) {
        if let index = levelProgress.firstIndex(where: { $0.gameType == gameType && $0.difficulty == difficulty && $0.level == level }) {
            levelProgress[index].attempts += 1
            statistics.totalAttempts += 1
        }
    }
    
    func getCompletedLevelsCount(for gameType: GameType, difficulty: Difficulty) -> Int {
        levelProgress.filter { $0.gameType == gameType && $0.difficulty == difficulty && $0.isCompleted }.count
    }
    
    func getTotalCompletedLevels() -> Int {
        levelProgress.filter { $0.isCompleted }.count
    }
    
    func resetAllProgress() {
        hasCompletedOnboarding = false
        levelProgress = []
        fragments = []
        statistics = GameStatistics()
        initializeLevelProgress()
    }
    
    // MARK: - Persistence
    private func save() {
        let data = ProgressData(
            hasCompletedOnboarding: hasCompletedOnboarding,
            levelProgress: levelProgress,
            fragments: fragments,
            statistics: statistics
        )
        if let encoded = try? JSONEncoder().encode(data) {
            UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
        }
    }
    
    private func load() {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey),
              let decoded = try? JSONDecoder().decode(ProgressData.self, from: data) else {
            return
        }
        hasCompletedOnboarding = decoded.hasCompletedOnboarding
        levelProgress = decoded.levelProgress
        fragments = decoded.fragments
        statistics = decoded.statistics
    }
}

// MARK: - Progress Data Container
private struct ProgressData: Codable {
    let hasCompletedOnboarding: Bool
    let levelProgress: [LevelProgress]
    let fragments: [Fragment]
    let statistics: GameStatistics
}

