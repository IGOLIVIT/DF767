//
//  FusionTilesSequenceGame.swift
//  DF767
//

import SwiftUI

struct FusionTilesSequenceGame: View {
    let difficulty: Difficulty
    let level: Int
    let onComplete: (Int) -> Void
    let onFail: () -> Void
    
    // Game state
    @State private var gridSize: Int = 3
    @State private var pattern: Set<Int> = []
    @State private var playerSelection: Set<Int> = []
    @State private var phase: GamePhase = .showing
    @State private var currentRound: Int = 0
    @State private var score: Int = 0
    @State private var mistakes: Int = 0
    @State private var showCountdown = true
    @State private var countdownValue = 3
    @State private var tileFeedback: [Int: TileFeedback] = [:]
    
    enum GamePhase {
        case showing
        case hiding
        case input
        case checking
    }
    
    enum TileFeedback {
        case correct
        case wrong
    }
    
    // Game parameters
    private var totalRounds: Int {
        switch difficulty {
        case .easy: return 5 + level
        case .normal: return 7 + level
        case .hard: return 9 + level
        }
    }
    
    private var patternSize: Int {
        let base: Int
        switch difficulty {
        case .easy: base = 2
        case .normal: base = 3
        case .hard: base = 4
        }
        return min(base + (currentRound / 2), gridSize * gridSize - 1)
    }
    
    private var showDuration: Double {
        switch difficulty {
        case .easy: return 2.0 - Double(level - 1) * 0.2
        case .normal: return 1.5 - Double(level - 1) * 0.15
        case .hard: return 1.0 - Double(level - 1) * 0.1
        }
    }
    
    private var maxMistakes: Int {
        switch difficulty {
        case .easy: return 4
        case .normal: return 3
        case .hard: return 2
        }
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color("PrimaryBackground")
                
                VStack(spacing: 24) {
                    // Stats
                    FusionStatsBar(
                        score: score,
                        totalRounds: totalRounds,
                        currentRound: currentRound,
                        mistakes: mistakes,
                        maxMistakes: maxMistakes
                    )
                    .padding(.horizontal, 20)
                    
                    Spacer()
                    
                    // Phase indicator
                    PhaseIndicator(phase: phase)
                    
                    // Grid
                    TileGrid(
                        gridSize: gridSize,
                        pattern: pattern,
                        playerSelection: playerSelection,
                        phase: phase,
                        tileFeedback: tileFeedback,
                        size: min(geometry.size.width - 48, geometry.size.height * 0.5),
                        onTileTap: handleTileTap
                    )
                    
                    Spacer()
                    
                    // Instructions
                    Text(phaseInstruction)
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                        .padding(.bottom, 30)
                }
                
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
    
    private var phaseInstruction: String {
        switch phase {
        case .showing: return "Observe the pattern..."
        case .hiding: return "Get ready..."
        case .input: return "Tap the tiles that were lit"
        case .checking: return "Checking..."
        }
    }
    
    private func setupGame() {
        switch difficulty {
        case .easy: gridSize = 3
        case .normal: gridSize = 4
        case .hard: gridSize = 4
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
        playerSelection = []
        tileFeedback = [:]
        generatePattern()
        
        // Show phase
        phase = .showing
        
        // Hide phase
        DispatchQueue.main.asyncAfter(deadline: .now() + showDuration) {
            withAnimation(.easeInOut(duration: 0.3)) {
                phase = .hiding
            }
            
            // Input phase
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    phase = .input
                }
            }
        }
    }
    
    private func generatePattern() {
        var newPattern = Set<Int>()
        let totalTiles = gridSize * gridSize
        
        while newPattern.count < patternSize {
            let randomTile = Int.random(in: 0..<totalTiles)
            newPattern.insert(randomTile)
        }
        
        withAnimation(.easeInOut(duration: 0.3)) {
            pattern = newPattern
        }
    }
    
    private func handleTileTap(_ index: Int) {
        guard phase == .input else { return }
        guard !playerSelection.contains(index) else { return }
        
        withAnimation(.spring(response: 0.2)) {
            _ = playerSelection.insert(index)
        }
        
        // Check if tile is correct
        if pattern.contains(index) {
            tileFeedback[index] = .correct
        } else {
            tileFeedback[index] = .wrong
            mistakes += 1
            
            if mistakes >= maxMistakes {
                phase = .checking
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    endGame(success: false)
                }
                return
            }
        }
        
