//
//  GameMeta.swift
//  80CircusSparks
//
//  Created by Роман Главацкий on 05.02.2026.
//

import Foundation

enum GameMode: String, CaseIterable, Identifiable {
    case quickShow
    case campaignLevel
    case timeAttack
    case perfectShow
    case comboRush

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .quickShow: return "Quick Show"
        case .campaignLevel: return "Campaign Show"
        case .timeAttack: return "Time Attack"
        case .perfectShow: return "Perfect Show"
        case .comboRush: return "Combo Rush"
        }
    }

    var description: String {
        switch self {
        case .quickShow:
            return "Freestyle show with relaxed rules."
        case .campaignLevel:
            return "Scripted performance with specific objectives."
        case .timeAttack:
            return "Race against time for maximum attention."
        case .perfectShow:
            return "One mistake and the show is over."
        case .comboRush:
            return "Focus on chaining powerful combos."
        }
    }
}

struct GameLevel: Identifiable, Hashable {
    let id: Int
    let title: String
    let subtitle: String
    let focusedSpark: SparkType?
    let targetAttention: Double
    let timeLimitSeconds: Int?
    let maxMistakes: Int?
    let requiredCombos: Int
}

struct CampaignProgress {
    var unlockedLevelIDs: Set<Int>
    var completedLevelIDs: Set<Int>
}

