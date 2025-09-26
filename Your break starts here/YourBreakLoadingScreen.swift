import SwiftUI

// MARK: - Протоколы для улучшения расширяемости

protocol ProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol BackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Расширенная структура загрузки

struct YourBreakLoadingOverlay: View, ProgressDisplayable {
    let progress: Double
    @State private var pulse = false
    var progressPercentage: Int { Int(progress * 100) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Modern gradient background with subtle noise-like overlay
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: "#0F2027"),
                        Color(hex: "#203A43"),
                        Color(hex: "#2C5364"),
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                .overlay(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.07),
                            Color.clear,
                        ]),
                        center: .center,
                        startRadius: 0,
                        endRadius: max(geo.size.width, geo.size.height)
                    )
                )

                VStack(spacing: 24) {
                    // Circular progress wheel
                    YourBreakProgressBar(value: progress)
                        .frame(width: min(geo.size.width, geo.size.height) * 0.34,
                               height: min(geo.size.width, geo.size.height) * 0.34)

                    // English loading label
                    Text("Loading \(progressPercentage)%")
                        .font(.system(size: 22, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                        .opacity(0.95)
                        .shadow(color: .black.opacity(0.25), radius: 6, y: 2)
                }
                .padding(24)
                .background(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(LinearGradient(
                            colors: [Color.white.opacity(0.25), Color.clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ), lineWidth: 1)
                )
                .cornerRadius(20)
                .shadow(color: .black.opacity(0.35), radius: 18, y: 10)
                .scaleEffect(pulse ? 1.01 : 0.99)
                .animation(
                    Animation.easeInOut(duration: 1.2).repeatForever(autoreverses: true),
                    value: pulse
                )
                .onAppear { pulse = true }
            }
        }
    }
}

// MARK: - Фоновые представления

struct YourBreakBackground: View, BackgroundProviding {
    func makeBackground() -> some View {
        Image("background")
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
    }

    var body: some View {
        makeBackground()
    }
}

// MARK: - Circular progress wheel with animations

struct YourBreakProgressBar: View {
    let value: Double
    @State private var rotate = false
    @State private var glow = false

    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            ZStack {
                // Background track
                Circle()
                    .stroke(style: StrokeStyle(lineWidth: size * 0.08, lineCap: .round))
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.10), Color.white.opacity(0.03)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                // Progress arc
                Circle()
                    .trim(from: 0, to: max(0.02, min(1.0, value)))
                    .stroke(
                        AngularGradient(
                            gradient: Gradient(colors: [
                                Color(hex: "#00D4FF"),
                                Color(hex: "#7B68EE"),
                                Color(hex: "#FF6EC7"),
                                Color(hex: "#00D4FF"),
                            ]),
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: size * 0.10, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .shadow(color: Color(hex: "#00D4FF").opacity(glow ? 0.8 : 0.4), radius: glow ? 18 : 8)
                    .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: glow)

                // Rotating highlight to give motion even when value is static
                Circle()
                    .trim(from: 0.0, to: 0.15)
                    .stroke(
                        LinearGradient(colors: [Color.white.opacity(0.9), Color.clear], startPoint: .top, endPoint: .bottom),
                        style: StrokeStyle(lineWidth: size * 0.10, lineCap: .round)
                    )
                    .rotationEffect(.degrees(rotate ? 360 : 0))
                    .blendMode(.screen)
                    .animation(.linear(duration: 1.2).repeatForever(autoreverses: false), value: rotate)

                // Center label
                VStack(spacing: 2) {
                    Text("YourBreak")
                        .font(.system(size: size * 0.16, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .opacity(0.9)
                    Text("Please wait")
                        .font(.system(size: size * 0.10, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.85))
                }
            }
            .onAppear {
                rotate = true
                glow = true
            }
        }
    }
}

private struct ProgressParticle {
    let x: CGFloat
    let y: CGFloat
    let opacity: Double
}

// MARK: - Превью

#Preview("Vertical") {
    YourBreakLoadingOverlay(progress: 0.42)
}

#Preview("Horizontal") {
    YourBreakLoadingOverlay(progress: 0.76)
        .previewInterfaceOrientation(.landscapeRight)
}
