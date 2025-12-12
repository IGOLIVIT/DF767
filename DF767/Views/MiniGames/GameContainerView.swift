//
//  GameContainerView.swift
//  DF767
//

import SwiftUI

struct GameContainerView: View {
    let gameType: GameType
    let difficulty: Difficulty
    @ObservedObject var progressManager: GameProgressManager
    @Environment(\.dismiss) var dismiss
    
    @State private var currentLevel: Int = 1
    @State private var showLevelComplete = false
    @State private var showGameOver = false
    @State private var earnedFragment = false
    @State private var gameKey = UUID()
    
    var body: some View {
        ZStack {
            Color("PrimaryBackground")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                GameHeader(
                    gameType: gameType,
                    difficulty: difficulty,
                    currentLevel: currentLevel,
                    onBack: { dismiss() }
                )
                
                // Game content
                Group {
                    switch gameType {
                    case .pathShiftReflex:
                        PathShiftReflexGame(
                            difficulty: difficulty,
                            level: currentLevel,
                            onComplete: handleLevelComplete,
                            onFail: handleGameOver
                        )
                        .id(gameKey)
                    case .fusionTilesSequence:
                        FusionTilesSequenceGame(
                            difficulty: difficulty,
                            level: currentLevel,
                            onComplete: handleLevelComplete,
                            onFail: handleGameOver
                        )
                        .id(gameKey)
                    case .rhythmOfMovingLines:
                        RhythmOfMovingLinesGame(
                            difficulty: difficulty,
                            level: currentLevel,
                            onComplete: handleLevelComplete,
                            onFail: handleGameOver
                        )
                        .id(gameKey)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            
            // Level complete overlay
            if showLevelComplete {
                LevelCompleteOverlay(
                    level: currentLevel,
                    earnedFragment: earnedFragment,
                    hasNextLevel: currentLevel < 3,
                    onContinue: continueToNextLevel,
                    onExit: { dismiss() }
                )
            }
            
            // Game over overlay
            if showGameOver {
                GameOverOverlay(
                    level: currentLevel,
                    onRetry: retryLevel,
                    onExit: { dismiss() }
                )
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            findNextUncompletedLevel()
        }
    }
    
    private func findNextUncompletedLevel() {
        for level in 1...3 {
            if let progress = progressManager.getProgress(for: gameType, difficulty: difficulty, level: level),
               !progress.isCompleted {
                currentLevel = level
                return
            }
        }
        currentLevel = 1
    }
    
    private func handleLevelComplete(score: Int) {
        let wasCompleted = progressManager.getProgress(for: gameType, difficulty: difficulty, level: currentLevel)?.isCompleted ?? false
        earnedFragment = !wasCompleted
        progressManager.completeLevel(gameType: gameType, difficulty: difficulty, level: currentLevel, score: score)
        
        withAnimation(.spring(response: 0.5)) {
            showLevelComplete = true
        }
    }
    
    private func handleGameOver() {
        progressManager.recordFailedAttempt(gameType: gameType, difficulty: difficulty, level: currentLevel)
        withAnimation(.spring(response: 0.5)) {
            showGameOver = true
        }
    }
    
    private func continueToNextLevel() {
        showLevelComplete = false
        if currentLevel < 3 {
            currentLevel += 1
        }
        gameKey = UUID()
    }
    
    private func retryLevel() {
        showGameOver = false
        gameKey = UUID()
    }
}

// MARK: - Game Header
struct GameHeader: View {
    let gameType: GameType
    let difficulty: Difficulty
    let currentLevel: Int
    let onBack: () -> Void
    
    var body: some View {
        HStack {
            Button(action: onBack) {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                    Text("Exit")
                        .font(.system(size: 16, weight: .medium))
                }
                .foregroundColor(Color("PrimaryAccent"))
            }
            
            Spacer()
            
            VStack(spacing: 2) {
                Text(gameType.rawValue)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                
                Text("\(difficulty.rawValue) • Level \(currentLevel)")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(difficulty.color)
            }
            
            Spacer()
            
            // Balance spacing
            HStack(spacing: 6) {
                Image(systemName: "chevron.left")
                Text("Exit")
            }
            .font(.system(size: 16))
            .foregroundColor(.clear)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color("PrimaryBackground"))
    }
}

// MARK: - Level Complete Overlay
struct LevelCompleteOverlay: View {
    let level: Int
    let earnedFragment: Bool
    let hasNextLevel: Bool
    let onContinue: () -> Void
    let onExit: () -> Void
    
    @State private var appeared = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Success icon
                ZStack {
                    Circle()
                        .fill(Color("PrimaryAccent").opacity(0.2))
                        .frame(width: 100, height: 100)
                        .scaleEffect(appeared ? 1.2 : 0.8)
                    
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(Color("PrimaryAccent"))
                        .scaleEffect(appeared ? 1 : 0.5)
                }
                
                VStack(spacing: 8) {
                    Text("Level Complete!")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("Level \(level) finished successfully")
                        .font(.system(size: 16, weight: .regular, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.6))
                }
                
                // Fragment earned
                if earnedFragment {
                    HStack(spacing: 12) {
                        FragmentIcon(size: 28)
                        
                        Text("+1 Fragment")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundColor(Color("PrimaryAccent"))
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color("PrimaryAccent").opacity(0.15))
                    )
                }
                
                VStack(spacing: 12) {
                    if hasNextLevel {
                        Button(action: onContinue) {
                            Text("Continue")
                                .font(.system(size: 17, weight: .semibold, design: .rounded))
                                .foregroundColor(Color("PrimaryBackground"))
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(Color("PrimaryAccent"))
                                )
                        }
                    }
                    
                    Button(action: onExit) {
                        Text(hasNextLevel ? "Exit" : "Finish")
                            .font(.system(size: 17, weight: .medium, design: .rounded))
                            .foregroundColor(hasNextLevel ? Color.white.opacity(0.7) : Color("PrimaryBackground"))
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(hasNextLevel ? Color.white.opacity(0.1) : Color("PrimaryAccent"))
                            )
                    }
                }
                .padding(.horizontal, 32)
            }
            .padding(32)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 30)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5)) {
                appeared = true
            }
        }
    }
}

