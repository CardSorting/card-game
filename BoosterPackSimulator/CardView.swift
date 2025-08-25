import SwiftUI

struct CardView: View {
    let card: Card
    @State private var isFlipped = false
    @State private var dragOffset = CGSize.zero
    @State private var rotationAmount: Double = 0
    
    private let cardWidth: CGFloat = 340
    private let cardHeight: CGFloat = 480
    private let cornerRadius: CGFloat = 24
    
    var body: some View {
        ZStack {
            CardBackView()
                .opacity(isFlipped ? 0 : 1)
                .rotation3DEffect(.degrees(isFlipped ? 90 : 0), axis: (x: 0, y: 1, z: 0))
            
            CardFrontView(card: card)
                .opacity(isFlipped ? 1 : 0)
                .rotation3DEffect(.degrees(isFlipped ? 0 : -90), axis: (x: 0, y: 1, z: 0))
        }
        .frame(width: cardWidth, height: cardHeight)
        .rotation3DEffect(.degrees(rotationAmount), axis: (x: 0, y: 1, z: 0))
        .offset(dragOffset)
        .scaleEffect(dragOffset == .zero ? 1 : 0.95)
        .shadow(color: card.rarity.color.opacity(0.4), radius: 15, x: 0, y: 8)
        .shadow(color: .black.opacity(0.2), radius: 25, x: 0, y: 12)
        .onTapGesture {
            performFlipAnimation()
        }
        .gesture(
            DragGesture()
                .onChanged { value in
                    withAnimation(.interactiveSpring()) {
                        dragOffset = CGSize(width: value.translation.width * 0.1, height: value.translation.height * 0.1)
                        rotationAmount = Double(value.translation.width / 10)
                    }
                }
                .onEnded { _ in
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        dragOffset = .zero
                        rotationAmount = 0
                    }
                }
        )
        .accessibilityLabel("Card: \(card.name)")
        .accessibilityHint(isFlipped ? "Tap to hide card details" : "Tap to reveal card details")
    }
    
    private func performFlipAnimation() {
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.prepare()
        
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            isFlipped.toggle()
        }
        
        impactFeedback.impactOccurred()
    }
}

struct CardBackView: View {
    private let cornerRadius: CGFloat = 16
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: Color(red: 0.4, green: 0.2, blue: 0.8), location: 0.0),
                            .init(color: Color(red: 0.2, green: 0.1, blue: 0.6), location: 0.3),
                            .init(color: Color(red: 0.1, green: 0.3, blue: 0.7), location: 0.7),
                            .init(color: Color(red: 0.0, green: 0.4, blue: 0.9), location: 1.0)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .stroke(
                            LinearGradient(
                                colors: [.white.opacity(0.8), .white.opacity(0.3)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                )
            
            VStack(spacing: 32) {
                Spacer()
                
                Image(systemName: "sparkles")
                    .font(.system(size: 60, weight: .ultraLight))
                    .foregroundStyle(.white.opacity(0.95))
                    .shadow(color: .yellow.opacity(0.4), radius: 8)
                
                VStack(spacing: 12) {
                    Text("MYSTERY")
                        .font(.system(.largeTitle, design: .rounded, weight: .black))
                        .foregroundStyle(.white.opacity(0.95))
                        .tracking(4)
                    
                    Text("TAP TO REVEAL")
                        .font(.system(.title3, design: .rounded, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.8))
                        .tracking(2)
                }
                
                Spacer()
            }
            .padding(28)
        }
    }
}

struct CardFrontView: View {
    let card: Card
    private let cornerRadius: CGFloat = 24
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(
                    LinearGradient(
                        colors: [
                            card.color.opacity(0.9),
                            card.color.opacity(0.7),
                            card.color.opacity(0.5)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .stroke(card.rarity.color, lineWidth: 4)
                )
            
            VStack(spacing: 24) {
                CardHeaderView(card: card)
                CardTypeAndRarityView(card: card)
                
                Spacer()
                
                CardDescriptionView(card: card)
                
                Spacer()
                
                if card.type == .creature {
                    CardStatsView(card: card)
                }
            }
            .padding(32)
        }
    }
}

struct CardHeaderView: View {
    let card: Card
    
    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(card.name)
                    .font(.system(.largeTitle, design: .rounded, weight: .black))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.7), radius: 2)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
            
            Spacer()
            
            ManaCostView(cost: card.cost)
        }
    }
}

struct CardTypeAndRarityView: View {
    let card: Card
    
    var body: some View {
        HStack {
            Text(card.type.rawValue)
                .font(.system(.title3, design: .rounded, weight: .semibold))
                .foregroundStyle(.white.opacity(0.9))
            
            Spacer()
            
            RarityBadge(rarity: card.rarity)
        }
    }
}

struct CardDescriptionView: View {
    let card: Card
    
    var body: some View {
        Text(card.description)
            .font(.system(.title3, design: .rounded, weight: .medium))
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .lineLimit(6)
            .shadow(color: .black.opacity(0.5), radius: 2)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(.black.opacity(0.3))
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
            )
    }
}

struct CardStatsView: View {
    let card: Card
    
    var body: some View {
        HStack {
            Spacer()
            
            HStack(spacing: 4) {
                Text("\(card.power)")
                    .font(.system(.largeTitle, design: .rounded, weight: .black))
                    .foregroundStyle(.white)
                
                Text("/")
                    .font(.system(.largeTitle, design: .rounded, weight: .medium))
                    .foregroundStyle(.white.opacity(0.8))
                
                Text("\(card.toughness)")
                    .font(.system(.largeTitle, design: .rounded, weight: .black))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(.black.opacity(0.8))
                    .stroke(.white.opacity(0.4), lineWidth: 2)
            )
            .shadow(color: .black.opacity(0.3), radius: 2)
        }
    }
}

struct ManaCostView: View {
    let cost: Int
    
    var body: some View {
        Text("\(cost)")
            .font(.system(.largeTitle, design: .rounded, weight: .black))
            .foregroundStyle(.white)
            .frame(width: 56, height: 56)
            .background(
                Circle()
                    .fill(.black.opacity(0.9))
                    .stroke(.white.opacity(0.6), lineWidth: 2)
            )
            .shadow(color: .black.opacity(0.6), radius: 4)
    }
}

struct RarityBadge: View {
    let rarity: Card.Rarity
    
    var body: some View {
        Text(rarity.rawValue.uppercased())
            .font(.system(.body, design: .rounded, weight: .black))
            .foregroundStyle(rarity.color)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(.white.opacity(0.95))
                    .stroke(rarity.color.opacity(0.7), lineWidth: 2)
            )
            .shadow(color: rarity.color.opacity(0.3), radius: 2)
    }
}