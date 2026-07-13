//
//  RosettaView.swift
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

struct RosettaView: View {
    @State var installing: Bool = true
    @State var successful: Bool = true
    @Binding var path: [SetupStage]
    @Binding var showSetup: Bool

    var body: some View {
        ZStack {
            SchwarzerTheme.background.ignoresSafeArea()
            SchwarzerTheme.backgroundGradient.ignoresSafeArea()

            VStack {
                Text("setup.rosetta")
                    .font(.schwarzerTitle())
                    .schwarzerGradientText()
                Text("setup.rosetta.subtitle")
                    .font(.schwarzerBody())
                    .foregroundColor(SchwarzerTheme.textSecondary)
                Spacer()
                Group {
                    if installing {
                        ProgressView()
                            .scaleEffect(2)
                            .tint(SchwarzerTheme.accent)
                    } else {
                        if successful {
                            Image(systemName: "checkmark.circle")
                                .resizable()
                                .foregroundStyle(SchwarzerTheme.success)
                                .frame(width: 80, height: 80)
                        } else {
                            VStack {
                                Image(systemName: "xmark.circle")
                                    .resizable()
                                    .foregroundStyle(SchwarzerTheme.danger)
                                    .frame(width: 80, height: 80)
                                    .padding(.bottom, 20)
                                Text("setup.rosetta.fail")
                                    .font(.schwarzerBody())
                                    .foregroundColor(SchwarzerTheme.textSecondary)
                            }
                        }
                    }
                }
                Spacer()
                HStack {
                    if !successful {
                        Button("setup.quit") {
                            exit(0)
                        }
                        .buttonStyle(.plain)
                        .font(.schwarzerMono(12))
                        .foregroundColor(SchwarzerTheme.textSecondary)
                        .keyboardShortcut(.cancelAction)
                        Spacer()
                        Button("setup.retry") {
                            installing = true
                            successful = true

                            Task.detached {
                                await checkOrInstall()
                            }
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
        .onAppear {
            Task.detached {
                await checkOrInstall()
            }
        }
    }

    func checkOrInstall() async {
        if Rosetta2.isRosettaInstalled {
            installing = false
            sleep(2)
            proceed()
        } else {
            do {
                successful = try await Rosetta2.installRosetta()
                installing = false
                try await Task.sleep(for: .seconds(2))
                proceed()
            } catch {
                successful = false
                installing = false
            }
        }
    }

    @MainActor
    func proceed() {
        if !WhiskyWineInstaller.isWhiskyWineInstalled() {
            path.append(.whiskyWineDownload)
            return
        }

        showSetup = false
    }
}

#Preview {
    RosettaView(path: .constant([]), showSetup: .constant(true))
}
