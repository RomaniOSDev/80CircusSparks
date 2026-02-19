//
//  GameView.swift
//  80CircusSparks
//
//  Created by Роман Главацкий on 05.02.2026.
//

import SwiftUI
import Combine

// MARK: - Game View

struct GameView: View {
    private let progression: ProgressionViewModel
    @StateObject private var viewModel: GameViewModel
    @State private var gameTimer = Timer.publish(every: 0.7, on: .main, in: .common).autoconnect()
    @State private var isGuideExpanded: Bool = true
    @Environment(\.dismiss) private var dismiss

    private let mode: GameMode
    private let level: GameLevel?

    init(mode: GameMode = .quickShow, level: GameLevel? = nil, progression: ProgressionViewModel) {
        self.mode = mode
        self.level = level
        self.progression = progression
        _viewModel = StateObject(wrappedValue: GameViewModel(mode: mode, level: level, progression: progression))
    }

    var body: some View {
        ZStack {
            CircusGradientBackground()

            GeometryReader { geometry in
                ZStack {
                    AudienceStands(
                        attention: viewModel.attention,
                        lightingLevel: progression.lightingLevel
                    )

                    CircusArenaBackground()

                    ArenaLightingOverlay(
                        attention: viewModel.attention,
                        lightingLevel: progression.lightingLevel
                    )

                    SparksLayer(geometry: geometry, viewModel: viewModel)

                    VStack {
                        GameHUD(viewModel: viewModel)
                            .padding(.top, 24)
                            .padding(.horizontal, 20)

                        Spacer()

                        if let combo = viewModel.comboText {
                            Text(combo)
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(.sparkTorchRed)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(
                                    Capsule()
                                        .fill(Color.white.opacity(0.12))
                                )
                                .shadow(color: .black.opacity(0.4), radius: 8, x: 0, y: 4)
                                .transition(.move(edge: .top).combined(with: .opacity))
                                .padding(.bottom, 12)
                        }

                        if isGuideExpanded {
                            GameLegend()
                                .padding(.horizontal, 20)
                                .padding(.bottom, 8)
                                .transition(.move(edge: .bottom).combined(with: .opacity))

                            Button(action: {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.9)) {
                                    isGuideExpanded = false
                                }
                            }) {
                                Text("Hide Guide")
                                    .font(.caption.bold())
                                    .foregroundColor(.white.opacity(0.85))
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 6)
                                    .background(
                                        Capsule()
                                            .stroke(Color.white.opacity(0.6), lineWidth: 1)
                                    )
                            }
                            .padding(.bottom, 20)
                        } else {
                            Button(action: {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.9)) {
                                    isGuideExpanded = true
                                }
                            }) {
                                HStack(spacing: 6) {
                                    Image(systemName: "questionmark.circle")
                                    Text("Show Trick Guide")
                                }
                                .font(.caption.bold())
                                .foregroundColor(.circusBackground)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 7)
                                .background(
                                    Capsule()
                                        .fill(Color.sparkLionYellow)
                                        .shadow(color: .black.opacity(0.4), radius: 6, x: 0, y: 3)
                                )
                            }
                            .padding(.bottom, 24)
                        }
                    }
                }
            }
        }
        .onAppear {
            viewModel.startShow()
        }
        .onReceive(gameTimer) { _ in
            viewModel.tick()
        }
        .alert("Show Over", isPresented: $viewModel.isGameOver) {
            Button("Play Again") {
                viewModel.startShow()
            }
            Button("Back to Menu", role: .cancel) {
                // Сбрасываем флаг, чтобы алерт не появлялся повторно при переходе
                viewModel.isGameOver = false
                dismiss()
            }
        } message: {
            VStack(alignment: .leading, spacing: 6) {
                if let title = viewModel.lastRewardTitle {
                    Text(title)
                        .font(.headline)
                }

                Text("Score: \(viewModel.score)")
                    .font(.subheadline)

                if viewModel.lastRewardTickets > 0 {
                    Text("You earned \(viewModel.lastRewardTickets) tickets for this show.")
                        .font(.subheadline)
                } else {
                    Text("No tickets this time. Try chaining more combos!")
                        .font(.subheadline)
                }

                Text("The audience lost interest. Try to chain more tricks and combos!")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
    }
}

