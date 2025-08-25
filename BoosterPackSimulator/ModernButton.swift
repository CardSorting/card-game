import SwiftUI

struct ModernButton: View {
    let title: String
    let icon: String
    let color: Color
    var isPrimary: Bool = false
    var isDisabled: Bool = false
    let action: () -> Void
    
    @State private var isPressed = false
    @State private var shimmerOffset: CGFloat = -200
    
    var body: some View {
        Button(action: {
            if !isDisabled {
                action()
            }
        }) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: isPrimary ? 24 : 18, weight: .semibold))
                
                Text(title)
                    .font(.system(isPrimary ? .title2 : .headline, design: .rounded, weight: .bold))
            }
            .foregroundColor(.white)
            .padding(.horizontal, isPrimary ? 40 : 30)
            .padding(.vertical, isPrimary ? 20 : 15)
            .background(
                ZStack {
                    // Main background
                    RoundedRectangle(cornerRadius: isPrimary ? 30 : 25)
                        .fill(
                            LinearGradient(
                                colors: isDisabled ? 
                                    [Color.gray.opacity(0.6), Color.gray.opacity(0.4)] :
                                    [color, color.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    // Shimmer effect
                    if !isDisabled {
                        RoundedRectangle(cornerRadius: isPrimary ? 30 : 25)
                            .fill(
                                LinearGradient(
                                    colors: [.clear, .white.opacity(0.3), .clear],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .mask(
                                Rectangle()
                                    .fill(LinearGradient(
                                        colors: [.clear, .black, .clear],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    ))
                                    .rotationEffect(.degrees(30))
                                    .offset(x: shimmerOffset)
                            )
                    }
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: isPrimary ? 30 : 25)
                    .stroke(
                        LinearGradient(
                            colors: [.white.opacity(0.4), .clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(
                color: isDisabled ? .clear : color.opacity(0.4),
                radius: isPrimary ? 15 : 10,
                x: 0,
                y: isPrimary ? 8 : 5
            )
        }
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .opacity(isDisabled ? 0.6 : 1.0)
        .disabled(isDisabled)
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = pressing
            }
        }, perform: {})
        .onAppear {
            startShimmerAnimation()
        }
        .accessibilityLabel(title)
        .accessibilityHint(isDisabled ? "Button is disabled" : "Double tap to \(title.lowercased())")
    }
    
    private func startShimmerAnimation() {
        guard !isDisabled else { return }
        
        withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: false)) {
            shimmerOffset = 200
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        ModernButton(
            title: "Primary Button",
            icon: "star.fill",
            color: .blue,
            isPrimary: true
        ) {
            print("Primary tapped")
        }
        
        ModernButton(
            title: "Secondary Button",
            icon: "heart.fill",
            color: .red
        ) {
            print("Secondary tapped")
        }
        
        ModernButton(
            title: "Disabled Button",
            icon: "xmark",
            color: .gray,
            isDisabled: true
        ) {
            print("Disabled tapped")
        }
    }
    .padding()
    .background(Color.black.ignoresSafeArea())
}