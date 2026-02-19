//
//  GameViewModel.swift
//  80CircusSparks
//
//  Created by Роман Главацкий on 05.02.2026.
//

import SwiftUI
import Combine

final class GameViewModel: ObservableObject {

    @Published var sparks: [Spark] = []
    @Published var attention: Double = 50
    @Published var lives: Int = 3
    @Published var comboText: String?
    @Published var isGameOver: Bool = false
    @Published var score: Int = 0
    @Published var elapsedSeconds: Int = 0
    @Published var achievedCombos: Int = 0
    @Published var currentStreak: Int = 0
    @Published var multiplier: Double = 1.0
    @Published var lastRewardTickets: Int = 0
    @Published var lastRewardTitle: String?

    let mode: GameMode
    let level: GameLevel?

    private let progression: ProgressionViewModel?
    private var lastTricks: [SparkType] = []
    private var mistakeCount: Int = 0

    init(
        mode: GameMode,
        level: GameLevel? = nil,
        progression: ProgressionViewModel? = nil
    ) {
        self.mode = mode
        self.level = level
        self.progression = progression
    }

    func startShow() {
        // base 3 lives plus extra from upgrades
        if let progression {
            lives = 3 + max(0, progression.extraLifeLevel - 1)
        } else {
            lives = 3
        }
        attention = 60
        isGameOver = false
        lastTricks.removeAll()
        comboText = nil
        score = 0
        elapsedSeconds = 0
        achievedCombos = 0
        mistakeCount = 0
        currentStreak = 0
        multiplier = 1.0
        lastRewardTickets = 0
        lastRewardTitle = nil

        sparks = [
            // Slow, majestic lions
            Spark(type: .lion, angle: -Double.pi / 2, angularVelocity: 0.10),
            // Fast, playful monkeys
            Spark(type: .monkey, angle: Double.pi / 6, angularVelocity: -0.18),
            // Unpredictable torch artists
            Spark(type: .torch, angle: 5 * Double.pi / 6, angularVelocity: 0.14)
        ]
    }

    func tick() {
        guard !isGameOver else { return }

        elapsedSeconds += 1

        let drainMultiplier: Double
        switch mode {
        case .quickShow: drainMultiplier = 1.0
        case .campaignLevel: drainMultiplier = 1.1
        case .timeAttack: drainMultiplier = 1.4
        case .perfectShow: drainMultiplier = 1.2
        case .comboRush: drainMultiplier = 1.3
        }

        attention = max(0, attention - 1.5 * drainMultiplier)

        if attention <= 0 {
            endShow()
        }

        if let timeLimit = level?.timeLimitSeconds,
           elapsedSeconds >= timeLimit {
            endShow()
        }

        for index in sparks.indices {
            if sparks[index].isOnCooldown {
                let baseStep = 0.15
                let speedBoost: Double
                if let progression {
                    // each cooldown level speeds recovery by ~10%
                    speedBoost = 1.0 + 0.1 * Double(max(0, progression.cooldownLevel - 1))
                } else {
                    speedBoost = 1.0
                }

                sparks[index].cooldownProgress -= baseStep * speedBoost
                if sparks[index].cooldownProgress <= 0 {
                    sparks[index].cooldownProgress = 0
                    sparks[index].isOnCooldown = false
                }
            }
        }

        // Continuous movement around arena
        withAnimation(.linear(duration: 0.7)) {
            for index in sparks.indices {
                sparks[index].angle += sparks[index].angularVelocity
            }
        }
    }

    func performTrick(for sparkID: UUID, gesture: SparkGestureKind) {
        guard !isGameOver else { return }

        guard let index = sparks.firstIndex(where: { $0.id == sparkID }) else { return }

        var spark = sparks[index]

        if spark.isOnCooldown {
            registerMistake()
            return
        }

        let expectedGesture = spark.type.expectedGesture
        guard gesture == expectedGesture else {
            registerMistake()
            return
        }

        let basePoints = boostedBasePoints(for: spark.type)
        let bonusMultiplier = comboMultiplier(for: spark.type)
        let gainedAttention = Double(basePoints) * bonusMultiplier

        withAnimation(.spring(response: 0.3, dampingFraction: 0.6, blendDuration: 0.1)) {
            attention = min(100, attention + gainedAttention)
            spark.isPerforming = true
        }

        spark.isOnCooldown = true
        spark.cooldownProgress = 1.0
        sparks[index] = spark

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            guard let self else { return }
            if let currentIndex = self.sparks.firstIndex(where: { $0.id == sparkID }) {
                self.sparks[currentIndex].isPerforming = false
            }
        }

