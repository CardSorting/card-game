import SwiftUI

struct ContentView: View {
    @StateObject private var boosterPack = BoosterPack()
    @State private var showCards = false
    @State private var animatePackOpen = false
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.purple.opacity(0.3), .blue.opacity(0.2)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text("Booster Pack Simulator")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                if !showCards {
                    VStack(spacing: 20) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(
                                    LinearGradient(
                                        colors: [.purple, .blue],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 200, height: 280)
                                .scaleEffect(animatePackOpen ? 1.1 : 1.0)
                                .rotation3DEffect(
                                    .degrees(animatePackOpen ? 5 : 0),
                                    axis: (x: 1, y: 1, z: 0)
                                )
                            
                            VStack {
                                Image(systemName: "gift.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(.white)
                                
                                Text("BOOSTER PACK")
                                    .font(.headline)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                
                                Text("1 Card")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.8))
                            }
                        }
                        
                        Button(action: {
                            generateNewPack()
                        }) {
                            Text("Generate New Pack")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 30)
                                .padding(.vertical, 15)
                                .background(
                                    RoundedRectangle(cornerRadius: 25)
                                        .fill(.green)
                                )
                        }
                        .disabled(boosterPack.cards.isEmpty == false && !showCards)
                        
                        if !boosterPack.cards.isEmpty {
                            Button(action: {
                                openPack()
                            }) {
                                Text("Open Pack!")
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 40)
                                    .padding(.vertical, 20)
                                    .background(
                                        RoundedRectangle(cornerRadius: 30)
                                            .fill(.orange)
                                    )
                            }
                        }
                    }
                } else {
                    VStack(spacing: 20) {
                        Text("Your Card!")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        VStack {
                            ForEach(boosterPack.cards) { card in
                                CardView(card: card)
                            }
                        }
                        
                        Button(action: {
                            resetPack()
                        }) {
                            Text("Open Another Pack")
                                .font(.headline)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 25)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(.blue)
                                )
                        }
                    }
                }
            }
            .padding()
        }
        .onAppear {
            boosterPack.generatePack()
        }
    }
    
    private func generateNewPack() {
        withAnimation(.easeInOut(duration: 0.5)) {
            boosterPack.generatePack()
        }
    }
    
    private func openPack() {
        withAnimation(.easeInOut(duration: 0.8)) {
            animatePackOpen = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            withAnimation(.easeInOut(duration: 0.5)) {
                showCards = true
                boosterPack.openPack()
            }
        }
    }
    
    private func resetPack() {
        withAnimation(.easeInOut(duration: 0.5)) {
            showCards = false
            animatePackOpen = false
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            boosterPack.generatePack()
        }
    }
}

#Preview {
    ContentView()
}