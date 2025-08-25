import Foundation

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