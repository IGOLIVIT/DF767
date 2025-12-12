//
//  RhythmOfMovingLinesGame.swift
//  DF767
//

import SwiftUI

struct RhythmOfMovingLinesGame: View {
    let difficulty: Difficulty
    let level: Int
    let onComplete: (Int) -> Void
    let onFail: () -> Void
    
    // Game state
    @State private var lines: [MovingLine] = []
    @State private var score: Int = 0
    @State private var mistakes: Int = 0
    @State private var isPlaying = false
    @State private var showCountdown = true
    @State private var countdownValue = 3
    @State private var currentLineIndex: Int = 0
    @State private var hitFeedback: HitFeedback? = nil
    @State private var backgroundPulse: CGFloat = 1.0
    @State private var gameTimer: Timer? = nil
    
    struct MovingLine: Identifiable {
        let id = UUID()
        var position: CGFloat
        let speed: CGFloat
        let fromLeft: Bool
        var isHit: Bool = false
        var isPassed: Bool = false
    }
    
    struct HitFeedback: Identifiable {
        let id = UUID()
        let type: HitType
        let position: CGFloat
    }
    
    enum HitType {
        case perfect
        case good
        case miss
        
        var color: Color {
            switch self {
            case .perfect: return Color("PrimaryAccent")
            case .good: return Color("SecondaryAccent")
            case .miss: return Color.red.opacity(0.8)
            }
        }
        
        var text: String {
            switch self {
            case .perfect: return "Perfect!"
            case .good: return "Good"
            case .miss: return "Miss"
            }
        }
        
        var points: Int {
            switch self {
            case .perfect: return 10
            case .good: return 5
            case .miss: return 0
            }
        }
    }
    
    // Game parameters
    private var totalLines: Int {
        switch difficulty {
        case .easy: return 12 + level * 3
        case .normal: return 18 + level * 3
        case .hard: return 24 + level * 3
        }
    }
    
    private var lineSpeed: ClosedRange<CGFloat> {
        switch difficulty {
        case .easy: return 150...200
        case .normal: return 200...280
        case .hard: return 280...350
        }
    }
    
    private var spawnInterval: Double {
        switch difficulty {
        case .easy: return 1.2 - Double(level - 1) * 0.1
        case .normal: return 0.9 - Double(level - 1) * 0.08
        case .hard: return 0.7 - Double(level - 1) * 0.06
        }
    }
    
    private var maxMistakes: Int {
        switch difficulty {
        case .easy: return 6
        case .normal: return 5
        case .hard: return 4
        }
    }
    
    private let hitZoneWidth: CGFloat = 60
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background with subtle pulse
                Color("PrimaryBackground")
                    .overlay(
                        RadialGradient(
                            colors: [
                                Color("PrimaryAccent").opacity(0.05 * backgroundPulse),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: geometry.size.width * 0.6
                        )
                    )
                
                VStack(spacing: 20) {
                    // Stats
                    RhythmStatsBar(
                        score: score,
                        totalLines: totalLines,
                        currentLine: min(currentLineIndex, totalLines),
                        mistakes: mistakes,
                        maxMistakes: maxMistakes
                    )
                    .padding(.horizontal, 20)
                    
                    Spacer()
                    
                    // Game area
                    ZStack {
                        // Background lanes
                        VStack(spacing: 0) {
                            ForEach(0..<5, id: \.self) { i in
                                Rectangle()
                                    .fill(Color.white.opacity(i % 2 == 0 ? 0.02 : 0.04))
                                    .frame(height: 40)
                            }
                        }
                        .frame(height: 200)
                        
                        // Center hit zone
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color("PrimaryAccent").opacity(0.1),
                                        Color("PrimaryAccent").opacity(0.3),
                                        Color("PrimaryAccent").opacity(0.1)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: hitZoneWidth, height: 200)
                            .overlay(
                                Rectangle()
                                    .stroke(Color("PrimaryAccent"), lineWidth: 2)
                                    .frame(width: hitZoneWidth, height: 200)
                            )
                        
                        // Center line marker
                        Rectangle()
                            .fill(Color("PrimaryAccent"))
                            .frame(width: 4, height: 200)
                        
                        // Moving lines
                        ForEach(lines) { line in
                            if !line.isPassed {
                                MovingLineView(
                                    line: line,
                                    screenWidth: geometry.size.width
                                )
                            }
                        }
                        
                        // Hit feedback
                        if let feedback = hitFeedback {
                            HitFeedbackView(feedback: feedback)
                                .transition(.scale.combined(with: .opacity))
                        }
                    }
                    .frame(height: 200)
                    .clipped()
                    
                    Spacer()
                    
                    // Tap button
                    Button(action: handleTap) {
                        ZStack {
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [
                                            Color("PrimaryAccent").opacity(0.4),
                                            Color("PrimaryAccent").opacity(0.1)
                                        ],
                                        center: .center,
                                        startRadius: 0,
                                        endRadius: 70
                                    )
                                )
                                .frame(width: 140, height: 140)
                            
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
                                    lineWidth: 4
                                )
                                .frame(width: 140, height: 140)
                            
