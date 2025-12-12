//
//  OnboardingView.swift
//  DF767
//

import SwiftUI

struct OnboardingView: View {
    @ObservedObject var progressManager: GameProgressManager
    @State private var currentPage = 0
    @State private var isTransitioning = false
    
    private let pages = [
        OnboardingPage(
            title: "Pathways shift. Patterns evolve.",
            subtitle: "Navigate through dynamic environments where every moment brings change."
        ),
        OnboardingPage(
            title: "Your focus shapes the route ahead.",
            subtitle: "Master timing, recognize patterns, and react with precision."
        ),
        OnboardingPage(
            title: "Step into the world of changing paths.",
            subtitle: "Begin your journey through shifting challenges."
        )
    ]
    
    var body: some View {
        ZStack {
            // Animated background
            OnboardingBackground(pageIndex: currentPage)
            
            VStack(spacing: 0) {
                Spacer()
                
                // Content
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(page: pages[index], pageIndex: index)
                            .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .frame(height: 300)
                
                // Page indicators
                HStack(spacing: 12) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Circle()
                            .fill(currentPage == index ? Color("PrimaryAccent") : Color.white.opacity(0.3))
                            .frame(width: 10, height: 10)
                            .scaleEffect(currentPage == index ? 1.2 : 1.0)
                            .animation(.spring(response: 0.3), value: currentPage)
                    }
                }
                .padding(.top, 30)
                
                Spacer()
                    .frame(height: 60)
                
                // Buttons
                VStack(spacing: 16) {
                    if currentPage == pages.count - 1 {
                        Button(action: completeOnboarding) {
                            Text("Start")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                                .foregroundColor(Color("PrimaryBackground"))
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color("PrimaryAccent"))
                                )
                        }
                        .scaleEffect(isTransitioning ? 0.95 : 1.0)
                        .opacity(isTransitioning ? 0.8 : 1.0)
                    } else {
                        Button(action: nextPage) {
                            HStack {
                                Text("Continue")
                                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                            .foregroundColor(Color("PrimaryBackground"))
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color("PrimaryAccent"))
                            )
                        }
                    }
                    
                    if currentPage < pages.count - 1 {
                        Button(action: skipToEnd) {
                            Text("Skip")
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                .foregroundColor(Color.white.opacity(0.6))
                        }
                    }
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 50)
            }
        }
    }
    
    private func nextPage() {
        withAnimation(.easeInOut(duration: 0.3)) {
            currentPage += 1
        }
    }
    
    private func skipToEnd() {
        withAnimation(.easeInOut(duration: 0.3)) {
            currentPage = pages.count - 1
        }
    }
    
    private func completeOnboarding() {
        isTransitioning = true
        withAnimation(.easeInOut(duration: 0.2)) {
            // Button press feedback
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation(.easeInOut(duration: 0.5)) {
                progressManager.hasCompletedOnboarding = true
            }
        }
    }
}

// MARK: - Onboarding Page Model
struct OnboardingPage {
    let title: String
    let subtitle: String
}

// MARK: - Onboarding Page View
struct OnboardingPageView: View {
    let page: OnboardingPage
    let pageIndex: Int
    @State private var appeared = false
    
    var body: some View {
        VStack(spacing: 24) {
            // Abstract illustration
            OnboardingIllustration(pageIndex: pageIndex)
                .frame(width: 150, height: 150)
                .opacity(appeared ? 1 : 0)
                .scaleEffect(appeared ? 1 : 0.8)
            
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 20)
                
                Text(page.subtitle)
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 20)
            }
            .padding(.horizontal, 32)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.1)) {
                appeared = true
            }
        }
        .onDisappear {
            appeared = false
        }
    }
}

// MARK: - Onboarding Illustration
struct OnboardingIllustration: View {
    let pageIndex: Int
    @State private var animating = false
    
    var body: some View {
        ZStack {
            // Background glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color("PrimaryAccent").opacity(0.3),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 20,
                        endRadius: 80
                    )
                )
                .scaleEffect(animating ? 1.2 : 1.0)
            
            // Illustration based on page
            switch pageIndex {
            case 0:
                // Shifting paths
                ShiftingPathsIllustration()
            case 1:
                // Focus target
                FocusTargetIllustration()
            default:
                // Journey start
                JourneyStartIllustration()
            }
        }
        .onAppear {
            withAnimation(
                Animation.easeInOut(duration: 2)
                    .repeatForever(autoreverses: true)
            ) {
                animating = true
            }
        }
    }
}

// MARK: - Shifting Paths Illustration
struct ShiftingPathsIllustration: View {
    @State private var shift: CGFloat = 0
    
    var body: some View {
        ZStack {
            ForEach(0..<5) { i in
                RoundedRectangle(cornerRadius: 4)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color("PrimaryAccent"),
                                Color("SecondaryAccent")
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: 60, height: 8)
                    .offset(x: sin(Double(i) + shift) * 20, y: CGFloat(i - 2) * 20)
            }
        }
        .onAppear {
            withAnimation(
                Animation.easeInOut(duration: 2)
                    .repeatForever(autoreverses: true)
            ) {
                shift = .pi
            }
        }
    }
}

// MARK: - Focus Target Illustration
struct FocusTargetIllustration: View {
    @State private var scale: CGFloat = 1
    
    var body: some View {
        ZStack {
            ForEach(0..<3) { i in
                Circle()
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color("PrimaryAccent"),
                                Color("SecondaryAccent")
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 3
                    )
                    .frame(width: CGFloat(40 + i * 30), height: CGFloat(40 + i * 30))
                    .scaleEffect(scale - CGFloat(i) * 0.05)
            }
            
            Circle()
                .fill(Color("PrimaryAccent"))
                .frame(width: 20, height: 20)
        }
        .onAppear {
            withAnimation(
                Animation.easeInOut(duration: 1.5)
                    .repeatForever(autoreverses: true)
            ) {
                scale = 1.1
            }
        }
    }
}

// MARK: - Journey Start Illustration
struct JourneyStartIllustration: View {
    @State private var progress: CGFloat = 0
    
    var body: some View {
        ZStack {
            // Path
            Path { path in
                path.move(to: CGPoint(x: 75, y: 130))
                path.addCurve(
                    to: CGPoint(x: 75, y: 20),
                    control1: CGPoint(x: 20, y: 100),
                    control2: CGPoint(x: 130, y: 50)
                )
            }
            .trim(from: 0, to: progress)
            .stroke(
                LinearGradient(
                    colors: [Color("SecondaryAccent"), Color("PrimaryAccent")],
                    startPoint: .bottom,
                    endPoint: .top
                ),
                style: StrokeStyle(lineWidth: 4, lineCap: .round)
            )
            .frame(width: 150, height: 150)
            
            // Destination marker
            Diamond()
                .fill(Color("PrimaryAccent"))
                .frame(width: 24, height: 24)
                .offset(y: -55)
                .opacity(progress > 0.8 ? 1 : 0)
                .scaleEffect(progress > 0.8 ? 1 : 0.5)
            
            // Start point
            Circle()
                .fill(Color("SecondaryAccent"))
                .frame(width: 16, height: 16)
                .offset(y: 55)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.5)) {
                progress = 1
            }
        }
    }
}

#Preview {
    OnboardingView(progressManager: GameProgressManager.shared)
}

