//
//  Spark.swift
//  80CircusSparks
//
//  Created by Роман Главацкий on 05.02.2026.
//

import SwiftUI

struct Spark: Identifiable {
    let id = UUID()
    let type: SparkType
    var angle: Double
    var isPerforming: Bool = false
    var isOnCooldown: Bool = false
    var cooldownProgress: Double = 0

    // Angular velocity (radians per tick) for movement around arena
    var angularVelocity: Double

    init(type: SparkType, angle: Double, angularVelocity: Double) {
        self.type = type
        self.angle = angle
        self.angularVelocity = angularVelocity
    }
}

enum SparkType: CaseIterable, Equatable {
    case lion
    case monkey
    case torch

    var color: Color {
        switch self {
        case .lion: return .sparkLionYellow
        case .monkey: return .sparkMonkeyGreen
        case .torch: return .sparkTorchRed
        }
    }

    var name: String {
        switch self {
        case .lion: return "Lion Spark"
        case .monkey: return "Monkey Spark"
        case .torch: return "Torch Spark"
        }
    }

    var iconName: String {
        switch self {
        case .lion: return "crown.fill"
        case .monkey: return "figure.outdoor.cycle"
        case .torch: return "flame.fill"
        }
    }

    var expectedGesture: SparkGestureKind {
        switch self {
        case .lion: return .tap
        case .monkey: return .drag
        case .torch: return .longPress
        }
    }

    var baseAttentionValue: Int {
        switch self {
        case .lion: return 7
        case .monkey: return 4
        case .torch: return 9
        }
    }
}

enum SparkGestureKind: Equatable {
    case tap
    case drag
    case longPress
}

