import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = BoosterPackViewModel()
    
    var body: some View {
        ZStack {
            BackgroundView()
            
            VStack(spacing: 30) {
                HeaderView()
                
                if viewModel.flowState == .completed {
                    EnhancedCardRevealView(
                        cards: viewModel.cards,
                        revealProgress: viewModel.cardRevealProgress,
                        showRarityBurst: viewModel.showRarityBurst,
                        viewModel: viewModel
                    ) {
                        viewModel.resetPack()
                    }
                } else {
                    PackInteractionView(viewModel: viewModel)
                }
            }
            .padding()
            
            // Particle overlay
            if viewModel.showParticles {
                ParticleSystemView()
            }
        }
        .onAppear {
            viewModel.generateNewPack()
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Background View
private struct BackgroundView: View {
    var body: some View {
        LinearGradient(
            colors: [.purple.opacity(0.3), .blue.opacity(0.2)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

// MARK: - Header View
private struct HeaderView: View {
    var body: some View {
        Text("Booster Pack Simulator")
            .font(.largeTitle)
            .fontWeight(.bold)
            .foregroundColor(.primary)
    }
}

// MARK: - Pack Interaction View
private struct PackInteractionView: View {
    @ObservedObject var viewModel: BoosterPackViewModel
    
    var body: some View {
        VStack(spacing: 20) {
            PackView(
                scale: viewModel.packScale,
                rotation: viewModel.packRotation,
                isGlowing: viewModel.packGlow,
                isAnimating: viewModel.animatePackOpen,
                viewModel: viewModel
            ) {
                if viewModel.canOpenPack {
                    viewModel.openPack()
                }
            }
            
            PackControlsView(
                canGeneratePack: viewModel.canGeneratePack,
                canOpenPack: viewModel.canOpenPack,
                isPackGlowing: viewModel.isPackGlowing,
                onGeneratePack: {
                    viewModel.generateNewPack()
                },
                onOpenPack: {
                    viewModel.openPack()
                }
            )
        }
    }
}

// MARK: - Pack View Component
private struct PackView: View {
    let scale: CGFloat
    let rotation: Double
    let isGlowing: Bool
    let isAnimating: Bool
    let viewModel: BoosterPackViewModel
    let onTap: () -> Void
    
    private let packWidth: CGFloat = 260
    private let packHeight: CGFloat = 360
    private let cornerRadius: CGFloat = 20
    
    var body: some View {
        ZStack {
            // Glow effect
            if isGlowing {
                GlowEffect()
            }
            
            // Main pack
            PackBody()
            
            // Pack content
            PackContent(isAnimating: isAnimating, viewModel: viewModel)
        }
        .frame(width: packWidth, height: packHeight)
        .scaleEffect(scale)
        .rotation3DEffect(
            .degrees(rotation),
            axis: (x: 0.3, y: 1, z: 0.2)
        )
        .shadow(color: .purple.opacity(0.5), radius: 20, x: 0, y: 10)
        .onTapGesture {
            onTap()
        }
    }
}

// MARK: - Glow Effect
private struct GlowEffect: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(
                RadialGradient(
                    colors: [.purple.opacity(0.8), .clear],
                    center: .center,
                    startRadius: 0,
                    endRadius: 150
                )
            )
            .frame(width: 300, height: 400)
            .scaleEffect(1.2)
            .opacity(0.6)
            .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: true)
    }
}

// MARK: - Pack Body
private struct PackBody: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(
                LinearGradient(
                    stops: [
                        .init(color: Color.purple, location: 0.0),
                        .init(color: Color.blue, location: 0.3),
                        .init(color: Color.indigo, location: 0.7),
                        .init(color: Color.purple, location: 1.0)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(
                        LinearGradient(
                            colors: [.white.opacity(0.6), .clear, .white.opacity(0.6)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 2
                    )
            )
    }
}

// MARK: - Pack Content
private struct PackContent: View {
    let isAnimating: Bool
    let viewModel: BoosterPackViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            PackIcon()
            PackText(viewModel: viewModel)
        }
        .opacity(isAnimating ? 0 : 1)
        .scaleEffect(isAnimating ? 0.8 : 1.0)
    }
}

private struct PackIcon: View {
    var body: some View {
        Image(systemName: "sparkles")
            .font(.system(size: 70, weight: .ultraLight))
            .foregroundStyle(
                LinearGradient(
                    colors: [.white, .yellow.opacity(0.8), .white],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .shadow(color: .yellow.opacity(0.6), radius: 8)
    }
}

private struct PackText: View {
    let viewModel: BoosterPackViewModel
    
    var body: some View {
        VStack(spacing: 8) {
            Text("MYSTERY PACK")
                .font(.system(.title3, design: .rounded, weight: .black))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.8), radius: 2)
                .tracking(2)
            
            Text(viewModel.packRarityText)
                .font(.system(.caption, design: .rounded, weight: .semibold))
                .foregroundStyle(rarityColor.opacity(0.9))
                .tracking(1)
        }
    }
    
    private var rarityColor: Color {
        switch viewModel.highestRarity {
        case .common:
            return .gray
        case .uncommon:
            return .green
        case .rare:
            return .yellow
        case .mythic:
            return .orange
        }
    }
}

// MARK: - Pack Controls View
private struct PackControlsView: View {
    let canGeneratePack: Bool
    let canOpenPack: Bool
    let isPackGlowing: Bool
    let onGeneratePack: () -> Void
    let onOpenPack: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            GenerateButton(
                isDisabled: !canGeneratePack,
                onTap: onGeneratePack
            )
            
            if canOpenPack {
                OpenPackButton(
                    isGlowing: isPackGlowing,
                    onTap: onOpenPack
                )
            }
        }
    }
}

// MARK: - Generate Button
private struct GenerateButton: View {
    let isDisabled: Bool
    let onTap: () -> Void
    
    var body: some View {
        ModernButton(
            title: "Generate New Pack",
            icon: "arrow.clockwise",
            color: .green,
            isDisabled: isDisabled
        ) {
            onTap()
        }
    }
}

// MARK: - Open Pack Button
private struct OpenPackButton: View {
    let isGlowing: Bool
    let onTap: () -> Void
    
    var body: some View {
        ModernButton(
            title: "Open Pack!",
            icon: "gift.fill",
            color: .orange,
            isPrimary: true
        ) {
            onTap()
        }
        .scaleEffect(isGlowing ? 1.05 : 1.0)
        .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: isGlowing)
    }
}

