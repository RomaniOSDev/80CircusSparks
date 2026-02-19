//
//  ProgressionViewModel.swift
//  80CircusSparks
//
//  Created by Роман Главацкий on 05.02.2026.
//

import Foundation
import Combine

final class ProgressionViewModel: ObservableObject {

    @Published var tickets: Int = 0

    @Published var lionLevel: Int = 1
    @Published var monkeyLevel: Int = 1
    @Published var torchLevel: Int = 1

    // Arena and meta upgrades
    @Published var lightingLevel: Int = 1
    @Published var extraLifeLevel: Int = 1
    @Published var cooldownLevel: Int = 1

    @Published var campaignProgress = CampaignProgress(
        unlockedLevelIDs: Set([1]),
        completedLevelIDs: []
    )

    func costForNextLevel(currentLevel: Int) -> Int {
        max(10, currentLevel * 15)
    }

    func canUpgrade(currentLevel: Int) -> Bool {
        tickets >= costForNextLevel(currentLevel: currentLevel)
    }

    @discardableResult
    func applyReward(attentionScore: Double, combos: Int, mode: GameMode) -> Int {
        let base = Int(attentionScore / 5.0)
        let comboBonus = combos * 2
        let modeMultiplier: Double

        switch mode {
        case .quickShow: modeMultiplier = 1.0
        case .campaignLevel: modeMultiplier = 1.3
        case .timeAttack: modeMultiplier = 1.4
        case .perfectShow: modeMultiplier = 1.6
        case .comboRush: modeMultiplier = 1.5
        }

        let reward = Int(Double(base + comboBonus) * modeMultiplier)
        let clamped = max(0, reward)
        tickets += clamped
        return clamped
    }

    func upgradeLion() {
        let cost = costForNextLevel(currentLevel: lionLevel)
        guard tickets >= cost else { return }
        tickets -= cost
        lionLevel += 1
    }

    func upgradeMonkey() {
        let cost = costForNextLevel(currentLevel: monkeyLevel)
        guard tickets >= cost else { return }
        tickets -= cost
        monkeyLevel += 1
    }

    func upgradeTorch() {
        let cost = costForNextLevel(currentLevel: torchLevel)
        guard tickets >= cost else { return }
        tickets -= cost
        torchLevel += 1
    }

    func upgradeLighting() {
        let cost = costForNextLevel(currentLevel: lightingLevel)
        guard tickets >= cost else { return }
        tickets -= cost
        lightingLevel += 1
    }

    func upgradeExtraLife() {
        let cost = costForNextLevel(currentLevel: extraLifeLevel)
        guard tickets >= cost else { return }
        tickets -= cost
        extraLifeLevel += 1
    }

    func upgradeCooldown() {
        let cost = costForNextLevel(currentLevel: cooldownLevel)
        guard tickets >= cost else { return }
        tickets -= cost
        cooldownLevel += 1
    }
}

