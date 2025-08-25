import Foundation
import SwiftUI

// MARK: - Booster Pack State Management
enum BoosterPackFlowState {
    case idle
    case generating
    case readyToOpen
    case opening
    case revealing
    case completed
    case resetting
}

enum PackAnimationPhase {
    case none
    case scaleUp
    case rotate
    case explode
    case reveal
    case celebrate
}

@MainActor
class BoosterPackViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var flowState: BoosterPackFlowState = .idle
    @Published var animationPhase: PackAnimationPhase = .none
    @Published var cards: [Card] = []
    @Published var packScale: CGFloat = 1.0
    @Published var packRotation: Double = 0
    @Published var packGlow: Bool = false
    @Published var showParticles: Bool = false
    @Published var cardRevealProgress: CGFloat = 0
    @Published var showRarityBurst: Bool = false
    @Published var animatePackOpen: Bool = false
    @Published var showCards: Bool = false
    
    // MARK: - Private Properties
    private let hapticManager = HapticManager()
    private let cardsPerPack = 1
    
    // MARK: - Computed Properties
    var canGeneratePack: Bool {
        flowState == .idle || flowState == .completed
    }
    
    var canOpenPack: Bool {
        flowState == .readyToOpen && !cards.isEmpty
    }
    
    var isPackGlowing: Bool {
        flowState == .readyToOpen
    }
    
    var highestRarity: Card.Rarity {
        cards.max(by: { $0.rarity.weight < $1.rarity.weight })?.rarity ?? .common
    }
    
    var packRarityText: String {
        switch highestRarity {
        case .common:
            return "✨ COMMON CARDS INSIDE ✨"
        case .uncommon:
            return "✨ UNCOMMON CARDS INSIDE ✨"
        case .rare:
            return "✨ RARE CARDS INSIDE ✨"
        case .mythic:
            return "✨ MYTHIC CARDS INSIDE ✨"
        }
    }
    
    var celebrationMessage: String {
        switch highestRarity {
        case .common:
            return "You found some basic cards!"
        case .uncommon:
            return "You discovered uncommon treasures!"
        case .rare:
            return "You discovered amazing rare cards!"
        case .mythic:
            return "You discovered legendary mythic cards!"
        }
    }
    
    // MARK: - Public Methods
    func generateNewPack() {
        guard canGeneratePack else { return }
        
        hapticManager.mediumImpact()
        flowState = .generating
        animationPhase = .scaleUp
        
        // Animate pack generation
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            packScale = 0.9
            packRotation = 360
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.createNewPack()
            
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                self.packScale = 1.0
                self.packRotation = 0
            }
            
            self.flowState = .readyToOpen
            self.animationPhase = .none
            self.packGlow = true
        }
    }
    
    func openPack() {
        guard canOpenPack else { return }
        
        hapticManager.heavyImpact()
        flowState = .opening
        animationPhase = .scaleUp
        
        // Phase 1: Pack opening animation
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
            packScale = 1.3
            packRotation = 15
            animatePackOpen = true
        }
        
        // Phase 2: Particle explosion
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            self.animationPhase = .explode
            self.showParticles = true
            self.hapticManager.lightImpact()
        }
        
        // Phase 3: Card reveal
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            self.flowState = .revealing
            self.animationPhase = .reveal
            
            withAnimation(.spring(response: 0.8, dampingFraction: 0.7)) {
                self.showCards = true
            }
            
            self.showParticles = false
            self.revealCards()
        }
    }
    
    func resetPack() {
        hapticManager.lightImpact()
        flowState = .resetting
        animationPhase = .none
        
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            showCards = false
            animatePackOpen = false
            packScale = 1.0
            packRotation = 0
            cardRevealProgress = 0
            showRarityBurst = false
            packGlow = false
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.flowState = .idle
            self.cards.removeAll()
        }
    }
    
    // MARK: - Private Methods
    private func createNewPack() {
        cards.removeAll()
        
        var packCards: [Card] = []
        
        for _ in 0..<cardsPerPack {
            let randomCard = generateRandomCard()
            packCards.append(randomCard)
        }
        
        packCards.sort { $0.rarity.weight < $1.rarity.weight }
        self.cards = packCards
    }
    
    private func generateRandomCard() -> Card {
        let random = Double.random(in: 0...1)
        var cumulativeWeight: Double = 0
        
        for rarity in Card.Rarity.allCases {
            cumulativeWeight += rarity.weight
            if random <= cumulativeWeight {
                return createRandomCard(of: rarity)
            }
        }
        
        return createRandomCard(of: .common)
    }
    
    private func createRandomCard(of rarity: Card.Rarity) -> Card {
        let availableCards = Card.sampleCards.filter { $0.rarity == rarity }
        return availableCards.randomElement() ?? Card.sampleCards[0]
    }
    
    private func revealCards() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.animationPhase = .celebrate
            self.cardRevealProgress = 1.0
            self.showRarityBurst = true
            self.hapticManager.celebrationFeedback()
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.flowState = .completed
                self.animationPhase = .none
            }
        }
    }
}

// MARK: - Legacy BoosterPack Class (for backward compatibility)
class BoosterPack: ObservableObject {
    @Published var cards: [Card] = []
    @Published var isOpened: Bool = false
    
    private let cardsPerPack = 1
    
    func generatePack() {
        cards.removeAll()
        isOpened = false
        
        var packCards: [Card] = []
        
        for _ in 0..<cardsPerPack {
            let randomCard = generateRandomCard()
            packCards.append(randomCard)
        }
        
        packCards.sort { $0.rarity.weight < $1.rarity.weight }
        
        self.cards = packCards
    }
    
    func openPack() {
        isOpened = true
    }
    
    private func generateRandomCard() -> Card {
        let random = Double.random(in: 0...1)
        var cumulativeWeight: Double = 0
        
        for rarity in Card.Rarity.allCases {
            cumulativeWeight += rarity.weight
            if random <= cumulativeWeight {
                return createRandomCard(of: rarity)
            }
        }
        
        return createRandomCard(of: .common)
    }
    
    private func createRandomCard(of rarity: Card.Rarity) -> Card {
        let availableCards = Card.sampleCards.filter { $0.rarity == rarity }
        return availableCards.randomElement() ?? Card.sampleCards[0]
    }
}