//
//  SettingsView.swift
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

struct SettingsView: View {
    @AppStorage("SUEnableAutomaticChecks") var whiskyUpdate = true
    @AppStorage("killOnTerminate") var killOnTerminate = true
    @AppStorage("checkWhiskyWineUpdates") var checkWhiskyWineUpdates = true
    @AppStorage("defaultBottleLocation") var defaultBottleLocation = BottleData.defaultBottleDir

    var body: some View {
        ZStack {
            SchwarzerTheme.background.ignoresSafeArea()
            SchwarzerTheme.backgroundGradient.ignoresSafeArea()

            Form {
                Section {
                    Toggle("settings.toggle.kill.on.terminate", isOn: $killOnTerminate)
                        .font(.schwarzerMono(13))
                        .tint(SchwarzerTheme.accent)
                    ActionView(
                        text: "settings.path",
                        subtitle: defaultBottleLocation.prettyPath(),
                        actionName: "create.browse"
                    ) {
                        let panel = NSOpenPanel()
                        panel.canChooseFiles = false
                        panel.canChooseDirectories = true
                        panel.allowsMultipleSelection = false
                        panel.canCreateDirectories = true
                        panel.directoryURL = BottleData.containerDir
                        panel.begin { result in
                            if result == .OK, let url = panel.urls.first {
                                defaultBottleLocation = url
                            }
                        }
                    }
                } header: {
                    Text("settings.general")
                        .font(.schwarzerLabel())
                        .foregroundColor(SchwarzerTheme.accent)
                        .tracking(2)
                }
                .listRowBackground(SchwarzerTheme.surfaceTranslucent)

                Section {
                    Toggle("settings.toggle.whisky.updates", isOn: $whiskyUpdate)
                        .font(.schwarzerMono(13))
                        .tint(SchwarzerTheme.accent)
                    Toggle("settings.toggle.whiskywine.updates", isOn: $checkWhiskyWineUpdates)
                        .font(.schwarzerMono(13))
                        .tint(SchwarzerTheme.accent)
                } header: {
                    Text("settings.updates")
                        .font(.schwarzerLabel())
                        .foregroundColor(SchwarzerTheme.accent)
                        .tracking(2)
                }
                .listRowBackground(SchwarzerTheme.surfaceTranslucent)
            }
            .formStyle(.grouped)
            .scrollContentBackground(.hidden)
        }
        .preferredColorScheme(.dark)
        .tint(SchwarzerTheme.accent)
        .fixedSize(horizontal: false, vertical: true)
        .frame(width: ViewWidth.medium)
    }
}

#Preview {
    SettingsView()
}
