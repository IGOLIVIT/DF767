//
//  FragmentsCollectionView.swift
//  DF767
//

import SwiftUI

struct FragmentsCollectionView: View {
    @ObservedObject var progressManager: GameProgressManager
    @Environment(\.dismiss) var dismiss
    @State private var appeared = false
    
    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {
        ZStack {
            AnimatedBackgroundView(shapeCount: 6)
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    Spacer()
                        .frame(height: 20)
                    
                    // Header stats
                    headerStats
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : -20)
                    
                    // Progress section
                    progressSection
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 20)
                        .animation(.easeOut(duration: 0.5).delay(0.1), value: appeared)
                    
                    // Fragments grid
                    fragmentsGrid
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 20)
                        .animation(.easeOut(duration: 0.5).delay(0.2), value: appeared)
                    
                    // Level completion status
                    levelCompletionSection
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 20)
                        .animation(.easeOut(duration: 0.5).delay(0.3), value: appeared)
                    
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
                Text("Fragments")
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
    
    // MARK: - Header Stats
    private var headerStats: some View {
        HStack(spacing: 20) {
            // Total fragments
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(Color("PrimaryAccent").opacity(0.15))
                        .frame(width: 70, height: 70)
                    
                    FragmentGlowView()
                        .scaleEffect(0.6)
                }
                
                Text("\(progressManager.fragments.count)")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(Color("PrimaryAccent"))
                
                Text("Total Fragments")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.6))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(Color("PrimaryAccent").opacity(0.2), lineWidth: 1)
                    )
            )
        }
    }
    
    // MARK: - Progress Section
    private var progressSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Collection Progress")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                // Progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.white.opacity(0.1))
                            .frame(height: 12)
                        
                        RoundedRectangle(cornerRadius: 8)
                            .fill(
                                LinearGradient(
                                    colors: [Color("PrimaryAccent"), Color("SecondaryAccent")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geometry.size.width * progressPercentage, height: 12)
                    }
                }
                .frame(height: 12)
                
                HStack {
                    Text("\(progressManager.getTotalCompletedLevels()) of 27 levels completed")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.6))
                    
                    Spacer()
                    
                    Text("\(Int(progressPercentage * 100))%")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(Color("PrimaryAccent"))
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white.opacity(0.06))
            )
        }
    }
    
    private var progressPercentage: CGFloat {
        CGFloat(progressManager.getTotalCompletedLevels()) / 27.0
    }
    
    // MARK: - Fragments Grid
    private var fragmentsGrid: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Your Fragments")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
            
            if progressManager.fragments.isEmpty {
                // Empty state
                VStack(spacing: 16) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 40))
                        .foregroundColor(Color.white.opacity(0.3))
                    
                    Text("Complete levels to earn fragments")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.5))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.white.opacity(0.04))
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color.white.opacity(0.08), lineWidth: 1)
                        )
                )
            } else {
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(Array(progressManager.fragments.enumerated()), id: \.element.id) { index, fragment in
                        FragmentCell(fragment: fragment, index: index)
                    }
                    
                    // Empty slots for remaining
                    ForEach(0..<(27 - progressManager.fragments.count), id: \.self) { index in
                        EmptyFragmentCell()
                    }
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.white.opacity(0.04))
                )
            }
        }
    }
    
    // MARK: - Level Completion Section
    private var levelCompletionSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Completion by Game")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                ForEach(GameType.allCases, id: \.self) { gameType in
                    GameCompletionRow(gameType: gameType, progressManager: progressManager)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white.opacity(0.06))
            )
        }
    }
}

// MARK: - Fragment Cell
struct FragmentCell: View {
    let fragment: Fragment
    let index: Int
    @State private var glowing = false
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(Color("PrimaryAccent").opacity(0.1))
                    .frame(width: 60, height: 60)
                    .scaleEffect(glowing ? 1.1 : 1.0)
                
                FragmentIcon(size: 32, isEarned: true)
            }
            
            Text("#\(index + 1)")
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(Color.white.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .onAppear {
            withAnimation(
                Animation.easeInOut(duration: 1.5)
                    .repeatForever(autoreverses: true)
                    .delay(Double(index) * 0.1)
            ) {
                glowing = true
            }
        }
    }
}

// MARK: - Empty Fragment Cell
struct EmptyFragmentCell: View {
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.05))
                    .frame(width: 60, height: 60)
                
                FragmentIcon(size: 32, isEarned: false)
            }
            
            Text("?")
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(Color.white.opacity(0.2))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
    }
}

// MARK: - Game Completion Row
struct GameCompletionRow: View {
    let gameType: GameType
    @ObservedObject var progressManager: GameProgressManager
    
    private var completedCount: Int {
        var count = 0
        for difficulty in Difficulty.allCases {
            count += progressManager.getCompletedLevelsCount(for: gameType, difficulty: difficulty)
        }
        return count
    }
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: gameType.iconName)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Color("PrimaryAccent"))
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(gameType.rawValue)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                
                Text("\(completedCount)/9 levels")
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.5))
            }
            
            Spacer()
            
            // Difficulty indicators
            HStack(spacing: 8) {
                ForEach(Difficulty.allCases, id: \.self) { difficulty in
                    let completed = progressManager.getCompletedLevelsCount(for: gameType, difficulty: difficulty)
                    DifficultyIndicator(difficulty: difficulty, completed: completed, total: 3)
                }
            }
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Difficulty Indicator
struct DifficultyIndicator: View {
    let difficulty: Difficulty
    let completed: Int
    let total: Int
    
    var body: some View {
        VStack(spacing: 4) {
            Text(String(difficulty.rawValue.prefix(1)))
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundColor(completed == total ? difficulty.color : Color.white.opacity(0.4))
            
            HStack(spacing: 2) {
                ForEach(0..<total, id: \.self) { i in
                    Circle()
                        .fill(i < completed ? difficulty.color : Color.white.opacity(0.15))
                        .frame(width: 6, height: 6)
                }
            }
        }
    }
}

#Preview {
    NavigationView {
        FragmentsCollectionView(progressManager: GameProgressManager.shared)
    }
    .navigationViewStyle(.stack)
}

