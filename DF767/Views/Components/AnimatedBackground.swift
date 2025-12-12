//
//  AnimatedBackground.swift
//  DF767
//

import SwiftUI

// MARK: - Floating Shape
struct FloatingShape: View {
    let shapeType: Int
    let size: CGFloat
    let color: Color
    let startPosition: CGPoint
    let duration: Double
    
    @State private var position: CGPoint = .zero
    @State private var opacity: Double = 0.3
    @State private var rotation: Double = 0
    
    var body: some View {
        ZStack {
            switch shapeType % 4 {
            case 0:
                Circle()
                    .fill(color.opacity(opacity))
            case 1:
                RoundedRectangle(cornerRadius: size * 0.2)
                    .fill(color.opacity(opacity))
            case 2:
                Diamond()
                    .fill(color.opacity(opacity))
            default:
                Hexagon()
                    .fill(color.opacity(opacity))
            }
        }
        .frame(width: size, height: size)
        .rotationEffect(Angle(degrees: rotation))
        .position(position)
        .onAppear {
            position = startPosition
            withAnimation(
                Animation.easeInOut(duration: duration)
                    .repeatForever(autoreverses: true)
            ) {
                position = CGPoint(
                    x: startPosition.x + CGFloat.random(in: -50...50),
                    y: startPosition.y + CGFloat.random(in: -80...80)
                )
                opacity = Double.random(in: 0.15...0.4)
                rotation = Double.random(in: -30...30)
            }
        }
    }
}

// MARK: - Diamond Shape
struct Diamond: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Hexagon Shape
struct Hexagon: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        
        for i in 0..<6 {
            let angle = CGFloat(i) * .pi / 3 - .pi / 2
            let point = CGPoint(
                x: center.x + radius * cos(angle),
                y: center.y + radius * sin(angle)
            )
            if i == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }
}

// MARK: - Animated Background View
struct AnimatedBackgroundView: View {
    let shapeCount: Int
    @State private var shapes: [(id: Int, type: Int, size: CGFloat, color: Color, position: CGPoint, duration: Double)] = []
    
    init(shapeCount: Int = 8) {
        self.shapeCount = shapeCount
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Base gradient
                LinearGradient(
                    colors: [
                        Color("PrimaryBackground"),
                        Color("PrimaryBackground").opacity(0.95),
                        Color("PrimaryBackground").opacity(0.9)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                // Subtle radial gradient overlay
                RadialGradient(
                    colors: [
                        Color("PrimaryAccent").opacity(0.08),
                        Color.clear
                    ],
                    center: .topTrailing,
                    startRadius: 0,
                    endRadius: geometry.size.width * 0.8
                )
                
                RadialGradient(
                    colors: [
                        Color("SecondaryAccent").opacity(0.06),
                        Color.clear
                    ],
                    center: .bottomLeading,
                    startRadius: 0,
                    endRadius: geometry.size.width * 0.7
                )
                
                // Floating shapes
                ForEach(shapes, id: \.id) { shape in
                    FloatingShape(
                        shapeType: shape.type,
                        size: shape.size,
                        color: shape.color,
                        startPosition: shape.position,
                        duration: shape.duration
                    )
                }
            }
            .onAppear {
                generateShapes(in: geometry.size)
            }
        }
        .ignoresSafeArea()
    }
    
    private func generateShapes(in size: CGSize) {
        let colors: [Color] = [
            Color("PrimaryAccent"),
            Color("SecondaryAccent"),
            Color("PrimaryAccent").opacity(0.7),
            Color("SecondaryAccent").opacity(0.7)
        ]
        
        shapes = (0..<shapeCount).map { i in
            (
                id: i,
                type: Int.random(in: 0...3),
                size: CGFloat.random(in: 30...80),
                color: colors.randomElement() ?? Color("PrimaryAccent"),
                position: CGPoint(
                    x: CGFloat.random(in: 0...size.width),
                    y: CGFloat.random(in: 0...size.height)
                ),
                duration: Double.random(in: 4...8)
            )
        }
    }
}

// MARK: - Onboarding Background
struct OnboardingBackground: View {
    let pageIndex: Int
    @State private var animate = false
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color("PrimaryBackground")
                
                // Animated gradient waves
                ForEach(0..<3) { i in
                    Wave(amplitude: 50, frequency: Double(i + 1) * 0.5, phase: animate ? .pi * 2 : 0)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color("PrimaryAccent").opacity(0.1 - Double(i) * 0.02),
                                    Color("SecondaryAccent").opacity(0.08 - Double(i) * 0.02)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .offset(y: geometry.size.height * (0.3 + CGFloat(i) * 0.15))
                }
                