        // Check if all pattern tiles selected
        let correctSelections = playerSelection.intersection(pattern)
        if correctSelections.count == pattern.count {
            score += patternSize
            phase = .checking
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                nextRound()
            }
        }
    }
    
    private func endGame(success: Bool) {
        if success {
            onComplete(score)
        } else {
            onFail()
        }
    }
}

// MARK: - Fusion Stats Bar
struct FusionStatsBar: View {
    let score: Int
    let totalRounds: Int
    let currentRound: Int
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
                Text("Round")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.5))
                Text("\(currentRound)/\(totalRounds)")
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

// MARK: - Phase Indicator
struct PhaseIndicator: View {
    let phase: FusionTilesSequenceGame.GamePhase
    
    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(phase == .showing ? Color("PrimaryAccent") : Color.white.opacity(0.2))
                .frame(width: 8, height: 8)
            
            Circle()
                .fill(phase == .input ? Color("PrimaryAccent") : Color.white.opacity(0.2))
                .frame(width: 8, height: 8)
            
            Circle()
                .fill(phase == .checking ? Color("PrimaryAccent") : Color.white.opacity(0.2))
                .frame(width: 8, height: 8)
        }
        .animation(.easeInOut(duration: 0.3), value: phase)
    }
}

// MARK: - Tile Grid
struct TileGrid: View {
    let gridSize: Int
    let pattern: Set<Int>
    let playerSelection: Set<Int>
    let phase: FusionTilesSequenceGame.GamePhase
    let tileFeedback: [Int: FusionTilesSequenceGame.TileFeedback]
    let size: CGFloat
    let onTileTap: (Int) -> Void
    
    var body: some View {
        let spacing: CGFloat = 8
        let tileSize = (size - spacing * CGFloat(gridSize - 1)) / CGFloat(gridSize)
        
        VStack(spacing: spacing) {
            ForEach(0..<gridSize, id: \.self) { row in
                HStack(spacing: spacing) {
                    ForEach(0..<gridSize, id: \.self) { col in
                        let index = row * gridSize + col
                        TileView(
                            index: index,
                            isPattern: pattern.contains(index),
                            isSelected: playerSelection.contains(index),
                            phase: phase,
                            feedback: tileFeedback[index],
                            size: tileSize,
                            onTap: { onTileTap(index) }
                        )
                    }
                }
            }
        }
    }
}

// MARK: - Tile View
struct TileView: View {
    let index: Int
    let isPattern: Bool
    let isSelected: Bool
    let phase: FusionTilesSequenceGame.GamePhase
    let feedback: FusionTilesSequenceGame.TileFeedback?
    let size: CGFloat
    let onTap: () -> Void
    
    @State private var glowing = false
    
    private var showPattern: Bool {
        phase == .showing && isPattern
    }
    
    private var tileColor: Color {
        if let feedback = feedback {
            switch feedback {
            case .correct: return Color("PrimaryAccent")
            case .wrong: return Color("SecondaryAccent")
            }
        }
        
        if showPattern {
            return Color("PrimaryAccent")
        }
        
        if isSelected {
            return Color("PrimaryAccent").opacity(0.5)
        }
        
        return Color.white.opacity(0.1)
    }
    
    var body: some View {
        Button(action: onTap) {
            RoundedRectangle(cornerRadius: 12)
                .fill(tileColor)
                .frame(width: size, height: size)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            showPattern ? Color("PrimaryAccent") : Color.white.opacity(0.15),
                            lineWidth: showPattern ? 2 : 1
                        )
                )
                .shadow(
                    color: showPattern ? Color("PrimaryAccent").opacity(0.4) : Color.clear,
                    radius: glowing ? 15 : 8
                )
                .scaleEffect(isSelected ? 0.95 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(phase != .input)
        .onChange(of: showPattern) { newValue in
            if newValue {
                withAnimation(
                    Animation.easeInOut(duration: 0.8)
                        .repeatForever(autoreverses: true)
                ) {
                    glowing = true
                }
            } else {
                glowing = false
            }
        }
    }
}

#Preview {
    FusionTilesSequenceGame(
        difficulty: .easy,
        level: 1,
        onComplete: { _ in },
        onFail: {}
    )
}