                            Text("TAP")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(Color("PrimaryAccent"))
                        }
                        .scaleEffect(backgroundPulse > 1.05 ? 1.05 : 1.0)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .disabled(!isPlaying)
                    .opacity(isPlaying ? 1 : 0.5)
                    .padding(.bottom, 40)
                }
                
                if showCountdown {
                    CountdownOverlay(value: countdownValue)
                }
            }
        }
        .onAppear {
            startCountdown()
        }
        .onDisappear {
            stopGame()
        }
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
        score = 0
        mistakes = 0
        currentLineIndex = 0
        lines = []
        
        // Start background pulse animation
        withAnimation(
            Animation.easeInOut(duration: 0.5)
                .repeatForever(autoreverses: true)
        ) {
            backgroundPulse = 1.1
        }
        
        // Start spawning lines
        spawnNextLine()
        
        // Start game update loop
        gameTimer = Timer.scheduledTimer(withTimeInterval: 1/60.0, repeats: true) { _ in
            updateGame()
        }
    }
    
    private func stopGame() {
        gameTimer?.invalidate()
        gameTimer = nil
        isPlaying = false
    }
    
    private func spawnNextLine() {
        guard isPlaying && currentLineIndex < totalLines else { return }
        
        currentLineIndex += 1
        let fromLeft = Bool.random()
        let speed = CGFloat.random(in: lineSpeed)
        
        let newLine = MovingLine(
            position: fromLeft ? -50 : UIScreen.main.bounds.width + 50,
            speed: speed,
            fromLeft: fromLeft
        )
        
        withAnimation(.none) {
            lines.append(newLine)
        }
        
        // Schedule next spawn
        if currentLineIndex < totalLines {
            DispatchQueue.main.asyncAfter(deadline: .now() + spawnInterval) {
                spawnNextLine()
            }
        }
    }
    
    private func updateGame() {
        guard isPlaying else { return }
        
        let deltaTime: CGFloat = 1/60.0
        let screenWidth = UIScreen.main.bounds.width
        let centerX = screenWidth / 2
        
        for i in lines.indices {
            if !lines[i].isHit && !lines[i].isPassed {
                if lines[i].fromLeft {
                    lines[i].position += lines[i].speed * deltaTime
                    
                    // Check if passed without being hit
                    if lines[i].position > centerX + hitZoneWidth {
                        lines[i].isPassed = true
                        handleMiss()
                    }
                } else {
                    lines[i].position -= lines[i].speed * deltaTime
                    
                    // Check if passed without being hit
                    if lines[i].position < centerX - hitZoneWidth {
                        lines[i].isPassed = true
                        handleMiss()
                    }
                }
            }
        }
        
        // Clean up old lines
        lines.removeAll { $0.isPassed && abs($0.position - centerX) > screenWidth }
        
        // Check for game completion
        if currentLineIndex >= totalLines && lines.allSatisfy({ $0.isHit || $0.isPassed }) {
            endGame(success: true)
        }
    }
    
    private func handleTap() {
        guard isPlaying else { return }
        
        let screenWidth = UIScreen.main.bounds.width
        let centerX = screenWidth / 2
        
        // Find closest unhit line in hit zone
        var closestLine: (index: Int, distance: CGFloat)? = nil
        
        for (index, line) in lines.enumerated() {
            if !line.isHit && !line.isPassed {
                let distance = abs(line.position - centerX)
                if distance < hitZoneWidth {
                    if closestLine == nil || distance < closestLine!.distance {
                        closestLine = (index, distance)
                    }
                }
            }
        }
        
        if let closest = closestLine {
            lines[closest.index].isHit = true
            
            let hitType: HitType
            if closest.distance < 10 {
                hitType = .perfect
            } else if closest.distance < 25 {
                hitType = .good
            } else {
                hitType = .good
            }
            
            score += hitType.points
            showHitFeedback(hitType, at: lines[closest.index].position)
        } else {
            // Tapped but no line in zone - it's okay, no penalty for early taps
        }
    }
    
    private func handleMiss() {
        mistakes += 1
        showHitFeedback(.miss, at: UIScreen.main.bounds.width / 2)
        
        if mistakes >= maxMistakes {
            endGame(success: false)
        }
    }
    
    private func showHitFeedback(_ type: HitType, at position: CGFloat) {
        withAnimation(.spring(response: 0.2)) {
            hitFeedback = HitFeedback(type: type, position: position)
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(.easeOut(duration: 0.2)) {
                hitFeedback = nil
            }
        }
    }
    
    private func endGame(success: Bool) {
        stopGame()
        if success {
            onComplete(score)
        } else {
            onFail()
        }
    }
}

// MARK: - Rhythm Stats Bar
struct RhythmStatsBar: View {
    let score: Int
    let totalLines: Int
    let currentLine: Int
    let mistakes: Int
    let maxMistakes: Int
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Score")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.5))
                Text("\(score)")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(Color("PrimaryAccent"))
            }
            
            Spacer()
            
            VStack(spacing: 2) {
                Text("Progress")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.5))
                Text("\(currentLine)/\(totalLines)")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
            }
            
            Spacer()
            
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

// MARK: - Moving Line View
struct MovingLineView: View {
    let line: RhythmOfMovingLinesGame.MovingLine
    let screenWidth: CGFloat
    
    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        line.fromLeft ? Color("SecondaryAccent") : Color("PrimaryAccent"),
                        line.fromLeft ? Color("PrimaryAccent") : Color("SecondaryAccent")
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(width: 6, height: 180)
            .cornerRadius(3)
            .shadow(color: Color("PrimaryAccent").opacity(0.5), radius: 8)
            .position(x: line.position, y: 100)
            .opacity(line.isHit ? 0 : 1)
    }
}

// MARK: - Hit Feedback View
struct HitFeedbackView: View {
    let feedback: RhythmOfMovingLinesGame.HitFeedback
    
    var body: some View {
        VStack(spacing: 4) {
            Text(feedback.type.text)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(feedback.type.color)
            
            if feedback.type != .miss {
                Text("+\(feedback.type.points)")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(feedback.type.color.opacity(0.8))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color("PrimaryBackground").opacity(0.9))
                .shadow(color: feedback.type.color.opacity(0.3), radius: 10)
        )
    }
}

#Preview {
    RhythmOfMovingLinesGame(
        difficulty: .easy,
        level: 1,
        onComplete: { _ in },
        onFail: {}
    )
}

