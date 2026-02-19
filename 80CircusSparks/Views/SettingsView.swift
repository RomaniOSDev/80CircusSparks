//
//  SettingsView.swift
//  80CircusSparks
//
//  Created by Роман Главацкий on 05.02.2026.
//

import SwiftUI
import StoreKit

struct SettingsView: View {

    var body: some View {
        ZStack {
            CircusGradientBackground()

            List {
                Section(header: Text("General")) {
                    Button {
                        rateApp()
                    } label: {
                        HStack {
                            Image(systemName: "star.fill")
                                .foregroundColor(.sparkLionYellow)
                            Text("Rate Circus Sparks")
                        }
                    }
                }

                Section(header: Text("Legal")) {
                    Button {
                        openPrivacyPolicy()
                    } label: {
                        HStack {
                            Image(systemName: "lock.shield")
                                .foregroundColor(.sparkMonkeyGreen)
                            Text("Privacy Policy")
                        }
                    }

                    Button {
                        openTerms()
                    } label: {
                        HStack {
                            Image(systemName: "doc.text")
                                .foregroundColor(.sparkTorchRed)
                            Text("Terms of Use")
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .listStyle(.insetGrouped)
        }
        .navigationTitle("Settings")
    }

    private func openPrivacyPolicy() {
        if let url = URL(string: "https://www.termsfeed.com/live/47dfb913-64ee-493e-9a92-83bb04b9148d") {
            UIApplication.shared.open(url)
        }
    }

    private func openTerms() {
        if let url = URL(string: "https://www.termsfeed.com/live/c7312946-1bfb-4673-bea5-f466274a5614") {
            UIApplication.shared.open(url)
        }
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}

#Preview {
    NavigationView {
        SettingsView()
    }
}

