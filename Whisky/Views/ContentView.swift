//
//  ContentView.swift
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
import UniformTypeIdentifiers
import WhiskyKit
import SemanticVersion

// swiftlint:disable:next type_body_length
struct ContentView: View {
    @AppStorage("selectedBottleURL") private var selectedBottleURL: URL?
    @EnvironmentObject var bottleVM: BottleVM
    @Binding var showSetup: Bool

    @State private var selected: URL?
    @State private var showBottleCreation: Bool = false
    @State private var bottlesLoaded: Bool = false
    @State private var showBottleSelection: Bool = false
    @State private var newlyCreatedBottleURL: URL?
    @State private var openedFileURL: URL?
    @State private var triggerRefresh: Bool = false
    @State private var refreshAnimation: Angle = .degrees(0)

    @State private var bottleFilter = ""

    var body: some View {
        ZStack {
            SchwarzerTheme.background.ignoresSafeArea()
            SchwarzerTheme.backgroundGradient.ignoresSafeArea()

            NavigationSplitView {
                sidebar
            } detail: {
                detail
            }
        }
        .preferredColorScheme(.dark)
        .tint(SchwarzerTheme.accent)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showBottleCreation.toggle()
                } label: {
                    Image(systemName: "plus")
                        .foregroundColor(SchwarzerTheme.accent)
                        .help("button.createBottle")
                }
            }
            ToolbarItem(placement: .primaryAction) {
                Button {
                    bottleVM.loadBottles()
                    if let bottle = bottleVM.bottles.first(where: { $0.url == selected }) {
                        bottle.updateInstalledPrograms()
                    }
                    triggerRefresh.toggle()
                    withAnimation(.default) {
                        refreshAnimation = .degrees(360)
                    } completion: {
                        refreshAnimation = .degrees(0)
                    }
                } label: {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .foregroundColor(SchwarzerTheme.accent)
                        .help("button.refresh")
                        .rotationEffect(refreshAnimation)
                }
            }
        }
        .sheet(isPresented: $showBottleCreation) {
            BottleCreationView(newlyCreatedBottleURL: $newlyCreatedBottleURL)
        }
        .sheet(isPresented: $showSetup) {
            SetupView(showSetup: $showSetup, firstTime: false)
        }
        .sheet(item: $openedFileURL) { url in
            FileOpenView(fileURL: url,
                         currentBottle: selected,
                         bottles: bottleVM.bottles)
        }
        .onChange(of: selected) {
            selectedBottleURL = selected
        }
        .onChange(of: bottleVM.bottles) {
            // If the selected bottle vanished (e.g. creation failed and was rolled back),
            // don't keep pointing at a URL that no longer exists in the array.
            if let selected, !bottleVM.bottles.contains(where: { $0.url == selected }) {
                self.selected = nil
            }
        }
        .handlesExternalEvents(preferring: [], allowing: ["*"])
        .onOpenURL { url in
            openedFileURL = url
        }
        .task {
            bottleVM.loadBottles()
            bottlesLoaded = true

            if !bottleVM.bottles.isEmpty || bottleVM.countActive() != 0 {
                if let bottle = bottleVM.bottles.first(where: { $0.url == selectedBottleURL && $0.isAvailable }) {
                    selected = bottle.url
                } else {
                    selected = bottleVM.bottles[0].url
                }
            }

            if !WhiskyWineInstaller.isWhiskyWineInstalled() {
                showSetup = true
            }
            let task = Task.detached {
                return await WhiskyWineInstaller.shouldUpdateWhiskyWine()
            }
            let updateInfo = await task.value
            if updateInfo.0 {
                let alert = NSAlert()
                alert.messageText = String(localized: "update.whiskywine.title")
                alert.informativeText = String(format: String(localized: "update.whiskywine.description"),
                                               String(WhiskyWineInstaller.whiskyWineVersion()
                                                      ?? SemanticVersion(0, 0, 0)),
                                               String(updateInfo.1))
                alert.alertStyle = .warning
                alert.addButton(withTitle: String(localized: "update.whiskywine.update"))
                alert.addButton(withTitle: String(localized: "button.removeAlert.cancel"))

                let response = alert.runModal()

                if response == .alertFirstButtonReturn {
                    WhiskyWineInstaller.uninstall()
                    showSetup = true
                }
            }
        }
    }

    var sidebar: some View {
        ScrollViewReader { proxy in
            List(selection: $selected) {
                Section {
                    ForEach(filteredBottles) { bottle in
                        Group {
                            if bottle.inFlight {
                                HStack {
                                    Text(bottle.settings.name)
                                        .font(.schwarzerMono(12))
                                        .foregroundColor(SchwarzerTheme.textMuted)
                                    Spacer()
                                    ProgressView().controlSize(.small)
                                }
                                .opacity(0.5)
                            } else {
                                BottleListEntry(bottle: bottle, selected: $selected, refresh: $triggerRefresh)
                                    .selectionDisabled(!bottle.isAvailable)
                            }
                        }
                        .id(bottle.url)
                    }
                } header: {
                    Text("BOTTLES")
                        .font(.schwarzerLabel())
                        .foregroundColor(SchwarzerTheme.accent)
                        .tracking(2)
                }
            }
            .animation(.default, value: bottleVM.bottles)
            .animation(.default, value: bottleFilter)
            .listStyle(.sidebar)
            .scrollContentBackground(.hidden)
            .background(
                ZStack {
                    SchwarzerTheme.background
                    SchwarzerTheme.backgroundGradient
                }
            )
            .searchable(text: $bottleFilter, placement: .sidebar)
            .onChange(of: newlyCreatedBottleURL) { _, url in
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    selected = url
                    withAnimation {
                        proxy.scrollTo(url, anchor: .center)
                    }
                }
            }
        }
    }

    @ViewBuilder
    var detail: some View {
        if let bottleURL = selected {
            if let bottle = bottleVM.bottles.first(where: { $0.url == bottleURL }) {
                if bottle.inFlight {
                    ZStack {
                        SchwarzerTheme.background.ignoresSafeArea()
                        SchwarzerTheme.backgroundGradient.ignoresSafeArea()

                        VStack(spacing: 16) {
                            ProgressView()
                                .controlSize(.large)
                                .tint(SchwarzerTheme.accent)

                            HStack(spacing: 0) {
                                Text(bottle.settings.name.isEmpty
                                     ? "creating bottle..."
                                     : "creating \(bottle.settings.name)...")
                                    .font(.schwarzerMono(14))
                                    .foregroundColor(SchwarzerTheme.textSecondary)
                                BlinkingCursor()
                            }
                        }
                    }
                } else {
                    ZStack {
                        SchwarzerTheme.background.ignoresSafeArea()
                        SchwarzerTheme.backgroundGradient.ignoresSafeArea()

                        BottleView(bottle: bottle)
                            .id(bottle.url)
                    }
                }
            } else {
                ZStack {
                    SchwarzerTheme.background.ignoresSafeArea()
                    SchwarzerTheme.backgroundGradient.ignoresSafeArea()

                    VStack(spacing: 16) {
                        ProgressView()
                            .controlSize(.large)
                            .tint(SchwarzerTheme.accent)

                        HStack(spacing: 0) {
                            Text("loading bottle details...")
                                .font(.schwarzerMono(14))
                                .foregroundColor(SchwarzerTheme.textSecondary)
                            BlinkingCursor()
                        }
                    }
                }
            }
        } else {
            if (bottleVM.bottles.isEmpty || bottleVM.countActive() == 0) && bottlesLoaded {
                ZStack {
                    SchwarzerTheme.background.ignoresSafeArea()
                    SchwarzerTheme.backgroundGradient.ignoresSafeArea()

                    VStack(spacing: 16) {
                        Image(systemName: "wineglass")
                            .font(.system(size: 48, weight: .thin))
                            .foregroundColor(SchwarzerTheme.textMuted.opacity(0.3))

                        HStack(spacing: 0) {
                            Text("select a bottle to begin")
                                .font(.schwarzerMono(14))
                                .foregroundColor(SchwarzerTheme.textSecondary)
                            BlinkingCursor()
                        }

                        Button {
                            showBottleCreation.toggle()
                        } label: {
                            HStack {
                                Image(systemName: "plus")
                                Text("button.createBottle")
                            }
                            .font(.schwarzerMono(12))
                            .padding(6)
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(SchwarzerTheme.accent)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                        .shadow(color: SchwarzerTheme.glowShadow, radius: 10)
                    }
                }
            } else {
                ZStack {
                    SchwarzerTheme.background.ignoresSafeArea()
                    SchwarzerTheme.backgroundGradient.ignoresSafeArea()

                    VStack(spacing: 16) {
                        Image(systemName: "wineglass")
                            .font(.system(size: 48, weight: .thin))
                            .foregroundColor(SchwarzerTheme.textMuted.opacity(0.3))

                        HStack(spacing: 0) {
                            Text("select a bottle to begin")
                                .font(.schwarzerMono(14))
                                .foregroundColor(SchwarzerTheme.textSecondary)
                            BlinkingCursor()
                        }
                    }
                }
            }
        }
    }

    var filteredBottles: [Bottle] {
        if bottleFilter.isEmpty {
            bottleVM.bottles
                .sorted()
        } else {
            bottleVM.bottles
                .filter { $0.settings.name.localizedCaseInsensitiveContains(bottleFilter) }
                .sorted()
        }
    }
}

#Preview {
    ContentView(showSetup: .constant(false))
        .environmentObject(BottleVM.shared)
}
