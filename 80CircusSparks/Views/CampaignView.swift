//
//  CampaignView.swift
//  80CircusSparks
//
//  Created by Роман Главацкий on 05.02.2026.
//

import SwiftUI

struct CampaignView: View {
    let progression: ProgressionViewModel
    @StateObject private var viewModel = CampaignViewModel()

    var body: some View {
        ZStack {
            CircusGradientBackground()

            List {
                Section(
                    header:
                        Text("Story Campaign")
                        .font(.headline)
                        .foregroundColor(.white)
                ) {
                    ForEach(viewModel.levels) { level in
                        NavigationLink(
                            destination: GameView(mode: .campaignLevel, level: level, progression: progression)
                        ) {
                            LevelRow(
                                level: level,
                                isUnlocked: progression.campaignProgress.unlockedLevelIDs.contains(level.id),
                                isCompleted: progression.campaignProgress.completedLevelIDs.contains(level.id)
                            )
                        }
                        .disabled(!progression.campaignProgress.unlockedLevelIDs.contains(level.id))
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .listStyle(.insetGrouped)
        }
        .navigationTitle("Campaign")
    }
}

private struct LevelRow: View {
    let level: GameLevel
    let isUnlocked: Bool
    let isCompleted: Bool

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Show \(level.id)")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))

                    if isCompleted {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(.sparkLionYellow)
                    }
                }

                Text(level.title)
                    .font(.headline)
                    .foregroundColor(isUnlocked ? .white : .white.opacity(0.5))

                Text(level.subtitle)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text("Target \(Int(level.targetAttention))%")
                    .font(.caption2)
                    .foregroundColor(.sparkLionYellow)

                if let time = level.timeLimitSeconds {
                    Text("\(time)s limit")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.7))
                }
            }
        }
        .padding(.vertical, 6)
        .listRowBackground(Color.circusBackground.opacity(0.7))
    }
}

#Preview {
    NavigationView {
        CampaignView(progression: ProgressionViewModel())
    }
}

