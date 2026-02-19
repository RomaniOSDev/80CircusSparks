//
//  MenuComponents.swift
//  80CircusSparks
//
//  Created by Роман Главацкий on 05.02.2026.
//

import SwiftUI

struct CircusSpotlightsRow: View {
    var body: some View {
        HStack(spacing: 18) {
            SpotlightBeam(color: .sparkLionYellow)
            SpotlightBeam(color: .sparkMonkeyGreen)
            SpotlightBeam(color: .sparkTorchRed)
        }
    }
}

struct SpotlightBeam: View {
    let color: Color

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [color.opacity(0.0), color.opacity(0.55)]),
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(width: 30, height: 120)
            .clipShape(Trapezoid())
            .opacity(0.9)

            Circle()
                .fill(color)
                .frame(width: 10, height: 10)
                .offset(y: -56)
        }
    }
}

struct Trapezoid: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let inset: CGFloat = rect.width * 0.25

        path.move(to: CGPoint(x: rect.minX + inset, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - inset, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()

        return path
    }
}

struct ModeTag: View {
    let color: Color
    let title: String

    var body: some View {
        Text(title)
            .font(.caption.bold())
            .foregroundColor(.circusBackground)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                Capsule()
                    .fill(color.opacity(0.9))
            )
    }
}

