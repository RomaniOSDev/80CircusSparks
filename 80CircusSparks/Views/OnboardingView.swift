//
//  OnboardingView.swift
//  80CircusSparks
//
//  Created by Роман Главацкий on 05.02.2026.
//

import SwiftUI

struct OnboardingView: View {
    @Binding var isCompleted: Bool
    @State private var currentPage: Int = 0

    var body: some View {
        ZStack {
            CircusGradientBackground()

            VStack {
                Spacer(minLength: 0)

                TabView(selection: $currentPage) {
                    OnboardingPageView(
                        title: "Welcome to Circus Sparks",
                        subtitle: "You are the ringmaster of a living spark circus. Keep the audience thrilled and the arena blazing with color.",
                        icon: "sparkles",
                        accent: .sparkLionYellow
                    )
                    .tag(0)

                    OnboardingPageView(
                        title: "Control the Sparks",
                        subtitle: "Tap lions to leap, swipe monkeys to flip, and long‑press torch artists for fiery juggling. Chain tricks into powerful combos.",
                        icon: "hand.point.up.left.fill",
                        accent: .sparkMonkeyGreen
                    )
                    .tag(1)

                    OnboardingPageView(
                        title: "Build Your Grand Show",
                        subtitle: "Earn tickets, unlock upgrades, brighten the lights and conquer campaign shows to become a legend of the circus.",
                        icon: "ticket.fill",
                        accent: .sparkTorchRed
                    )
                    .tag(2)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .automatic))
                .frame(height: 360)

                Spacer(minLength: 0)

                HStack {
                    Button {
                        isCompleted = true
                    } label: {
                        Text("Skip")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                    }

                    Spacer()

                    Button {
                        if currentPage < 2 {
                            withAnimation {
                                currentPage += 1
                            }
                        } else {
                            isCompleted = true
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Text(currentPage < 2 ? "Next" : "Start the Show")
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                            Image(systemName: currentPage < 2 ? "chevron.right" : "sparkles")
                        }
                        .foregroundColor(.circusBackground)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 10)
                        .background(
                            Capsule()
                                .fill(Color.sparkLionYellow)
                                .shadow(color: .black.opacity(0.5), radius: 12, x: 0, y: 6)
                        )
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
        .ignoresSafeArea()
    }
}

private struct OnboardingPageView: View {
    let title: String
    let subtitle: String
    let icon: String
    let accent: Color

    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(accent.opacity(0.2))
                    .frame(width: 140, height: 140)
                    .shadow(color: accent.opacity(0.8), radius: 18, x: 0, y: 10)

                Image(systemName: icon)
                    .font(.system(size: 50, weight: .bold))
                    .foregroundColor(.white)
            }
            .padding(.bottom, 10)

            Text(title)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)

            Text(subtitle)
                .font(.system(size: 14, weight: .regular, design: .rounded))
                .foregroundColor(.white.opacity(0.85))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
    }
}

#Preview {
    OnboardingView(isCompleted: .constant(false))
}