                // Floating orbs
                ForEach(0..<5) { i in
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    (i % 2 == 0 ? Color("PrimaryAccent") : Color("SecondaryAccent")).opacity(0.3),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 60
                            )
                        )
                        .frame(width: 120, height: 120)
                        .offset(
                            x: animate ? CGFloat.random(in: -100...100) : CGFloat(i * 40 - 100),
                            y: animate ? CGFloat.random(in: -200...200) : CGFloat(i * 60 - 150)
                        )
                        .blur(radius: 20)
                }
                
                // Central path visualization
                PathVisualization(pageIndex: pageIndex)
                    .opacity(0.6)
            }
            .onAppear {
                withAnimation(
                    Animation.easeInOut(duration: 8)
                        .repeatForever(autoreverses: true)
                ) {
                    animate = true
                }
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - Wave Shape
struct Wave: Shape {
    var amplitude: CGFloat
    var frequency: Double
    var phase: Double
    
    var animatableData: Double {
        get { phase }
        set { phase = newValue }
    }
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        let midHeight = height / 2
        
        path.move(to: CGPoint(x: 0, y: midHeight))
        
        for x in stride(from: 0, through: width, by: 1) {
            let relativeX = x / width
            let y = midHeight + amplitude * sin(2 * .pi * frequency * relativeX + phase)
            path.addLine(to: CGPoint(x: x, y: y))
        }
        
        path.addLine(to: CGPoint(x: width, y: height))
        path.addLine(to: CGPoint(x: 0, y: height))
        path.closeSubpath()
        
        return path
    }
}

// MARK: - Path Visualization
struct PathVisualization: View {
    let pageIndex: Int
    @State private var pathProgress: CGFloat = 0
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Shifting path lines
                ForEach(0..<4) { i in
                    ShiftingPath(index: i, pageIndex: pageIndex)
                        .trim(from: 0, to: pathProgress)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color("PrimaryAccent").opacity(0.4),
                                    Color("SecondaryAccent").opacity(0.3)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            style: StrokeStyle(lineWidth: 2, lineCap: .round)
                        )
                        .offset(x: CGFloat(i - 2) * 40)
                }
            }
            .onAppear {
                withAnimation(.easeOut(duration: 1.5)) {
                    pathProgress = 1
                }
            }
        }
    }
}

// MARK: - Shifting Path Shape
struct ShiftingPath: Shape {
    let index: Int
    let pageIndex: Int
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let segments = 8 + pageIndex * 2
        let segmentHeight = rect.height / CGFloat(segments)
        
        path.move(to: CGPoint(x: rect.midX, y: 0))
        
        for i in 1...segments {
            let shift = sin(Double(i + index) * 0.8 + Double(pageIndex)) * 30
            path.addLine(to: CGPoint(
                x: rect.midX + CGFloat(shift),
                y: CGFloat(i) * segmentHeight
            ))
        }
        
        return path
    }
}

// MARK: - Fragment Glow View
struct FragmentGlowView: View {
    @State private var glowing = false
    
    var body: some View {
        ZStack {
            // Outer glow
            Diamond()
                .fill(
                    RadialGradient(
                        colors: [
                            Color("PrimaryAccent").opacity(0.5),
                            Color("PrimaryAccent").opacity(0)
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 40
                    )
                )
                .frame(width: 80, height: 80)
                .scaleEffect(glowing ? 1.3 : 1.0)
            
            // Inner crystal
            Diamond()
                .fill(
                    LinearGradient(
                        colors: [
                            Color("PrimaryAccent"),
                            Color("SecondaryAccent")
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 40, height: 40)
            
            // Highlight
            Diamond()
                .fill(Color.white.opacity(0.4))
                .frame(width: 15, height: 15)
                .offset(x: -8, y: -8)
        }
        .onAppear {
            withAnimation(
                Animation.easeInOut(duration: 1.5)
                    .repeatForever(autoreverses: true)
            ) {
                glowing = true
            }
        }
    }
}

// MARK: - Small Fragment Icon
struct FragmentIcon: View {
    let size: CGFloat
    var isEarned: Bool = true
    
    var body: some View {
        ZStack {
            Diamond()
                .fill(
                    LinearGradient(
                        colors: isEarned ? [
                            Color("PrimaryAccent"),
                            Color("SecondaryAccent")
                        ] : [
                            Color.gray.opacity(0.3),
                            Color.gray.opacity(0.2)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
            
            if isEarned {
                Diamond()
                    .fill(Color.white.opacity(0.3))
                    .frame(width: size * 0.35, height: size * 0.35)
                    .offset(x: -size * 0.15, y: -size * 0.15)
            }
        }
    }
}

