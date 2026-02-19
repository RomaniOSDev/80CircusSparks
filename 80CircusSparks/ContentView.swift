//
//  ContentView.swift
//  80CircusSparks
//
//  Created by Роман Главацкий on 05.02.2026.
//

import SwiftUI

// MARK: - Root Menu (View)

struct ContentView: View {
    @StateObject private var progression = ProgressionViewModel()
    @AppStorage("hasSeenOnboarding_v1") private var hasSeenOnboarding: Bool = false

    var body: some View {
        Group {
            if hasSeenOnboarding {
                NavigationView {
                    ZStack {
                        // Full-screen background
                        ZStack {
                            CircusGradientBackground()

                            RadialGradient(
                                gradient: Gradient(colors: [
                                    .sparkTorchRed.opacity(0.45),
                                    .clear
                                ]),
                                center: .top,
                                startRadius: 0,
                                endRadius: 380
                            )
                            .blendMode(.screen)

                            RadialGradient(
                                gradient: Gradient(colors: [
                                    .sparkMonkeyGreen.opacity(0.3),
                                    .clear
                                ]),
                                center: .bottomTrailing,
                                startRadius: 0,
                                endRadius: 320
                            )
                            .blur(radius: 10)
                        }
                        .ignoresSafeArea()

                        // Scrollable main content with safe-area padding
                        ScrollView {
                            VStack(spacing: 24) {
                                // Top bar with tickets
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Welcome to the Grand Circus")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.7))
                                    Text("Ringmaster Dashboard")
                                        .font(.footnote.weight(.semibold))
                                        .foregroundColor(.white.opacity(0.85))
                                }

                                Spacer()

                                NavigationLink(destination: SettingsView()) {
                                    Image(systemName: "gearshape.fill")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(.white.opacity(0.9))
                                        .padding(8)
                                        .background(
                                            Circle()
                                                .fill(Color.black.opacity(0.4))
                                        )
                                        .shadow(color: .black.opacity(0.6), radius: 6, x: 0, y: 3)
                                }

                                HStack(spacing: 6) {
                                    Image(systemName: "ticket.fill")
                                        .foregroundColor(.sparkLionYellow)
                                    Text("\(progression.tickets)")
                                        .font(.headline.weight(.bold))
                                        .foregroundColor(.white)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    Capsule()
                                        .fill(Color.black.opacity(0.35))
                                        .overlay(
                                            Capsule()
                                                .stroke(Color.white.opacity(0.15), lineWidth: 1)
                                        )
                                )
                                .shadow(color: .black.opacity(0.5), radius: 10, x: 0, y: 4)
                            }
                            .padding(.horizontal, 24)
                            .padding(.top, 24)

                            Spacer(minLength: 0)

                            // Central glass card
                            ZStack {
                                RoundedRectangle(cornerRadius: 32, style: .continuous)
                                    .fill(
                                        LinearGradient(
                                            gradient: Gradient(colors: [
                                                Color.white.opacity(0.18),
                                                Color.white.opacity(0.05)
                                            ]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .background(
                                        RoundedRectangle(cornerRadius: 40, style: .continuous)
                                            .fill(Color.black.opacity(0.45))
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 32, style: .continuous)
                                            .stroke(Color.white.opacity(0.22), lineWidth: 1.2)
                                    )
                                    .shadow(color: .black.opacity(0.7), radius: 30, x: 0, y: 18)

                                VStack(spacing: 20) {
                                    VStack(spacing: 6) {
                                        Text("Circus Sparks")
                                            .font(.system(size: 40, weight: .heavy, design: .rounded))
                                            .foregroundColor(.sparkLionYellow)
                                            .shadow(color: .black.opacity(0.8), radius: 10, x: 0, y: 8)

                                        Text("Tame the sparks. Master the show.")
                                            .font(.system(size: 15, weight: .medium, design: .rounded))
                                            .foregroundColor(.white.opacity(0.9))
                                    }
                                    .multilineTextAlignment(.center)

                                    CircusSpotlightsRow()
                                        .padding(.horizontal, 40)

                                    VStack(spacing: 12) {
                                        NavigationLink(destination: GameView(mode: .quickShow, level: nil, progression: progression)) {
                                            HStack(spacing: 8) {
                                                Image(systemName: "play.fill")
                                                Text("Start Quick Show")
                                            }
                                            .font(.system(size: 18, weight: .bold, design: .rounded))
                                            .foregroundColor(.circusBackground)
                                            .padding(.horizontal, 40)
                                            .padding(.vertical, 14)
                                            .background(
                                                Capsule()
                                                    .fill(Color.sparkLionYellow)
                                                    .shadow(color: .sparkLionYellow.opacity(0.7), radius: 18, x: 0, y: 8)
                                            )
                                        }

                                        HStack(spacing: 14) {
                                            NavigationLink(destination: CampaignView(progression: progression)) {
                                                HStack(spacing: 6) {
                                                    Image(systemName: "list.star")
                                                    Text("Campaign")
                                                }
                                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                                .foregroundColor(.white)
                                                .padding(.horizontal, 18)
                                                .padding(.vertical, 9)
                                                .background(
                                                    Capsule()
                                                        .stroke(Color.white.opacity(0.7), lineWidth: 1.2)
                                                )
                                            }

                                            NavigationLink(destination: UpgradesView(progression: progression)) {
                                                HStack(spacing: 6) {
                                                    Image(systemName: "wand.and.stars")
                                                    Text("Upgrades")
                                                }
                                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                                .foregroundColor(.sparkLionYellow)
                                                .padding(.horizontal, 18)
                                                .padding(.vertical, 9)
                                                .background(
                                                    Capsule()
                                                        .fill(Color.white.opacity(0.12))
                                                )
                                            }
                                        }

                                        HStack(spacing: 12) {
                                            ModeTag(color: .sparkLionYellow, title: "Lion Show")
                                            ModeTag(color: .sparkMonkeyGreen, title: "Monkey Carnival")
                                            ModeTag(color: .sparkTorchRed, title: "Night of Fire")
                                        }
                                        .padding(.top, 6)
                                    }
                                }
                                .padding(.vertical, 28)
                                .padding(.horizontal, 20)
                            }
                            .padding(.horizontal, 24)

                            Spacer(minLength: 0)

                            // Footer
                            VStack(spacing: 6) {
                                Text("Vintage Circus • Arcade • Rhythm")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.8))

                                Text("All sparks are virtual. No real animals are harmed.")
                                    .font(.caption2)
                                    .foregroundColor(.white.opacity(0.65))
                            }
                            .padding(.bottom, 24)
                            }
                            .padding(.horizontal, 24)
                            .padding(.top, 24)
                            .padding(.bottom, 24)
                        }
                    }
                    .navigationBarHidden(true)
                }
                .navigationViewStyle(StackNavigationViewStyle())
                .preferredColorScheme(.dark)
            } else {
                OnboardingView(isCompleted: $hasSeenOnboarding)
                    .preferredColorScheme(.dark)
            }
        }
    }
}

#Preview {
    ContentView()
}