// MARK: - Game Over Overlay
struct GameOverOverlay: View {
    let level: Int
    let onRetry: () -> Void
    let onExit: () -> Void
    
    @State private var appeared = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Fail icon
                ZStack {
                    Circle()
                        .fill(Color("SecondaryAccent").opacity(0.2))
                        .frame(width: 100, height: 100)
                        .scaleEffect(appeared ? 1.2 : 0.8)
                    
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(Color("SecondaryAccent"))
                        .scaleEffect(appeared ? 1 : 0.5)
                }
                
                VStack(spacing: 8) {
                    Text("Try Again")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("Level \(level) not completed")
                        .font(.system(size: 16, weight: .regular, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.6))
                }
                
                VStack(spacing: 12) {
                    Button(action: onRetry) {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.system(size: 16, weight: .semibold))
                            Text("Retry")
                                .font(.system(size: 17, weight: .semibold, design: .rounded))
                        }
                        .foregroundColor(Color("PrimaryBackground"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color("PrimaryAccent"))
                        )
                    }
                    
                    Button(action: onExit) {
                        Text("Exit")
                            .font(.system(size: 17, weight: .medium, design: .rounded))
                            .foregroundColor(Color.white.opacity(0.7))
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color.white.opacity(0.1))
                            )
                    }
                }
                .padding(.horizontal, 32)
            }
            .padding(32)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 30)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5)) {
                appeared = true
            }
        }
    }
}

#Preview {
    GameContainerView(
        gameType: .pathShiftReflex,
        difficulty: .easy,
        progressManager: GameProgressManager.shared
    )
}

