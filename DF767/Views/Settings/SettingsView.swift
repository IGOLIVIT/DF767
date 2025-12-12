//
//  SettingsView.swift
//  DF767
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var progressManager: GameProgressManager
    @Environment(\.dismiss) var dismiss
    @State private var appeared = false
    @State private var showResetConfirmation = false
    
    var body: some View {
        ZStack {
            AnimatedBackgroundView(shapeCount: 5)
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    Spacer()
                        .frame(height: 20)
                    
                    // Statistics section
                    statisticsSection
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 20)
                    
                    // Reset section
                    resetSection
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 20)
                        .animation(.easeOut(duration: 0.5).delay(0.1), value: appeared)
                    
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
                Text("Settings")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
            }
        }
        .alert("Reset All Progress", isPresented: $showResetConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                progressManager.resetAllProgress()
            }
        } message: {
            Text("This will reset all your progress including completed levels, earned fragments, and statistics. This action cannot be undone.")
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) {
                appeared = true
            }
        }
    }
    
    // MARK: - Statistics Section
    private var statisticsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(Color("PrimaryAccent"))
                
                Text("Statistics")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            
            VStack(spacing: 0) {
                StatisticRow(
                    icon: "flag.checkered",
                    title: "Levels Completed",
                    value: "\(progressManager.statistics.totalLevelsCompleted)",
                    subtitle: "out of 27 total"
                )
                
                Divider()
                    .background(Color.white.opacity(0.1))
                
                StatisticRow(
                    icon: "arrow.clockwise",
                    title: "Total Attempts",
                    value: "\(progressManager.statistics.totalAttempts)",
                    subtitle: "across all games"
                )
                
                Divider()
                    .background(Color.white.opacity(0.1))
                
                StatisticRow(
                    icon: "checkmark.circle",
                    title: "Successful Attempts",
                    value: "\(progressManager.statistics.successfulAttempts)",
                    subtitle: "\(String(format: "%.1f", progressManager.statistics.successRate))% success rate"
                )
                
                Divider()
                    .background(Color.white.opacity(0.1))
                
                StatisticRow(
                    icon: "sparkles",
                    title: "Fragments Earned",
                    value: "\(progressManager.fragments.count)",
                    subtitle: "collected treasures"
                )
            }
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white.opacity(0.06))
            )
            
            // Per-game stats
            gameStatsSection
        }
    }
    
    // MARK: - Game Stats Section
    private var gameStatsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Progress by Game")
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundColor(Color.white.opacity(0.8))
            
            ForEach(GameType.allCases, id: \.self) { gameType in
                GameStatCard(gameType: gameType, progressManager: progressManager)
            }
        }
    }
    
    // MARK: - Reset Section
    private var resetSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(Color("SecondaryAccent"))
                
                Text("Reset")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            
            Button(action: { showResetConfirmation = true }) {
                HStack {
                    Image(systemName: "trash")
                        .font(.system(size: 18, weight: .semibold))
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Reset All Progress")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                        
                        Text("Clear all data and start fresh")
                            .font(.system(size: 13, weight: .regular, design: .rounded))
                            .foregroundColor(Color.white.opacity(0.5))
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color.white.opacity(0.3))
                }
                .foregroundColor(Color("SecondaryAccent"))
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color("SecondaryAccent").opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color("SecondaryAccent").opacity(0.3), lineWidth: 1)
                        )
                )
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
}

// MARK: - Statistic Row
struct StatisticRow: View {
    let icon: String
    let title: String
    let value: String
    let subtitle: String
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color("PrimaryAccent").opacity(0.15))
                    .frame(width: 44, height: 44)
                
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color("PrimaryAccent"))
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundColor(.white)
                
                Text(subtitle)
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.4))
            }
            
            Spacer()
            
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(Color("PrimaryAccent"))
        }
        .padding(16)
    }
}

// MARK: - Game Stat Card
struct GameStatCard: View {
    let gameType: GameType
    @ObservedObject var progressManager: GameProgressManager
    
    private var totalCompleted: Int {
        var count = 0
        for difficulty in Difficulty.allCases {
            count += progressManager.getCompletedLevelsCount(for: gameType, difficulty: difficulty)
        }
        return count
    }
    
    private var progress: CGFloat {
        CGFloat(totalCompleted) / 9.0
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: gameType.iconName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Color("PrimaryAccent"))
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 6) {
                Text(gameType.rawValue)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.white.opacity(0.1))
                            .frame(height: 6)
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                LinearGradient(
                                    colors: [Color("PrimaryAccent"), Color("SecondaryAccent")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geometry.size.width * progress, height: 6)
                    }
                }
                .frame(height: 6)
            }
            
            Text("\(totalCompleted)/9")
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(Color.white.opacity(0.6))
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.06))
        )
    }
}

#Preview {
    NavigationView {
        SettingsView(progressManager: GameProgressManager.shared)
    }
    .navigationViewStyle(.stack)
}

