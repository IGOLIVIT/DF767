//
//  ContentView.swift
//  DF767
//
//  Created by IGOR on 11/12/2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var progressManager = GameProgressManager.shared
    @State private var showContent = false
    
    var body: some View {
        ZStack {
            Color("PrimaryBackground")
                .ignoresSafeArea()
            
            if showContent {
                if progressManager.hasCompletedOnboarding {
                    MainMenuView(progressManager: progressManager)
                        .transition(.opacity)
                } else {
                    OnboardingView(progressManager: progressManager)
                        .transition(.opacity)
                }
            } else {
                // Splash/Loading screen
                SplashView()
            }
        }
        .onAppear {
            // Brief splash delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                withAnimation(.easeInOut(duration: 0.5)) {
                    showContent = true
                }
            }
        }
    }
}

// MARK: - Splash View
struct SplashView: View {
    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0
    
    var body: some View {
        ZStack {
            Color("PrimaryBackground")
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Animated logo/icon
                ZStack {
                    // Outer rings
                    ForEach(0..<3) { i in
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color("PrimaryAccent").opacity(0.3 - Double(i) * 0.1),
                                        Color("SecondaryAccent").opacity(0.2 - Double(i) * 0.05)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 2
                            )
                            .frame(width: CGFloat(80 + i * 30), height: CGFloat(80 + i * 30))
                            .scaleEffect(scale)
                    }
                    
                    // Center fragment
                    FragmentGlowView()
                        .scaleEffect(0.8)
                }
                .opacity(opacity)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                scale = 1.0
                opacity = 1.0
            }
        }
    }
}

#Preview {
    ContentView()
}
