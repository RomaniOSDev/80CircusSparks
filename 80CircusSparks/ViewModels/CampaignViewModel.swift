//
//  CampaignViewModel.swift
//  80CircusSparks
//
//  Created by Роман Главацкий on 05.02.2026.
//

import Foundation
import Combine

final class CampaignViewModel: ObservableObject {

    @Published var levels: [GameLevel] = [
        GameLevel(
            id: 1,
            title: "Evening of Lions",
            subtitle: "Calm but powerful opening.",
            focusedSpark: .lion,
            targetAttention: 60,
            timeLimitSeconds: 60,
            maxMistakes: 5,
            requiredCombos: 1
        ),
        GameLevel(
            id: 2,
            title: "Monkey Carnival",
            subtitle: "Fast and playful acrobatics.",
            focusedSpark: .monkey,
            targetAttention: 70,
            timeLimitSeconds: 70,
            maxMistakes: 4,
            requiredCombos: 2
        ),
        GameLevel(
            id: 3,
            title: "Night of Fire",
            subtitle: "Risky torch tricks for brave tamers.",
            focusedSpark: .torch,
            targetAttention: 80,
            timeLimitSeconds: 75,
            maxMistakes: 3,
            requiredCombos: 2
        ),
        GameLevel(
            id: 4,
            title: "Grand Gala",
            subtitle: "All sparks on the arena.",
            focusedSpark: nil,
            targetAttention: 90,
            timeLimitSeconds: 90,
            maxMistakes: 3,
            requiredCombos: 3
        )
    ]
}

