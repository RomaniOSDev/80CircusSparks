//
//  UpgradesView.swift
//  80CircusSparks
//
//  Created by Роман Главацкий on 05.02.2026.
//

import SwiftUI

struct UpgradesView: View {
    @ObservedObject var progression: ProgressionViewModel

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Circus Upgrades")
                    .font(.title2.bold())
                    .foregroundColor(.white)
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: "ticket.fill")
                        .foregroundColor(.sparkLionYellow)
                    Text("\(progression.tickets)")
                        .foregroundColor(.white)
                        .font(.headline)
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)

            List {
                Section(header: Text("Spark Troupes").foregroundColor(.white)) {
                    UpgradeRow(
                        title: "Lion Sparks",
                        description: "Increase base strength and attention gain.",
                        level: progression.lionLevel,
                        color: .sparkLionYellow,
                        canUpgrade: progression.canUpgrade(currentLevel: progression.lionLevel),
                        cost: progression.costForNextLevel(currentLevel: progression.lionLevel),
                        action: progression.upgradeLion
                    )

                    UpgradeRow(
                        title: "Monkey Sparks",
                        description: "Faster recovery and combo potential.",
                        level: progression.monkeyLevel,
                        color: .sparkMonkeyGreen,
                        canUpgrade: progression.canUpgrade(currentLevel: progression.monkeyLevel),
                        cost: progression.costForNextLevel(currentLevel: progression.monkeyLevel),
                        action: progression.upgradeMonkey
                    )

                    UpgradeRow(
                        title: "Torch Sparks",
                        description: "Safer fire control and bigger shows.",
                        level: progression.torchLevel,
                        color: .sparkTorchRed,
                        canUpgrade: progression.canUpgrade(currentLevel: progression.torchLevel),
                        cost: progression.costForNextLevel(currentLevel: progression.torchLevel),
                        action: progression.upgradeTorch
                    )
                }

                Section(header: Text("Arena & Show").foregroundColor(.white)) {
                    UpgradeRow(
                        title: "Stage Lights",
                        description: "Brighter, more colorful lighting for the arena.",
                        level: progression.lightingLevel,
                        color: .sparkLionYellow,
                        canUpgrade: progression.canUpgrade(currentLevel: progression.lightingLevel),
                        cost: progression.costForNextLevel(currentLevel: progression.lightingLevel),
                        action: progression.upgradeLighting
                    )

                    UpgradeRow(
                        title: "Safety Nets",
                        description: "Start each show with extra hearts.",
                        level: progression.extraLifeLevel,
                        color: .sparkMonkeyGreen,
                        canUpgrade: progression.canUpgrade(currentLevel: progression.extraLifeLevel),
                        cost: progression.costForNextLevel(currentLevel: progression.extraLifeLevel),
                        action: progression.upgradeExtraLife
                    )

                    UpgradeRow(
                        title: "Quick Recovery",
                        description: "Sparks recover from tricks faster.",
                        level: progression.cooldownLevel,
                        color: .sparkTorchRed,
                        canUpgrade: progression.canUpgrade(currentLevel: progression.cooldownLevel),
                        cost: progression.costForNextLevel(currentLevel: progression.cooldownLevel),
                        action: progression.upgradeCooldown
                    )
                }
            }
            .scrollContentBackground(.hidden)
            .listStyle(.insetGrouped)
        }
        .background(CircusGradientBackground())
        .navigationTitle("Upgrades")
    }
}

private struct UpgradeRow: View {
    let title: String
    let description: String
    let level: Int
    let color: Color
    let canUpgrade: Bool
    let cost: Int
    let action: () -> Void

    var body: some View {
        HStack {
            Circle()
                .fill(color)
                .frame(width: 22, height: 22)
                .shadow(color: color.opacity(0.7), radius: 6, x: 0, y: 0)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.white)
                    Spacer()
                    Text("Lv \(level)")
                        .font(.subheadline.bold())
                        .foregroundColor(.sparkLionYellow)
                }

                Text(description)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.75))
            }

            Button(action: action) {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.up.circle.fill")
                    Text("\(cost)")
                }
                .font(.caption.bold())
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(canUpgrade ? Color.sparkLionYellow : Color.white.opacity(0.2))
                )
                .foregroundColor(.circusBackground)
            }
            .disabled(!canUpgrade)
        }
        .padding(.vertical, 4)
        .listRowBackground(Color.circusBackground.opacity(0.7))
    }
}

#Preview {
    NavigationView {
        UpgradesView(progression: ProgressionViewModel())
    }
}

