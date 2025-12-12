//
//  PathShiftReflexGame.swift
//  DF767
//

import SwiftUI

struct PathShiftReflexGame: View {
    let difficulty: Difficulty
    let level: Int
    let onComplete: (Int) -> Void
    let onFail: () -> Void
    
    // Game state
    @State private var segments: [PathSegment] = []
    @State private var markerPosition: Int = 0
    @State private var highlightedSegment: Int = 0
    @State private var score: Int = 0
    @State private var mistakes: Int = 0
    @State private var isPlaying = false
    @State private var currentRound: Int = 0
    @State private var showCountdown = true
    @State private var countdownValue = 3
    @State private var markerScale: CGFloat = 1.0
    @State private var showFeedback: FeedbackType? = nil
    
    // Game parameters based on difficulty and level
    private var totalRounds: Int {
        switch difficulty {
        case .easy: return 8 + level * 2
        case .normal: return 12 + level * 2
        case .hard: return 16 + level * 2
        }
    }
    
    private var shiftSpeed: Double {
        switch difficulty {
        case .easy: return 1.5 - Double(level - 1) * 0.15
        case .normal: return 1.2 - Double(level - 1) * 0.15
        case .hard: return 0.9 - Double(level - 1) * 0.1
        }
    }
    
    private var maxMistakes: Int {
        switch difficulty {
        case .easy: return 5
        case .normal: return 4
        case .hard: return 3
        }
    }
    
    private var segmentCount: Int { 5 }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color("PrimaryBackground")
                
                VStack(spacing: 20) {
                    // Stats bar
                    StatsBar(
                        score: score,
                        totalRounds: totalRounds,
                        currentRound: currentRound,
                        mistakes: mistakes,
                        maxMistakes: maxMistakes
                    )
                    .padding(.horizontal, 20)
                    
                    Spacer()
                    
                    // Game area
                    ZStack {
                        // Path segments
                        VStack(spacing: 8) {
                            ForEach(0..<segmentCount, id: \.self) { index in
                                PathSegmentView(
                                    segment: segments.indices.contains(index) ? segments[index] : PathSegment(),
                                    isHighlighted: index == highlightedSegment,
                                    width: geometry.size.width - 80
                                )
                            }
                        }
                        
                        // Player marker
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        Color("PrimaryAccent"),
                                        Color("PrimaryAccent").opacity(0.8)
                                    ],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: 20
                                )
                            )
                            .frame(width: 36, height: 36)
                            .shadow(color: Color("PrimaryAccent").opacity(0.5), radius: 10)
                            .scaleEffect(markerScale)
                            .offset(x: calculateMarkerOffset(for: markerPosition, width: geometry.size.width - 80))
                            .offset(y: CGFloat(highlightedSegment - segmentCount / 2) * 48)
                        
                        // Feedback overlay
                        if let feedback = showFeedback {
                            FeedbackView(type: feedback)
                                .transition(.scale.combined(with: .opacity))
                        }
                    }
                    .frame(height: CGFloat(segmentCount) * 48)
                    
                    Spacer()
                    
                    // Control buttons
                    HStack(spacing: 40) {
                        ControlButton(direction: .left) {
                            moveMarker(direction: -1)
                        }
                        
                        ControlButton(direction: .right) {
                            moveMarker(direction: 1)
                        }
                    }
                    .padding(.bottom, 40)
                    .opacity(isPlaying ? 1 : 0.3)
                    .disabled(!isPlaying)
                }
                
                // Countdown overlay
                if showCountdown {
                    CountdownOverlay(value: countdownValue)
                }
            }
        }
        .onAppear {
            setupGame()
            startCountdown()
        }
    }
    
    private func setupGame() {
        segments = (0..<segmentCount).map { _ in
            PathSegment(offset: Int.random(in: -1...1))
        }
        markerPosition = 0
        highlightedSegment = 0
    }
    
    private func startCountdown() {
        countdownValue = 3
        showCountdown = true
        
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            if countdownValue > 1 {
                countdownValue -= 1
            } else {
                timer.invalidate()
                showCountdown = false
                startGame()
            }
        }
    }
    
    private func startGame() {
        isPlaying = true
        currentRound = 0
        score = 0
        mistakes = 0
        nextRound()
    }
    
    private func nextRound() {
        guard currentRound < totalRounds else {
            endGame(success: true)
            return
        }
        
        currentRound += 1
        
        // Shift segments
        withAnimation(.easeInOut(duration: 0.3)) {
            for i in segments.indices {
                segments[i].offset = Int.random(in: -1...1)
            }
            highlightedSegment = Int.random(in: 0..<segmentCount)
        }
        
        // Schedule next check
        DispatchQueue.main.asyncAfter(deadline: .now() + shiftSpeed) {
            if isPlaying {
                checkAlignment()
            }
        }
    }
    
    private func moveMarker(direction: Int) {
        let newPosition = markerPosition + direction
        guard newPosition >= -1 && newPosition <= 1 else { return }
        
        withAnimation(.spring(response: 0.2)) {
            markerPosition = newPosition
            markerScale = 1.15
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation(.spring(response: 0.2)) {
                markerScale = 1.0
            }
        }
    }
    
    private func calculateMarkerOffset(for position: Int, width: CGFloat) -> CGFloat {
        let segmentWidth = width / 3
        return CGFloat(position) * segmentWidth
    }
    
    private func checkAlignment() {
        guard isPlaying else { return }
        
        let targetOffset = segments.indices.contains(highlightedSegment) ? segments[highlightedSegment].offset : 0
        
        if markerPosition == targetOffset {
            // Success
            score += 1
            showFeedbackAnimation(.success)
        } else {
            // Mistake
            mistakes += 1
            showFeedbackAnimation(.failure)
            
            if mistakes >= maxMistakes {
                endGame(success: false)
                return
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            nextRound()
        }
    }
    
    private func showFeedbackAnimation(_ type: FeedbackType) {
        withAnimation(.spring(response: 0.3)) {
            showFeedback = type
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            withAnimation(.easeOut(duration: 0.2)) {
                showFeedback = nil
            }
        }
    }
    
    private func endGame(success: Bool) {
        isPlaying = false
        if success {
            onComplete(score)
        } else {
            onFail()
        }
    }
}

