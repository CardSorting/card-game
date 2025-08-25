# Booster Pack Simulator

A modern, well-architected iOS app that simulates opening booster packs with beautiful animations and engaging user experience.

## 🎯 Features

- **Modern UI/UX**: Clean, intuitive interface with smooth animations
- **Separated Architecture**: Clear separation of business logic from UI components
- **Enhanced Animations**: Sophisticated animation system with proper timing and coordination
- **Haptic Feedback**: Immersive haptic feedback for better user engagement
- **Accessibility**: Full accessibility support with proper labels and hints
- **Configurable**: Centralized configuration system for easy maintenance

## 🏗️ Architecture

The app follows modern iOS development patterns with clear separation of concerns:

### 📁 Project Structure

```
BoosterPackSimulator/
├── Models/
│   └── BoosterPackState.swift          # State management and business logic
├── Views/
│   ├── Components/
│   │   ├── PackView.swift              # Booster pack visual component
│   │   ├── CardRevealView.swift        # Card reveal experience
│   │   ├── EnhancedCardRevealView.swift # Enhanced card reveal with animations
│   │   └── PackControlsView.swift      # Control buttons component
│   └── BoosterPackFlowView.swift       # Main flow orchestration
├── Animation/
│   └── AnimationCoordinator.swift      # Centralized animation management
├── Configuration/
│   └── AppConfiguration.swift          # App-wide configuration
├── Card.swift                          # Card data model
├── CardView.swift                      # Individual card display
├── ModernButton.swift                  # Reusable button component
├── HapticManager.swift                 # Haptic feedback management
├── ParticleSystemView.swift            # Particle effects
└── ContentView.swift                   # App entry point
```

### 🔄 State Management

The app uses a **ViewModel-based architecture** with `@ObservableObject` for state management:

- **BoosterPackViewModel**: Manages the entire pack opening flow
- **Flow States**: Clear state machine for pack generation, opening, and reveal
- **Animation Phases**: Coordinated animation phases with proper timing

### 🎨 UI Components

Each UI component is **focused and reusable**:

- **PackView**: Displays the booster pack with animations
- **CardRevealView**: Handles the card reveal experience
- **PackControlsView**: Manages user interactions
- **ModernButton**: Reusable button with animations

### ⚙️ Configuration System

Centralized configuration for easy maintenance:

```swift
// Animation settings
AppConfiguration.Animation.packGenerationDuration

// Visual settings
AppConfiguration.Visual.packWidth

// Game settings
AppConfiguration.Game.cardsPerPack

// Feature flags
FeatureFlags.enableEnhancedAnimations
```

## 🚀 Getting Started

### Prerequisites

- Xcode 15.0+
- iOS 17.0+
- Swift 5.9+

### Installation

1. Clone the repository
2. Open `BoosterPackSimulator.xcodeproj` in Xcode
3. Build and run the project

### Usage

1. **Generate Pack**: Tap "Generate New Pack" to create a new booster pack
2. **Open Pack**: Tap "Open Pack!" to start the opening animation
3. **Reveal Cards**: Watch the cards reveal with celebration effects
4. **Reset**: Tap "Open Another Pack" to start over

## 🎭 Animation System

The app features a sophisticated animation system:

### Animation Coordinator

- **Centralized Management**: All animations coordinated through `AnimationCoordinator`
- **Phase-based**: Clear animation phases with proper timing
- **Haptic Integration**: Automatic haptic feedback for each animation phase

### Animation Phases

1. **Pack Generation**: Scale and rotation animations
2. **Pack Opening**: Explosion and particle effects
3. **Card Reveal**: Staggered card animations
4. **Celebration**: Rarity burst and celebration effects

## 🎨 Design System

### Color Palette

- **Primary**: Purple and blue gradients
- **Celebration**: Yellow, orange, red, and pink gradients
- **Rarity Colors**: Gray (Common), Green (Uncommon), Blue (Rare), Orange (Mythic)

### Typography

- **System Fonts**: SF Pro with rounded design
- **Hierarchy**: Clear typography scale for different content types
- **Accessibility**: Proper font scaling and contrast

### Spacing

- **Consistent Spacing**: 8pt grid system
- **Component Spacing**: Proper spacing between UI elements
- **Section Spacing**: Clear visual hierarchy

## 🔧 Customization

### Adding New Cards

1. Add card data to `Card.sampleCards`
2. Cards automatically use the rarity system
3. Visual styling adapts to card properties

### Modifying Animations

1. Update timing in `AppConfiguration.Animation`
2. Modify animation phases in `AnimationCoordinator`
3. Adjust visual effects in individual components

### Changing Rarity Weights

```swift
// In AppConfiguration.swift
static let rarityWeights: [Card.Rarity: Double] = [
    .common: 0.60,    // 60% chance
    .uncommon: 0.25,  // 25% chance
    .rare: 0.12,      // 12% chance
    .mythic: 0.03     // 3% chance
]
```

## ♿ Accessibility

The app includes comprehensive accessibility support:

- **VoiceOver**: Proper labels and hints for all interactive elements
- **Dynamic Type**: Text scales with system font size
- **High Contrast**: Support for high contrast mode
- **Reduced Motion**: Respects system accessibility settings

## 🧪 Testing

### Unit Testing

- ViewModel logic can be easily unit tested
- Business logic separated from UI concerns
- Mock data available for testing

### UI Testing

- Clear component boundaries enable UI testing
- Accessibility identifiers for test automation
- Predictable state management

## 🔮 Future Enhancements

- **Sound Effects**: Audio feedback for animations
- **Analytics**: User interaction tracking
- **Multiple Packs**: Support for opening multiple packs
- **Card Collection**: Persistent card collection system
- **Social Features**: Share rare card discoveries

## 📱 Requirements

- **iOS Version**: 17.0+
- **Device Support**: iPhone and iPad
- **Orientation**: Portrait and landscape
- **Accessibility**: VoiceOver, Dynamic Type, High Contrast

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Follow the existing architecture patterns
4. Add tests for new functionality
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- SwiftUI for the modern UI framework
- SF Symbols for beautiful icons
- iOS Haptic Engine for immersive feedback
