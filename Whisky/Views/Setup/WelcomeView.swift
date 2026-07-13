//
//  WelcomeView.swift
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

struct WelcomeView: View {
    @State var rosettaInstalled: Bool?
    @State var whiskyWineInstalled: Bool?
    @State var shouldCheckInstallStatus: Bool = false
    @Binding var path: [SetupStage]
    @Binding var showSetup: Bool
    var firstTime: Bool

    var body: some View {
        ZStack {
            SchwarzerTheme.background.ignoresSafeArea()
            SchwarzerTheme.backgroundGradient.ignoresSafeArea()

            VStack {
                VStack {
                    if firstTime {
                        Text("setup.welcome")
                            .font(.schwarzerTitle())
                            .schwarzerGradientText()
                        Text("setup.welcome.subtitle")
                            .font(.schwarzerBody())
                            .foregroundColor(SchwarzerTheme.textSecondary)
                    } else {
                        Text("setup.title")
                            .font(.schwarzerTitle())
                            .schwarzerGradientText()
                        Text("setup.subtitle")
                            .font(.schwarzerBody())
                            .foregroundColor(SchwarzerTheme.textSecondary)
                    }
                }
                .padding(.horizontal)
                Spacer()
                Form {
                    InstallStatusView(isInstalled: $rosettaInstalled,
                                      shouldCheckInstallStatus: $shouldCheckInstallStatus,
                                      name: "Rosetta")
                        .listRowBackground(SchwarzerTheme.surfaceTranslucent)
                    InstallStatusView(isInstalled: $whiskyWineInstalled,
                                      shouldCheckInstallStatus: $shouldCheckInstallStatus,
                                      showUninstall: true,
                                      name: "WhiskyWine")
                        .listRowBackground(SchwarzerTheme.surfaceTranslucent)
                }
                .formStyle(.grouped)
                .scrollContentBackground(.hidden)
                .scrollDisabled(true)
                .onAppear {
                    checkInstallStatus()
                }
                .onChange(of: shouldCheckInstallStatus) {
                    checkInstallStatus()
                }
                Spacer()
                HStack {
                    if let rosettaInstalled = rosettaInstalled,
                       let whiskyWineInstalled = whiskyWineInstalled {
                        if !rosettaInstalled || !whiskyWineInstalled {
                            Button("setup.quit") {
                                exit(0)
                            }
                            .buttonStyle(.plain)
                            .font(.schwarzerMono(12))
                            .foregroundColor(SchwarzerTheme.textSecondary)
                            .keyboardShortcut(.cancelAction)
                        }
                        Spacer()
                        Button(rosettaInstalled && whiskyWineInstalled ? "setup.done" : "setup.next") {
                            if !rosettaInstalled {
                                path.append(.rosetta)
                                return
                            }

                            if !whiskyWineInstalled {
                                path.append(.whiskyWineDownload)
                                return
                            }

                            showSetup = false
                        }
                        .buttonStyle(.plain)
                        .font(.schwarzerMono(12))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .background(SchwarzerTheme.accent)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                        .keyboardShortcut(.defaultAction)
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
        .tint(SchwarzerTheme.accent)
        .frame(width: 400, height: 200)
    }

    func checkInstallStatus() {
        rosettaInstalled = Rosetta2.isRosettaInstalled
        whiskyWineInstalled = WhiskyWineInstaller.isWhiskyWineInstalled()
    }
}

struct InstallStatusView: View {
    @Binding var isInstalled: Bool?
    @Binding var shouldCheckInstallStatus: Bool
    @State var showUninstall: Bool = false
    @State var name: String
    @State var text: String = String(localized: "setup.install.checking")

    var body: some View {
        HStack {
            Group {
                if let installed = isInstalled {
                    Circle()
                        .foregroundColor(installed ? SchwarzerTheme.success : SchwarzerTheme.danger)
                } else {
                    ProgressView()
                        .controlSize(.small)
                        .tint(SchwarzerTheme.accent)
                }
            }
            .frame(width: 10)
            Text(String.init(format: text, name))
                .font(.schwarzerMono(12))
                .foregroundColor(SchwarzerTheme.textPrimary)
            Spacer()
            if let installed = isInstalled {
                if installed && showUninstall {
                    Button("setup.uninstall") {
                        uninstall()
                    }
                    .buttonStyle(.plain)
                    .font(.schwarzerMono(12))
                    .foregroundColor(SchwarzerTheme.accent)
                }
            }
        }
        .onChange(of: isInstalled) {
            if let installed = isInstalled {
                if installed {
                    text = String(localized: "setup.install.installed")
                } else {
                    text = String(localized: "setup.install.notInstalled")
                }
            } else {
                text = String(localized: "setup.install.checking")
            }
        }
    }

    func uninstall() {
        if name == "WhiskyWine" {
            WhiskyWineInstaller.uninstall()
        }

        shouldCheckInstallStatus.toggle()
    }
}