// MARK: - Enhanced Card Reveal View
private struct EnhancedCardRevealView: View {
    let cards: [Card]
    let revealProgress: CGFloat
    let showRarityBurst: Bool
    let viewModel: BoosterPackViewModel
    let onReset: () -> Void
    
    @State private var cardAnimations: [UUID: CardAnimationState] = [:]
    @State private var celebrationScale: CGFloat = 0
    @State private var textOpacity: CGFloat = 0
    @State private var cardsRevealed: Set<UUID> = []
    
    var body: some View {
        VStack(spacing: 30) {
            EnhancedCelebrationHeader(
                revealProgress: revealProgress,
                textOpacity: textOpacity,
                viewModel: viewModel
            )
            
            EnhancedCardDisplayArea(
                cards: cards,
                revealProgress: revealProgress,
                showRarityBurst: showRarityBurst,
                cardAnimations: cardAnimations,
                celebrationScale: celebrationScale,
                cardsRevealed: cardsRevealed
            )
            
            EnhancedResetButton(
                revealProgress: revealProgress,
                onReset: onReset
            )
        }
        .onAppear {
            setupCardAnimations()
            // Trigger animations immediately if revealProgress is already > 0
            if revealProgress > 0 {
                triggerRevealAnimations()
            }
        }
        .onChange(of: revealProgress) { _, newValue in
            if newValue > 0 {
                triggerRevealAnimations()
            }
        }
        .onChange(of: cards) { _, _ in
            setupCardAnimations()
        }
    }
    
    private func setupCardAnimations() {
        // Initialize cards as not revealed
        cardsRevealed.removeAll()
    }
    
    private func triggerRevealAnimations() {
        // Animate celebration elements
        withAnimation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.2)) {
            celebrationScale = 1.0
        }
        
        withAnimation(.easeInOut(duration: 0.6).delay(0.4)) {
            textOpacity = 1.0
        }
        
        // Animate each card with staggered timing
        for (index, card) in cards.enumerated() {
            let delay = 0.3 + Double(index) * 0.2
            
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                cardsRevealed.insert(card.id)
            }
        }
    }
}

