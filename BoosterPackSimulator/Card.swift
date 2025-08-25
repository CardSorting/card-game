import SwiftUI

struct Card: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let rarity: Rarity
    let type: CardType
    let cost: Int
    let power: Int
    let toughness: Int
    let description: String
    let color: Color
    
    enum Rarity: String, CaseIterable {
        case common = "Common"
        case uncommon = "Uncommon"
        case rare = "Rare"
        case mythic = "Mythic"
        
        var color: Color {
            switch self {
            case .common: return .gray
            case .uncommon: return .green
            case .rare: return .blue
            case .mythic: return .orange
            }
        }
        
        var weight: Double {
            switch self {
            case .common: return 0.60
            case .uncommon: return 0.25
            case .rare: return 0.12
            case .mythic: return 0.03
            }
        }
    }
    
    enum CardType: String, CaseIterable {
        case creature = "Creature"
        case spell = "Spell"
        case artifact = "Artifact"
        case enchantment = "Enchantment"
    }
    
    static let sampleCards: [Card] = [
        Card(name: "Lightning Bolt", rarity: .common, type: .spell, cost: 1, power: 0, toughness: 0, description: "Deal 3 damage to any target", color: .red),
        Card(name: "Forest Guardian", rarity: .uncommon, type: .creature, cost: 3, power: 2, toughness: 4, description: "Protects other creatures", color: .green),
        Card(name: "Ancient Dragon", rarity: .rare, type: .creature, cost: 7, power: 7, toughness: 7, description: "Flying, powerful ancient beast", color: .red),
        Card(name: "Time Manipulation", rarity: .mythic, type: .spell, cost: 5, power: 0, toughness: 0, description: "Take an extra turn", color: .blue),
        Card(name: "Healing Potion", rarity: .common, type: .spell, cost: 2, power: 0, toughness: 0, description: "Restore 5 health", color: .white),
        Card(name: "Shadow Assassin", rarity: .uncommon, type: .creature, cost: 4, power: 3, toughness: 2, description: "Stealth, deadly strike", color: .black),
        Card(name: "Crystal Sword", rarity: .rare, type: .artifact, cost: 3, power: 0, toughness: 0, description: "Equipped creature gets +3/+1", color: .gray),
        Card(name: "Divine Protection", rarity: .mythic, type: .enchantment, cost: 4, power: 0, toughness: 0, description: "Prevents all damage", color: .white),
        Card(name: "Goblin Warrior", rarity: .common, type: .creature, cost: 2, power: 2, toughness: 1, description: "Small but fierce", color: .red),
        Card(name: "Mana Crystal", rarity: .uncommon, type: .artifact, cost: 2, power: 0, toughness: 0, description: "Adds one mana of any color", color: .gray),
        Card(name: "Phoenix Rising", rarity: .rare, type: .creature, cost: 6, power: 4, toughness: 4, description: "Returns to hand when destroyed", color: .red),
        Card(name: "Void Walker", rarity: .mythic, type: .creature, cost: 8, power: 8, toughness: 8, description: "Cannot be blocked", color: .black)
    ]
}