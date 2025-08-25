import SwiftUI

struct ParticleSystemView: View {
    @State private var particles: [Particle] = []
    @State private var animationTimer: Timer?
    
    private let particleCount = 25
    
    var body: some View {
        ZStack {
            ForEach(particles, id: \.id) { particle in
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [particle.color, particle.color.opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: particle.size, height: particle.size)
                    .position(x: particle.position.x, y: particle.position.y)
                    .opacity(particle.opacity)
                    .scaleEffect(particle.scale)
                    .blur(radius: particle.blur)
            }
        }
        .frame(width: 300, height: 400)
        .onAppear {
            createParticles()
            startAnimation()
        }
        .onDisappear {
            stopAnimation()
        }
    }
    
    private func createParticles() {
        particles = []
        let colors: [Color] = [.yellow, .orange, .red, .purple, .blue, .green, .pink]
        
        for _ in 0..<particleCount {
            let particle = Particle(
                id: UUID(),
                position: CGPoint(x: 150, y: 200), // Center position
                velocity: CGPoint(
                    x: Double.random(in: -150...150),
                    y: Double.random(in: -200...50)
                ),
                size: Double.random(in: 4...12),
                color: colors.randomElement() ?? .yellow,
                opacity: 1.0,
                scale: 1.0,
                blur: 0,
                lifetime: Double.random(in: 0.8...1.5)
            )
            particles.append(particle)
        }
    }
    
    private func startAnimation() {
        animationTimer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { _ in
            updateParticles()
        }
    }
    
    private func stopAnimation() {
        animationTimer?.invalidate()
        animationTimer = nil
    }
    
    private func updateParticles() {
        for i in 0..<particles.count {
            // Update position based on velocity
            particles[i].position.x += particles[i].velocity.x * 0.016
            particles[i].position.y += particles[i].velocity.y * 0.016
            
            // Apply gravity
            particles[i].velocity.y += 300 * 0.016
            
            // Apply air resistance
            particles[i].velocity.x *= 0.995
            particles[i].velocity.y *= 0.995
            
            // Update lifetime
            particles[i].lifetime -= 0.016
            
            // Fade out based on lifetime
            particles[i].opacity = max(0, particles[i].lifetime / 1.5)
            particles[i].scale = particles[i].opacity
            particles[i].blur = (1 - particles[i].opacity) * 2
        }
        
        // Remove dead particles
        particles.removeAll { $0.lifetime <= 0 }
    }
}

struct Particle {
    let id: UUID
    var position: CGPoint
    var velocity: CGPoint
    let size: Double
    let color: Color
    var opacity: Double
    var scale: Double
    var blur: Double
    var lifetime: Double
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        ParticleSystemView()
    }
}