// MARK: - Card Animation State
struct CardAnimationState {
    var isRevealed: Bool = false
    var scale: CGFloat = 0.8
    var opacity: CGFloat = 0
    var rotation: Double = 0
    var offset: CGSize = CGSize(width: 0, height: 20)
}

// MARK: - Enhanced Celebration Header
private struct EnhancedCelebrationHeader: View {
    let revealProgress: CGFloat
    let textOpacity: CGFloat
    let viewModel: BoosterPackViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            Text("🎉 Congratulations! 🎉")
                .font(.system(.title, design: .rounded, weight: .bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.yellow, .orange, .red, .pink],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .scaleEffect(revealProgress)
                .opacity(textOpacity)
                .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.3), value: revealProgress)
            
            Text(viewModel.celebrationMessage)
                .font(.system(.headline, design: .rounded, weight: .medium))
                .foregroundColor(.secondary)
                .opacity(textOpacity)
                .animation(.easeInOut(duration: 0.5).delay(0.6), value: textOpacity)
        }
    }
}

// MARK: - Enhanced Card Display Area
private struct EnhancedCardDisplayArea: View {
    let cards: [Card]
    let revealProgress: CGFloat
    let showRarityBurst: Bool
    let cardAnimations: [UUID: CardAnimationState]
    let celebrationScale: CGFloat
    let cardsRevealed: Set<UUID>
    
    var body: some View {
        ZStack {
            // Enhanced rarity burst effect
            if showRarityBurst {
                EnhancedRarityBurstEffect(
                    revealProgress: revealProgress,
                    celebrationScale: celebrationScale
                )
            }
            
            // Cards with enhanced animations
            VStack(spacing: 20) {
                ForEach(cards) { card in
                    EnhancedCardView(
                        card: card,
                        isRevealed: cardsRevealed.contains(card.id)
                    )
                }
            }
        }
    }
}

// MARK: - Enhanced Rarity Burst Effect
private struct EnhancedRarityBurstEffect: View {
    let revealProgress: CGFloat
    let celebrationScale: CGFloat
    
    @State private var rotationAngle: Double = 0
    
    var body: some View {
        ZStack {
            // Multiple burst layers
            ForEach(0..<3, id: \.self) { layer in
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.yellow.opacity(0.8 - Double(layer) * 0.2),
                                Color.orange.opacity(0.6 - Double(layer) * 0.2),
                                .clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 120 + Double(layer) * 40
                        )
                    )
                    .frame(width: 240 + CGFloat(layer) * 80, height: 240 + CGFloat(layer) * 80)
                    .scaleEffect(revealProgress * celebrationScale)
                    .rotationEffect(.degrees(rotationAngle + Double(layer) * 30))
                    .animation(.easeOut(duration: 1.0), value: revealProgress)
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 3.0).repeatForever(autoreverses: false)) {
                rotationAngle = 360
            }
        }
    }
}

// MARK: - Enhanced Card View
private struct EnhancedCardView: View {
    let card: Card
    let isRevealed: Bool
    
    var body: some View {
        CardView(card: card)
            .scaleEffect(isRevealed ? 1.0 : 0.8)
            .opacity(isRevealed ? 1.0 : 0.3) // Changed from 0.0 to 0.3 for debugging
            .rotation3DEffect(
                .degrees(isRevealed ? 0 : 15),
                axis: (x: 0, y: 1, z: 0)
            )
            .offset(y: isRevealed ? 0 : 20)
            .shadow(
                color: card.rarity.color.opacity(0.6),
                radius: isRevealed ? 20 : 10,
                x: 0,
                y: isRevealed ? 10 : 5
            )
            .animation(.spring(response: 0.8, dampingFraction: 0.7), value: isRevealed)
    }
}

// MARK: - Enhanced Reset Button
private struct EnhancedResetButton: View {
    let revealProgress: CGFloat
    let onReset: () -> Void
    
    @State private var buttonScale: CGFloat = 0.8
    @State private var buttonOpacity: CGFloat = 0
    
    var body: some View {
        ModernButton(
            title: "Open Another Pack",
            icon: "arrow.clockwise.circle.fill",
            color: .blue
        ) {
            onReset()
        }
        .scaleEffect(buttonScale)
        .opacity(buttonOpacity)
        .onChange(of: revealProgress) { _, newValue in
            if newValue > 0.8 {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.2)) {
                    buttonScale = 1.0
                    buttonOpacity = 1.0
                }
            }
        }
    }
}

#Preview {
    ContentView()
}