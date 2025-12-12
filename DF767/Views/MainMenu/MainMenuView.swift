//
//  MainMenuView.swift
//  DF767
//

import SwiftUI

struct MainMenuView: View {
    @ObservedObject var progressManager: GameProgressManager
    @State private var showMiniGames = false
    @State private var showFragments = false
    @State private var showSettings = false
    @State private var appeared = false
    
    var body: some View {
        NavigationView {
            ZStack {
                AnimatedBackgroundView(shapeCount: 10)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        Spacer()
                            .frame(height: 60)
                        
                        // Header with fragment count
                        headerView
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : -20)
                        
                        Spacer()
                            .frame(height: 20)
                        
                        // Main menu buttons
                        VStack(spacing: 16) {
                            MenuButton(
                                title: "Mini-Games",
                                subtitle: "Test your reflexes and focus",
                                iconName: "gamecontroller.fill",
                                isPrimary: true
                            ) {
                                showMiniGames = true
                            }
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 30)
                            .animation(.easeOut(duration: 0.5).delay(0.1), value: appeared)
                            
                            MenuButton(
                                title: "Fragments Collection",
                                subtitle: "\(progressManager.fragments.count) fragments earned",
                                iconName: "sparkles",
                                isPrimary: false
                            ) {
                                showFragments = true
                            }
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 30)
                            .animation(.easeOut(duration: 0.5).delay(0.2), value: appeared)
                            
                            MenuButton(
                                title: "Statistics",
                                subtitle: "\(progressManager.getTotalCompletedLevels()) levels completed",
                                iconName: "chart.bar.fill",
                                isPrimary: false
                            ) {
                                showSettings = true
                            }
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 30)
                            .animation(.easeOut(duration: 0.5).delay(0.3), value: appeared)
                            
                            MenuButton(
                                title: "Settings",
                                subtitle: "Preferences and reset",
                                iconName: "gearshape.fill",
                                isPrimary: false
                            ) {
                                showSettings = true
                            }
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 30)
                            .animation(.easeOut(duration: 0.5).delay(0.4), value: appeared)
                        }
                        .padding(.horizontal, 24)
                        
                        Spacer()
                            .frame(height: 40)
                    }
                }
            }
            .background(
                Group {
                    NavigationLink(destination: MiniGamesMenuView(progressManager: progressManager), isActive: $showMiniGames) { EmptyView() }
                    NavigationLink(destination: FragmentsCollectionView(progressManager: progressManager), isActive: $showFragments) { EmptyView() }
                    NavigationLink(destination: SettingsView(progressManager: progressManager), isActive: $showSettings) { EmptyView() }
                }
            )
        }
        .navigationViewStyle(.stack)
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                appeared = true
            }
        }
    }
    
    private var headerView: some View {
        VStack(spacing: 16) {
            // Fragment display
            HStack(spacing: 12) {
                FragmentIcon(size: 32)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Fragments")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.6))
                    
                    Text("\(progressManager.fragments.count)")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(Color("PrimaryAccent"))
                }
                
                Spacer()
                
                // Progress indicator
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Progress")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.6))
                    
                    Text("\(progressManager.getTotalCompletedLevels())/27")
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .foregroundColor(Color.white)
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                    )
            )
            .padding(.horizontal, 24)
        }
    }
}

// MARK: - Menu Button
struct MenuButton: View {
    let title: String
    let subtitle: String
    let iconName: String
    let isPrimary: Bool
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    Circle()
                        .fill(
                            isPrimary ?
                            Color("PrimaryAccent").opacity(0.2) :
                            Color.white.opacity(0.1)
                        )
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: iconName)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(isPrimary ? Color("PrimaryAccent") : Color.white)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text(subtitle)
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.5))
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color.white.opacity(0.3))
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        isPrimary ?
                        LinearGradient(
                            colors: [
                                Color("PrimaryAccent").opacity(0.15),
                                Color("SecondaryAccent").opacity(0.1)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ) :
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.08),
                                Color.white.opacity(0.05)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                isPrimary ?
                                Color("PrimaryAccent").opacity(0.3) :
                                Color.white.opacity(0.1),
                                lineWidth: 1
                            )
                    )
            )
            .scaleEffect(isPressed ? 0.98 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = true
                    }
                }
                .onEnded { _ in
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = false
                    }
                }
        )
    }
}

#Preview {
    MainMenuView(progressManager: GameProgressManager.shared)
}

