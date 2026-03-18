import SwiftUI

// MARK: - Product 3D Viewer

struct Product3DViewer: View {
    let product: Product
    @State private var rotationY: Double = 0
    @State private var rotationX: Double = 0
    @State private var autoRotate = true
    @State private var scale: Double = 1.0
    @State private var showHint = true
    @State private var glowPhase: Double = 0

    var body: some View {
        ZStack {
            RadialGradient(
                colors: [Color(red: 0.10, green: 0.13, blue: 0.20), Color(red: 0.05, green: 0.06, blue: 0.10)],
                center: .center, startRadius: 20, endRadius: 400
            ).ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(product.code)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.5))
                        Text(product.name)
                            .font(.title3.bold())
                            .foregroundStyle(.white)
                    }
                    Spacer()
                    StatusBadge(text: "3D", color: AppColors.accent)
                }
                .padding()

                Spacer()

                ZStack {
                    // Glow background
                    Circle()
                        .fill(RadialGradient(
                            colors: [AppColors.accent.opacity(0.15 + 0.08 * sin(glowPhase)), .clear],
                            center: .center, startRadius: 30, endRadius: 170
                        ))
                        .frame(width: 300, height: 300)
                        .blur(radius: 20)

                    // Shadow under model
                    Ellipse()
                        .fill(Color.white.opacity(0.04))
                        .frame(width: 180, height: 35)
                        .offset(y: 115)
                        .blur(radius: 8)

                    // 3D icon
                    Image(systemName: product.effectiveImageName)
                        .font(.system(size: 115, weight: .thin))
                        .foregroundStyle(LinearGradient(
                            colors: [Color(red: 0.55, green: 0.62, blue: 0.72),
                                     Color(red: 0.78, green: 0.82, blue: 0.90),
                                     Color(red: 0.55, green: 0.62, blue: 0.72)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ))
                        .shadow(color: AppColors.accent.opacity(0.4), radius: 25)
                        .shadow(color: .black.opacity(0.5), radius: 20, x: 8, y: 12)
                        .scaleEffect(scale)
                        .rotation3DEffect(.degrees(rotationY), axis: (x: 0, y: 1, z: 0), perspective: 0.6)
                        .rotation3DEffect(.degrees(rotationX * 0.3), axis: (x: 1, y: 0, z: 0), perspective: 0.6)
                }
                .gesture(DragGesture()
                    .onChanged { val in
                        autoRotate = false
                        showHint = false
                        rotationY = val.translation.width * 0.8
                        rotationX = val.translation.height * 0.3
                    }
                    .onEnded { _ in
                        withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) { rotationX = 0 }
                    }
                )
                .gesture(MagnificationGesture()
                    .onChanged { val in scale = min(max(Double(val), 0.6), 1.8) }
                    .onEnded { _ in withAnimation(.spring(response: 0.4)) { scale = 1.0 } }
                )

                Spacer()

                if showHint {
                    HStack(spacing: 6) {
                        Image(systemName: "hand.draw").font(.caption)
                        Text("Arraste para girar · Pinça para zoom").font(.caption)
                    }
                    .foregroundStyle(.white.opacity(0.4))
                    .padding(.bottom, 4)
                    .transition(.opacity)
                }

                VStack(spacing: 14) {
                    Text(product.shortDescription)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)

                    HStack(spacing: 16) {
                        Button {
                            withAnimation(.spring(response: 0.5)) {
                                rotationY = 0; rotationX = 0; scale = 1.0; autoRotate = true
                            }
                        } label: {
                            Label("Resetar", systemImage: "arrow.counterclockwise")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.7))
                                .padding(.horizontal, 16).padding(.vertical, 10)
                                .background(Color.white.opacity(0.10))
                                .clipShape(Capsule())
                        }

                        Button {
                            withAnimation(.spring(response: 0.3)) { autoRotate.toggle() }
                        } label: {
                            Label(autoRotate ? "Pausar" : "Girar",
                                  systemImage: autoRotate ? "pause.fill" : "play.fill")
                                .font(.subheadline)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 16).padding(.vertical, 10)
                                .background(AppColors.accent)
                                .clipShape(Capsule())
                        }
                    }
                }
                .padding(.bottom, 36)
            }
        }
        .onAppear { startAutoRotation(); startGlow()
            DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                withAnimation { showHint = false }
            }
        }
    }

    func startAutoRotation() {
        func tick() {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.03) {
                if autoRotate { rotationY += 0.4; if rotationY > 360 { rotationY -= 360 } }
                tick()
            }
        }
        tick()
    }

    func startGlow() {
        func pulse() {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { glowPhase += 0.05; pulse() }
        }
        pulse()
    }
}

// MARK: - ProductHero3DCard

struct ProductHero3DCard: View {
    let product: Product
    let price: String
    @State private var heroRotation: Double = 0
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.10, green: 0.13, blue: 0.22), Color(red: 0.14, green: 0.18, blue: 0.30)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
                Circle()
                    .fill(AppColors.accent.opacity(0.08))
                    .frame(width: 180, height: 180)
                    .blur(radius: 30)
                    .offset(x: 20, y: -10)

                VStack(spacing: 12) {
                    Image(systemName: product.effectiveImageName)
                        .font(.system(size: 64, weight: .thin))
                        .foregroundStyle(LinearGradient(
                            colors: [.white.opacity(0.7), .white.opacity(0.95), .white.opacity(0.7)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ))
                        .shadow(color: AppColors.accent.opacity(0.5), radius: 15)
                        .rotation3DEffect(.degrees(heroRotation), axis: (x: 0, y: 1, z: 0), perspective: 0.8)
                        .frame(height: 90)

                    HStack(spacing: 4) {
                        Image(systemName: "hand.draw").font(.system(size: 9))
                        Text("Toque para ver em 3D").font(.system(size: 9))
                    }
                    .foregroundStyle(.white.opacity(0.35))
                }
            }
            .frame(height: 180)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    StatusBadge(text: "Destaque", color: AppColors.accent)
                    Spacer()
                    Text(price).font(.subheadline.bold()).foregroundStyle(AppColors.accent)
                }
                Text(product.name).font(.headline).foregroundStyle(AppColors.primary)
                Text(product.shortDescription)
                    .font(.caption).foregroundStyle(.secondary).lineLimit(2)
            }
            .padding(14)
            .background(AppColors.cardBg)
        }
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
        .scaleEffect(appeared ? 1 : 0.95)
        .opacity(appeared ? 1 : 0)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) { appeared = true }
            startHeroSpin()
        }
    }

    func startHeroSpin() {
        func tick() {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.04) {
                heroRotation += 0.3; if heroRotation > 360 { heroRotation -= 360 }; tick()
            }
        }
        tick()
    }
}
