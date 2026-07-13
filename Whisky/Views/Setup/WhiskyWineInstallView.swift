//
//  WhiskyWineInstallView.swift
//  Whisky
//
//  This file is part of Whisky.
//
//  Whisky is free software: you can redistribute it and/or modify it under the terms
//  of the GNU General Public License as published by the Free Software Foundation,
//  either version 3 of the License, or (at your option) any later version.
//
//  Whisky is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY;
//  without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
//  See the GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License along with Whisky.
//  If not, see https://www.gnu.org/licenses/.
//

import SwiftUI
import WhiskyKit

struct WhiskyWineInstallView: View {
    @State var installing: Bool = true
    @State private var installFailed: Bool = false
    @Binding var tarLocation: URL
    @Binding var path: [SetupStage]
    @Binding var showSetup: Bool

    var body: some View {
        ZStack {
            SchwarzerTheme.background.ignoresSafeArea()
            SchwarzerTheme.backgroundGradient.ignoresSafeArea()

            VStack {
                VStack {
                    Text("setup.whiskywine.install")
                        .font(.schwarzerTitle())
                        .schwarzerGradientText()
                    Text("setup.whiskywine.install.subtitle")
                        .font(.schwarzerBody())
                        .foregroundColor(SchwarzerTheme.textSecondary)
                    Spacer()
                    if installing {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .tint(SchwarzerTheme.accent)
                            .frame(width: 80)
                    } else if installFailed {
                        VStack(spacing: 12) {
                            Image(systemName: "xmark.circle")
                                .resizable()
                                .frame(width: 60, height: 60)
                                .foregroundStyle(SchwarzerTheme.danger)
                            Text("Failed to install WhiskyWine — the download may be incomplete or unavailable.")
                                .font(.schwarzerMono(11))
                                .foregroundColor(SchwarzerTheme.textSecondary)
                                .multilineTextAlignment(.center)
                            HStack {
                                Button("setup.quit") {
                                    exit(0)
                                }
                                .keyboardShortcut(.cancelAction)
                                Button("setup.retry") {
                                    retry()
                                }
                                .keyboardShortcut(.defaultAction)
                            }
                        }
                        .padding(.horizontal)
                    } else {
                        Image(systemName: "checkmark.circle")
                            .resizable()
                            .frame(width: 80, height: 80)
                            .foregroundStyle(SchwarzerTheme.success)
                    }
                    Spacer()
                }
                Spacer()
            }
        }
        .preferredColorScheme(.dark)
        .tint(SchwarzerTheme.accent)
        .frame(width: 400, height: 200)
        .onAppear {
            runInstall()
        }
    }

    func runInstall() {
        installing = true
        installFailed = false
        let tarURL = tarLocation
        Task.detached {
            let success = WhiskyWineInstaller.install(from: tarURL)
            await MainActor.run {
                installing = false
                if success {
                    Task {
                        try? await Task.sleep(for: .seconds(2))
                        proceed()
                    }
                } else {
                    installFailed = true
                }
            }
        }
    }

    func retry() {
        // Go back to the download stage: the most likely cause of a failed
        // install is a truncated or invalid tarball, not a transient extract error.
        if !path.isEmpty {
            path.removeLast()
        }
    }

    @MainActor
    func proceed() {
        showSetup = false
    }
}