        lastTricks.append(spark.type)
        if lastTricks.count > 6 {
            lastTricks.removeFirst(lastTricks.count - 6)
        }

        checkCombos()

        currentStreak += 1
        updateMultiplier()

        score += Int(gainedAttention * multiplier)
    }

    private func boostedBasePoints(for type: SparkType) -> Int {
        let base = type.baseAttentionValue
        guard let progression else { return base }

        let bonus: Int
        switch type {
        case .lion:
            bonus = progression.lionLevel - 1
        case .monkey:
            bonus = progression.monkeyLevel - 1
        case .torch:
            bonus = progression.torchLevel - 1
        }

        return base + max(0, bonus)
    }

    private func updateMultiplier() {
        switch currentStreak {
        case 0..<3:
            multiplier = 1.0
        case 3..<7:
            multiplier = 1.3
        case 7..<12:
            multiplier = 1.7
        default:
            multiplier = 2.2
        }
    }

    private func comboMultiplier(for type: SparkType) -> Double {
        guard let last = lastTricks.last else { return 1.0 }
        if last == type {
            return 1.25
        }
        return 1.0
    }

    private func checkCombos() {
        guard lastTricks.count >= 3 else { return }

        let lastThree = Array(lastTricks.suffix(3))

        if lastThree == [.lion, .monkey, .lion] {
            awardCombo(named: "Sunbeam Combo", bonus: 10)
        } else if lastThree == [.monkey, .torch, .monkey] {
            awardCombo(named: "Jungle of Fire", bonus: 12)
        } else if lastTricks.count >= 6,
                  Set(lastTricks.suffix(6)).count == 3 {
            awardCombo(named: "Grand Finale", bonus: 20)
        }
    }

    private func awardCombo(named name: String, bonus: Double) {
        withAnimation(.spring()) {
            comboText = "\(name)! Audience goes wild!"
            attention = min(100, attention + bonus)
        }

        achievedCombos += 1
        score += Int(bonus * 2 * multiplier)

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            guard let self else { return }
            withAnimation(.easeOut) {
                if self.comboText?.hasPrefix(name) == true {
                    self.comboText = nil
                }
            }
        }
    }

    private func registerMistake() {
        lives -= 1
        mistakeCount += 1
        withAnimation(.easeInOut(duration: 0.2)) {
            attention = max(0, attention - 6)
        }

        currentStreak = 0
        multiplier = 1.0

        if let allowedMistakes = level?.maxMistakes,
           mistakeCount > allowedMistakes {
            endShow()
            return
        }

        if mode == .perfectShow && mistakeCount > 0 {
            endShow()
            return
        }

        if lives <= 0 || attention <= 0 {
            endShow()
        }
    }

    private func endShow() {
        isGameOver = true

        // Use accumulated score for rewards so even failed shows give something
        let performanceScore = max(0, score)
        if let progression {
            let tickets = progression.applyReward(
                attentionScore: Double(performanceScore),
                combos: achievedCombos,
                mode: mode
            )
            lastRewardTickets = tickets
            lastRewardTitle = rewardTitle(for: performanceScore, combos: achievedCombos)
        }

        if let level, let progression {
            let reachedTarget = attention >= level.targetAttention
            let metCombos = achievedCombos >= level.requiredCombos

            if reachedTarget && metCombos {
                progression.campaignProgress.completedLevelIDs.insert(level.id)
                progression.campaignProgress.unlockedLevelIDs.insert(level.id + 1)
            }
        }
    }

    private func rewardTitle(for score: Int, combos: Int) -> String {
        switch score {
        case 0..<50:
            return "Warm-up Crowd"
        case 50..<150:
            return combos >= 2 ? "Solid Applause" : "Short Show"
        case 150..<300:
            return combos >= 3 ? "Standing Ovation" : "Big Night"
        default:
            return combos >= 4 ? "Legendary Finale" : "Grand Performance"
        }
    }
}