// MARK: - Path Segment
struct PathSegment {
    var offset: Int = 0
}

// MARK: - Path Segment View
struct PathSegmentView: View {
    let segment: PathSegment
    let isHighlighted: Bool
    let width: CGFloat
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(
                    isHighlighted ?
                    LinearGradient(
                        colors: [
                            Color("PrimaryAccent").opacity(0.4),
                            Color("SecondaryAccent").opacity(0.3)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    ) :
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.1),
                            Color.white.opacity(0.05)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: width / 3, height: 40)
                .offset(x: CGFloat(segment.offset) * (width / 3))
            
            if isHighlighted {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color("PrimaryAccent"), lineWidth: 2)
                    .frame(width: width / 3, height: 40)
                    .offset(x: CGFloat(segment.offset) * (width / 3))
            }
        }
        .frame(width: width, height: 40)
    }
}

// MARK: - Stats Bar
struct StatsBar: View {
    let score: Int
    let totalRounds: Int
    let currentRound: Int
    let mistakes: Int
    let maxMistakes: Int
    
    var body: some View {
        HStack {
            // Score
            VStack(alignment: .leading, spacing: 2) {
                Text("Score")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.5))
                Text("\(score)")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(Color("PrimaryAccent"))
            }
            
            Spacer()
            
            // Progress
            VStack(spacing: 2) {
                Text("Round")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.5))
                Text("\(currentRound)/\(totalRounds)")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            // Mistakes
            VStack(alignment: .trailing, spacing: 2) {
                Text("Lives")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.5))
                HStack(spacing: 4) {
                    ForEach(0..<maxMistakes, id: \.self) { i in
                        Circle()
                            .fill(i < (maxMistakes - mistakes) ? Color("SecondaryAccent") : Color.white.opacity(0.2))
                            .frame(width: 12, height: 12)
                    }
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.06))
        )
    }
}

// MARK: - Control Button
struct ControlButton: View {
    enum Direction {
        case left, right
    }
    
    let direction: Direction
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color("PrimaryAccent").opacity(0.3),
                                Color("PrimaryAccent").opacity(0.1)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 80, height: 80)
                
                Circle()
                    .stroke(Color("PrimaryAccent").opacity(0.5), lineWidth: 2)
                    .frame(width: 80, height: 80)
                
                Image(systemName: direction == .left ? "chevron.left" : "chevron.right")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(Color("PrimaryAccent"))
            }
            .scaleEffect(isPressed ? 0.9 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isPressed {
                        withAnimation(.easeInOut(duration: 0.1)) {
                            isPressed = true
                        }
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

// MARK: - Feedback Type
enum FeedbackType {
    case success
    case failure
}

// MARK: - Feedback View
struct FeedbackView: View {
    let type: FeedbackType
    
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    type == .success ?
                    Color("PrimaryAccent").opacity(0.3) :
                    Color("SecondaryAccent").opacity(0.3)
                )
                .frame(width: 100, height: 100)
            
            Image(systemName: type == .success ? "checkmark" : "xmark")
                .font(.system(size: 40, weight: .bold))
                .foregroundColor(type == .success ? Color("PrimaryAccent") : Color("SecondaryAccent"))
        }
    }
}

// MARK: - Countdown Overlay
struct CountdownOverlay: View {
    let value: Int
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
            
            ZStack {
                Circle()
                    .fill(Color("PrimaryAccent").opacity(0.2))
                    .frame(width: 150, height: 150)
                
                Text("\(value)")
                    .font(.system(size: 72, weight: .bold, design: .rounded))
                    .foregroundColor(Color("PrimaryAccent"))
            }
        }
    }
}

#Preview {
    PathShiftReflexGame(
        difficulty: .easy,
        level: 1,
        onComplete: { _ in },
        onFail: {}
    )
}