// MARK: - Subviews

struct CircusGradientBackground: View {
    var body: some View {
        LinearGradient(
            gradient: Gradient(colors: [.circusBackground, .circusArenaRed]),
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}

struct CircusArenaBackground: View {
    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height) * 0.8

            ZStack {
                Circle()
                    .fill(Color.circusArenaRed)
                    .frame(width: size, height: size)
                    .overlay(
                        Circle()
                            .strokeBorder(Color.white.opacity(0.18), lineWidth: 10)
                    )
                    .shadow(color: .black.opacity(0.5), radius: 18, x: 0, y: 10)

                Circle()
                    .strokeBorder(Color.white.opacity(0.12), lineWidth: 2)
                    .frame(width: size * 0.65, height: size * 0.65)

                Circle()
                    .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                    .frame(width: size * 0.4, height: size * 0.4)

                VStack {
                    Spacer()
                    HStack(spacing: 4) {
                        ForEach(0..<12) { index in
                            Circle()
                                .fill(index.isMultiple(of: 2) ? Color.white.opacity(0.55) : Color.white.opacity(0.15))
                                .frame(width: 6, height: 6)
                        }
                    }
                    .padding(.bottom, 24)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

struct ArenaLightingOverlay: View {
    let attention: Double
    let lightingLevel: Int

    private var intensity: Double {
        guard lightingLevel > 1 else { return 0.0 }
        let base = min(max(attention / 100.0, 0.0), 1.0)
        // lighting levels 2,3,... резко усиливают эффект
        let levelBoost = 0.4 + 0.25 * Double(lightingLevel - 1)
        return min(base * levelBoost, 1.0)
    }

    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height) * 0.95

            ZStack {
                if intensity > 0 {
                    // Color ring around arena
                    Circle()
                        .strokeBorder(
                            AngularGradient(
                                gradient: Gradient(colors: [
                                    .sparkLionYellow,
                                    .sparkMonkeyGreen,
                                    .sparkTorchRed,
                                    .sparkLionYellow
                                ]),
                                center: .center
                            ),
                            lineWidth: lightingLevel >= 3 ? 20 : 12
                        )
                        .frame(width: size, height: size)
                        .opacity(intensity * 0.7)

                    // Static colored beams
                    if lightingLevel >= 2 {
                        ForEach(0..<4, id: \.self) { index in
                            RadialGradient(
                                gradient: Gradient(colors: [
                                    beamColor(for: index).opacity(0.8),
                                    beamColor(for: index).opacity(0.0)
                                ]),
                                center: .top,
                                startRadius: 0,
                                endRadius: size * 0.7
                            )
                            .frame(width: size * 0.9, height: size * 0.9)
                            .rotationEffect(.degrees(Double(index) * 90))
                            .opacity(intensity * 0.8)
                            .blendMode(.screen)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .allowsHitTesting(false)
    }

    private func beamColor(for index: Int) -> Color {
        switch index % 3 {
        case 0: return .sparkLionYellow
        case 1: return .sparkMonkeyGreen
        default: return .sparkTorchRed
        }
    }
}

struct AudienceStands: View {
    let attention: Double
    let lightingLevel: Int

    private var brightness: Double {
        // 0...1 based on attention, boosted by lighting upgrades
        let base = min(max(attention / 100.0, 0.0), 1.0)
        let boost = 1.0 + 0.12 * Double(max(0, lightingLevel - 1))
        return min(base * boost, 1.0)
    }

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width

            VStack(spacing: 4) {
                // Push stands slightly below the HUD bar
                Spacer()
                    .frame(height: 70)

                HStack(spacing: 3) {
                    ForEach(0..<28, id: \.self) { index in
                        Circle()
                            .fill(lightColor(for: index))
                            .frame(width: 6, height: 6)
                    }
                }
                .padding(.horizontal, 24)

                HStack(spacing: 4) {
                    ForEach(0..<22, id: \.self) { index in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(seatColor(for: index))
                            .frame(width: width / 26, height: 10)
                    }
                }
                .padding(.horizontal, 32)

                Rectangle()
                    .fill(Color.black.opacity(0.5))
                    .frame(height: 2)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .allowsHitTesting(false)
    }

    private func lightColor(for index: Int) -> Color {
        let base = Color.white
        let color: Color
        if brightness > 0.7 {
            color = index.isMultiple(of: 3) ? .sparkLionYellow : base
        } else if brightness > 0.4 {
            color = index.isMultiple(of: 4) ? .sparkMonkeyGreen : base.opacity(0.8)
        } else {
            color = base.opacity(0.4)
        }
        return color.opacity(0.4 + brightness * 0.6)
    }

    private func seatColor(for index: Int) -> Color {
        let base = Color.circusBackground
        let intensity = 0.25 + brightness * 0.5
        return base
            .blend(with: .circusArenaRed, amount: intensity)
            .opacity(0.8)
    }
}

private extension Color {
    func blend(with other: Color, amount: Double) -> Color {
        let amount = min(max(amount, 0.0), 1.0)
        let ui1 = UIColor(self)
        let ui2 = UIColor(other)

        var r1: CGFloat = 0, g1: CGFloat = 0, b1: CGFloat = 0, a1: CGFloat = 0
        var r2: CGFloat = 0, g2: CGFloat = 0, b2: CGFloat = 0, a2: CGFloat = 0

        ui1.getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
        ui2.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)

        let r = r1 * (1 - amount) + r2 * amount
        let g = g1 * (1 - amount) + g2 * amount
        let b = b1 * (1 - amount) + b2 * amount
        let a = a1 * (1 - amount) + a2 * amount

        return Color(red: Double(r), green: Double(g), blue: Double(b), opacity: Double(a))
    }
}

struct SparksLayer: View {
    let geometry: GeometryProxy
    @ObservedObject var viewModel: GameViewModel

    var body: some View {
        let size = min(geometry.size.width, geometry.size.height) * 0.8
        let radius = size * 0.38
        let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)

        ZStack {
            ForEach(viewModel.sparks) { spark in
                let effectiveRadius = radius * (spark.isPerforming ? 0.92 : 1.0)
                let x = center.x + CGFloat(cos(spark.angle)) * effectiveRadius
                let y = center.y + CGFloat(sin(spark.angle)) * effectiveRadius

                switch spark.type {
                case .lion:
                    SparkView(
                        spark: spark,
                        position: CGPoint(x: x, y: y)
                    )
                    .gesture(
                        TapGesture()
                            .onEnded {
                                viewModel.performTrick(for: spark.id, gesture: .tap)
                            }
                    )
                case .monkey:
                    SparkView(
                        spark: spark,
                        position: CGPoint(x: x, y: y)
                    )
                    .gesture(
                        DragGesture(minimumDistance: 5)
                            .onEnded { value in
                                // ignore tiny accidental drags
                                let distance = hypot(value.translation.width, value.translation.height)
                                if distance >= 5 {
                                    viewModel.performTrick(for: spark.id, gesture: .drag)
                                }
                            }
                    )
                case .torch:
                    SparkView(
                        spark: spark,
                        position: CGPoint(x: x, y: y)
                    )
                    .gesture(
                        LongPressGesture(minimumDuration: 0.3)
                            .onEnded { _ in
                                viewModel.performTrick(for: spark.id, gesture: .longPress)
                            }
                    )
                }
            }
        }
    }
}

struct SparkView: View {
    let spark: Spark
    let position: CGPoint

    var body: some View {
        ZStack {
            // Outer glow pulse when performing
            if spark.isPerforming {
                Circle()
                    .strokeBorder(spark.type.color.opacity(0.7), lineWidth: 6)
                    .scaleEffect(1.8)
                    .blur(radius: 6)
                    .opacity(0.8)
                    .transition(.scale.combined(with: .opacity))
            }

            // Main spark body
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            spark.type.color,
                            spark.type.color.opacity(0.4)
                        ]),
                        center: .center,
                        startRadius: 4,
                        endRadius: 40
                    )
                )
                .overlay(
                    Circle()
                        .strokeBorder(Color.white.opacity(0.9), lineWidth: 3)
                )
                .shadow(color: spark.type.color.opacity(0.9), radius: spark.isPerforming ? 28 : 14, x: 0, y: 0)
                .scaleEffect(spark.isPerforming ? 1.45 : 1.0)
                .rotationEffect(.degrees(spark.isPerforming ? 12 : 0))
                .opacity(spark.isOnCooldown ? 0.55 : 1.0)

            Image(systemName: spark.type.iconName)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.circusBackground.opacity(0.95))

            VStack {
                Spacer()
                if spark.isOnCooldown {
                    Rectangle()
                        .fill(Color.black.opacity(0.4))
                        .frame(height: 4)
                        .overlay(
                            GeometryReader { proxy in
                                Rectangle()
                                    .fill(Color.white.opacity(0.9))
                                    .frame(width: proxy.size.width * max(0, CGFloat(spark.cooldownProgress)))
                            }
                        )
                }
            }
            .clipShape(Circle())
        }
        .frame(width: 70, height: 70)
        .position(position)
        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: spark.isPerforming)
        .animation(.linear(duration: 0.4), value: spark.cooldownProgress)
    }
}

