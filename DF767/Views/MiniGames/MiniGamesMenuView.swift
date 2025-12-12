//
//  MiniGamesMenuView.swift
//  DF767
//

import SwiftUI

struct MiniGamesMenuView: View {
    @ObservedObject var progressManager: GameProgressManager
    @Environment(\.dismiss) var dismiss
    @State private var appeared = false
    
    var body: some View {
        ZStack {
            AnimatedBackgroundView(shapeCount: 6)
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    Spacer()
                        .frame(height: 20)
                    
                    ForEach(Array(GameType.allCases.enumerated()), id: \.element) { index, gameType in
                        GameCard(gameType: gameType, progressManager: progressManager)
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 30)
                            .animation(.easeOut(duration: 0.5).delay(Double(index) * 0.1), value: appeared)
                    }
                    
                    Spacer()
                        .frame(height: 40)
                }
                .padding(.horizontal, 20)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    HStack(spacing: 6) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Back")
                            .font(.system(size: 17, weight: .regular))
                    }
                    .foregroundColor(Color("PrimaryAccent"))
                }
            }
            
            ToolbarItem(placement: .principal) {
                Text("Mini-Games")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) {
                appeared = true
            }
        }
    }
}

// MARK: - Game Card
struct GameCard: View {
    let gameType: GameType
    @ObservedObject var progressManager: GameProgressManager
    @State private var selectedDifficulty: Difficulty = .easy
    @State private var showGame = false
    @State private var isExpanded = false
    
    var completedLevels: Int {
        progressManager.getCompletedLevelsCount(for: gameType, difficulty: selectedDifficulty)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            Button(action: { withAnimation(.spring(response: 0.3)) { isExpanded.toggle() } }) {
                HStack(spacing: 16) {
                    // Icon
                    ZStack {
                        RoundedRectangle(cornerRadius: 14)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color("PrimaryAccent").opacity(0.3),
                                        Color("SecondaryAccent").opacity(0.2)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 56, height: 56)
                        
                        Image(systemName: gameType.iconName)
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(Color("PrimaryAccent"))
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(gameType.rawValue)
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text(gameType.description)
                            .font(.system(size: 13, weight: .regular, design: .rounded))
                            .foregroundColor(Color.white.opacity(0.5))
                            .lineLimit(2)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.down")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color.white.opacity(0.4))
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                }
                .padding(20)
            }
            .buttonStyle(PlainButtonStyle())
            
            if isExpanded {
                VStack(spacing: 16) {
                    Divider()
                        .background(Color.white.opacity(0.1))
                        .padding(.horizontal, 20)
                    
                    // Difficulty selector
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Difficulty")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(Color.white.opacity(0.6))
                            .padding(.horizontal, 20)
                        
                        HStack(spacing: 12) {
                            ForEach(Difficulty.allCases, id: \.self) { difficulty in
                                DifficultyButton(
                                    difficulty: difficulty,
                                    isSelected: selectedDifficulty == difficulty,
                                    completedLevels: progressManager.getCompletedLevelsCount(for: gameType, difficulty: difficulty)
                                ) {
                                    withAnimation(.spring(response: 0.3)) {
                                        selectedDifficulty = difficulty
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Level progress
                    HStack(spacing: 8) {
                        ForEach(1...3, id: \.self) { level in
                            let isCompleted = progressManager.getProgress(for: gameType, difficulty: selectedDifficulty, level: level)?.isCompleted ?? false
                            LevelIndicator(level: level, isCompleted: isCompleted)
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // Start button
                    Button(action: { showGame = true }) {
                        HStack {
                            Text("Start")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                            Image(systemName: "play.fill")
                                .font(.system(size: 14, weight: .semibold))
                        }
                        .foregroundColor(Color("PrimaryBackground"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color("PrimaryAccent"))
                        )
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
        .background(
            NavigationLink(
                destination: GameContainerView(
                    gameType: gameType,
                    difficulty: selectedDifficulty,
                    progressManager: progressManager
                ),
                isActive: $showGame
            ) { EmptyView() }
        )
    }
}

// MARK: - Difficulty Button
struct DifficultyButton: View {
    let difficulty: Difficulty
    let isSelected: Bool
    let completedLevels: Int
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Text(difficulty.rawValue)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(isSelected ? Color("PrimaryBackground") : Color.white.opacity(0.8))
                
                Text("\(completedLevels)/3")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(isSelected ? Color("PrimaryBackground").opacity(0.7) : Color.white.opacity(0.4))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? difficulty.color : Color.white.opacity(0.08))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Level Indicator
struct LevelIndicator: View {
    let level: Int
    let isCompleted: Bool
    
    var body: some View {
        HStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(isCompleted ? Color("PrimaryAccent").opacity(0.2) : Color.white.opacity(0.05))
                    .frame(width: 32, height: 32)
                
                if isCompleted {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color("PrimaryAccent"))
                } else {
                    Text("\(level)")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.4))
                }
            }
            
            Text("Level \(level)")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundColor(isCompleted ? Color("PrimaryAccent") : Color.white.opacity(0.5))
            
            Spacer()
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.white.opacity(0.04))
        )
    }
}

#Preview {
    NavigationView {
        MiniGamesMenuView(progressManager: GameProgressManager.shared)
    }
    .navigationViewStyle(.stack)
}