struct GameHUD: View {
    @ObservedObject var viewModel: GameViewModel

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Audience Attention")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))

                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.white.opacity(0.18))

                        GeometryReader { proxy in
                            RoundedRectangle(cornerRadius: 6)
                                .fill(attentionColor)
                                .frame(width: proxy.size.width * CGFloat(viewModel.attention / 100.0))
                        }
                    }
                    .frame(height: 12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.white.opacity(0.45), lineWidth: 1)
                    )
                }

                Spacer()

                HStack(spacing: 4) {
                    ForEach(0..<3, id: \.self) { index in
                        Image(systemName: index < viewModel.lives ? "heart.fill" : "heart")
                            .foregroundColor(index < viewModel.lives ? .sparkTorchRed : .white.opacity(0.4))
                    }
                }
                .font(.system(size: 18))
            }

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 12) {
                        Text("Score: \(viewModel.score)")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.white)

                        if viewModel.multiplier > 1.0 {
                            Text("x\(String(format: "%.1f", viewModel.multiplier))")
                                .font(.caption.bold())
                                .foregroundColor(.circusBackground)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule()
                                        .fill(Color.sparkLionYellow)
                                )
                        }

                        if viewModel.achievedCombos > 0 {
                            Text("Combos: \(viewModel.achievedCombos)")
                                .font(.caption2)
                                .foregroundColor(.sparkMonkeyGreen)
                        }
                    }

                    HStack(spacing: 8) {
                        if let level = viewModel.level {
                            Text(level.title)
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.85))
                        } else {
                            Text(viewModel.mode.displayName)
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.85))
                        }

                        Text("•")
                            .foregroundColor(.white.opacity(0.6))

                        Text(timeString)
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                Spacer()
            }
        }
    }

    private var timeString: String {
        let minutes = viewModel.elapsedSeconds / 60
        let seconds = viewModel.elapsedSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private var attentionColor: Color {
        switch viewModel.attention {
        case 0..<30: return .sparkTorchRed
        case 30..<70: return .sparkMonkeyGreen
        default: return .sparkLionYellow
        }
    }
}

struct GameLegend: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Trick Guide")
                .font(.headline)
                .foregroundColor(.white)

            LegendRow(
                color: .sparkLionYellow,
                title: "Lion Sparks",
                description: "Tap to perform a royal leap through the ring."
            )

            LegendRow(
                color: .sparkMonkeyGreen,
                title: "Monkey Sparks",
                description: "Swipe across them to launch acrobatic flips."
            )

            LegendRow(
                color: .sparkTorchRed,
                title: "Torch Sparks",
                description: "Long-press to juggle and throw blazing torches."
            )

            Text("Chain tricks without mistakes to build powerful combos.")
                .font(.caption2)
                .foregroundColor(.white.opacity(0.75))
                .padding(.top, 4)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.black.opacity(0.28))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                )
        )
    }
}

struct LegendRow: View {
    let color: Color
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Circle()
                .fill(color)
                .frame(width: 16, height: 16)
                .shadow(color: color.opacity(0.7), radius: 6, x: 0, y: 0)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white)

                Text(description)
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.78))
            }
        }
    }
}

#Preview {
    GameView(mode: .quickShow, progression: ProgressionViewModel())
}

