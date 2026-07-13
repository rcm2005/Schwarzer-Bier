//
//  ConfigView.swift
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

// swiftlint:disable file_length
// Grew past the default 400-line limit once every section picked up
// SchwarzerTheme styling; kept as one file since the sections stay simple.

enum LoadingState {
    case loading
    case modifying
    case success
    case failed
}

// swiftlint:disable:next type_body_length
struct ConfigView: View {
    @ObservedObject var bottle: Bottle
    @State private var buildVersion: Int = 0
    @State private var retinaMode: Bool = false
    @State private var dpiConfig: Int = 96
    @State private var winVersionLoadingState: LoadingState = .loading
    @State private var buildVersionLoadingState: LoadingState = .loading
    @State private var retinaModeLoadingState: LoadingState = .loading
    @State private var dpiConfigLoadingState: LoadingState = .loading
    @State private var dpiSheetPresented: Bool = false
    @AppStorage("wineSectionExpanded") private var wineSectionExpanded: Bool = true
    @AppStorage("dxvkSectionExpanded") private var dxvkSectionExpanded: Bool = true
    @AppStorage("metalSectionExpanded") private var metalSectionExpanded: Bool = true

    var body: some View {
        ZStack {
            SchwarzerTheme.background.ignoresSafeArea()
            SchwarzerTheme.backgroundGradient.ignoresSafeArea()

            Form {
                Section(isExpanded: $wineSectionExpanded) {
                    SettingItemView(title: "config.winVersion", loadingState: winVersionLoadingState) {
                        Picker("config.winVersion", selection: $bottle.settings.windowsVersion) {
                            ForEach(WinVersion.allCases.reversed(), id: \.self) {
                                Text($0.pretty())
                                    .font(.schwarzerMono(12))
                            }
                        }
                        .tint(SchwarzerTheme.accent)
                    }
                    .listRowBackground(SchwarzerTheme.surfaceTranslucent)

                    SettingItemView(title: "config.buildVersion", loadingState: buildVersionLoadingState) {
                        TextField("config.buildVersion", value: $buildVersion, formatter: NumberFormatter())
                            .font(.schwarzerMono(12))
                            .multilineTextAlignment(.trailing)
                            .textFieldStyle(PlainTextFieldStyle())
                            .onSubmit {
                                buildVersionLoadingState = .modifying
                                Task(priority: .userInitiated) {
                                    do {
                                        try await Wine.changeBuildVersion(bottle: bottle, version: buildVersion)
                                        buildVersionLoadingState = .success
                                    } catch {
                                        print("Failed to change build version")
                                        buildVersionLoadingState = .failed
                                    }
                                }
                            }
                    }
                    .listRowBackground(SchwarzerTheme.surfaceTranslucent)

                    SettingItemView(title: "config.retinaMode", loadingState: retinaModeLoadingState) {
                        Toggle("config.retinaMode", isOn: $retinaMode)
                            .tint(SchwarzerTheme.accent)
                            .onChange(of: retinaMode, { _, newValue in
                                Task(priority: .userInitiated) {
                                    retinaModeLoadingState = .modifying
                                    do {
                                        try await Wine.changeRetinaMode(bottle: bottle, retinaMode: newValue)
                                        retinaModeLoadingState = .success
                                    } catch {
                                        print("Failed to change build version")
                                        retinaModeLoadingState = .failed
                                    }
                                }
                            })
                    }
                    .listRowBackground(SchwarzerTheme.surfaceTranslucent)

                    Picker("config.enhancedSync", selection: $bottle.settings.enhancedSync) {
                        Text("config.enhancedSync.none").tag(EnhancedSync.none)
                            .font(.schwarzerMono(12))
                        Text("config.enhacnedSync.esync").tag(EnhancedSync.esync)
                            .font(.schwarzerMono(12))
                        Text("config.enhacnedSync.msync").tag(EnhancedSync.msync)
                            .font(.schwarzerMono(12))
                    }
                    .tint(SchwarzerTheme.accent)
                    .listRowBackground(SchwarzerTheme.surfaceTranslucent)

                    SettingItemView(title: "config.dpi", loadingState: dpiConfigLoadingState) {
                        Button("config.inspect") {
                            dpiSheetPresented = true
                        }
                        .buttonStyle(.plain)
                        .font(.schwarzerMono(12))
                        .foregroundColor(SchwarzerTheme.accent)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(SchwarzerTheme.accent.opacity(0.3), lineWidth: 0.5)
                        )
                        .sheet(isPresented: $dpiSheetPresented) {
                            DPIConfigSheetView(
                                dpiConfig: $dpiConfig,
                                isRetinaMode: $retinaMode,
                                presented: $dpiSheetPresented
                            )
                        }
                    }
                    .listRowBackground(SchwarzerTheme.surfaceTranslucent)

                    if #available(macOS 15, *) {
                        Toggle(isOn: $bottle.settings.avxEnabled) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("config.avx")
                                    .font(.schwarzerMono(13))
                                if bottle.settings.avxEnabled {
                                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                                        Image(systemName: "exclamationmark.triangle.fill")
                                            .symbolRenderingMode(.multicolor)
                                            .font(.subheadline)
                                        Text("config.avx.warning")
                                            .fontWeight(.light)
                                            .font(.subheadline)
                                            .foregroundColor(SchwarzerTheme.warning)
                                    }
                                }
                            }
                        }
                        .tint(SchwarzerTheme.accent)
                        .listRowBackground(SchwarzerTheme.surfaceTranslucent)
                    }
                } header: {
                    Text("config.title.wine")
                        .font(.schwarzerLabel())
                        .foregroundColor(SchwarzerTheme.accent)
                        .tracking(2)
                }

                Section(isExpanded: $dxvkSectionExpanded) {
                    Toggle(isOn: $bottle.settings.dxvk) {
                        Text("config.dxvk")
                            .font(.schwarzerMono(13))
                    }
                    .tint(SchwarzerTheme.accent)
                    .listRowBackground(SchwarzerTheme.surfaceTranslucent)

                    Toggle(isOn: $bottle.settings.dxvkAsync) {
                        Text("config.dxvk.async")
                            .font(.schwarzerMono(13))
                    }
                    .tint(SchwarzerTheme.accent)
                    .disabled(!bottle.settings.dxvk)
                    .listRowBackground(SchwarzerTheme.surfaceTranslucent)

                    Picker("config.dxvkHud", selection: $bottle.settings.dxvkHud) {
                        Text("config.dxvkHud.full").tag(DXVKHUD.full)
                        Text("config.dxvkHud.partial").tag(DXVKHUD.partial)
                        Text("config.dxvkHud.fps").tag(DXVKHUD.fps)
                        Text("config.dxvkHud.off").tag(DXVKHUD.off)
                    }
                    .tint(SchwarzerTheme.accent)
                    .disabled(!bottle.settings.dxvk)
                    .listRowBackground(SchwarzerTheme.surfaceTranslucent)
                } header: {
                    Text("config.title.dxvk")
                        .font(.schwarzerLabel())
                        .foregroundColor(SchwarzerTheme.accent)
                        .tracking(2)
                }

                Section(isExpanded: $metalSectionExpanded) {
                    Toggle(isOn: $bottle.settings.metalHud) {
                        Text("config.metalHud")
                            .font(.schwarzerMono(13))
                    }
                    .tint(SchwarzerTheme.accent)
                    .listRowBackground(SchwarzerTheme.surfaceTranslucent)

                    Toggle(isOn: $bottle.settings.metalTrace) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("config.metalTrace")
                                .font(.schwarzerMono(13))
                            Text("config.metalTrace.info")
                                .font(.system(size: 11))
                                .foregroundColor(SchwarzerTheme.textMuted)
                        }
                    }
                    .tint(SchwarzerTheme.accent)
                    .listRowBackground(SchwarzerTheme.surfaceTranslucent)

                    if let device = MTLCreateSystemDefaultDevice() {
                        if device.supportsFamily(.apple9) {
                            Toggle(isOn: $bottle.settings.dxrEnabled) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("config.dxr")
                                        .font(.schwarzerMono(13))
                                    Text("config.dxr.info")
                                        .font(.system(size: 11))
                                        .foregroundColor(SchwarzerTheme.textMuted)
                                }
                            }
                            .tint(SchwarzerTheme.accent)
                            .listRowBackground(SchwarzerTheme.surfaceTranslucent)
                        }
                    }
                } header: {
                    Text("config.title.metal")
                        .font(.schwarzerLabel())
                        .foregroundColor(SchwarzerTheme.accent)
                        .tracking(2)
                }
            }
            .formStyle(.grouped)
            .scrollContentBackground(.hidden)
        }
        .animation(.whiskyDefault, value: wineSectionExpanded)
        .animation(.whiskyDefault, value: dxvkSectionExpanded)
        .animation(.whiskyDefault, value: metalSectionExpanded)
        .bottomBar {
            HStack {
                Spacer()
                Button("config.controlPanel") {
                    Task(priority: .userInitiated) {
                        do {
                            try await Wine.control(bottle: bottle)
                        } catch {
                            print("Failed to launch control")
                        }
                    }
                }
                Button("config.regedit") {
                    Task(priority: .userInitiated) {
                        do {
                            try await Wine.regedit(bottle: bottle)
                        } catch {
                            print("Failed to launch regedit")
                        }
                    }
                }
                Button("config.winecfg") {
                    Task(priority: .userInitiated) {
                        do {
                            try await Wine.cfg(bottle: bottle)
                        } catch {
                            print("Failed to launch winecfg")
                        }
                    }
                }
            }
            .padding()
        }
        .navigationTitle("tab.config")
        .onAppear {
            winVersionLoadingState = .success

            loadBuildName()

            Task(priority: .userInitiated) {
                do {
                    retinaMode = try await Wine.retinaMode(bottle: bottle)
                    retinaModeLoadingState = .success
                } catch {
                    print(error)
                    retinaModeLoadingState = .failed
                }
            }
            Task(priority: .userInitiated) {
                do {
                    dpiConfig = try await Wine.dpiResolution(bottle: bottle) ?? 0
                    dpiConfigLoadingState = .success
                } catch {
                    print(error)
                    dpiConfigLoadingState = .success
                }
            }
        }
        .onChange(of: bottle.settings.windowsVersion) { _, newValue in
            if winVersionLoadingState == .success {
                winVersionLoadingState = .loading
                buildVersionLoadingState = .loading
                Task(priority: .userInitiated) {
                    do {
                        try await Wine.changeWinVersion(bottle: bottle, win: newValue)
                        winVersionLoadingState = .success
                        bottle.settings.windowsVersion = newValue
                        loadBuildName()
                    } catch {
                        print(error)
                        winVersionLoadingState = .failed
                    }
                }
            }
        }
        .onChange(of: dpiConfig) {
            if dpiConfigLoadingState == .success {
                Task(priority: .userInitiated) {
                    dpiConfigLoadingState = .modifying
                    do {
                        try await Wine.changeDpiResolution(bottle: bottle, dpi: dpiConfig)
                        dpiConfigLoadingState = .success
                    } catch {
                        print(error)
                        dpiConfigLoadingState = .failed
                    }
                }
            }
        }
    }

    func loadBuildName() {
        Task(priority: .userInitiated) {
            do {
                if let buildVersionString = try await Wine.buildVersion(bottle: bottle) {
                    buildVersion = Int(buildVersionString) ?? 0
                } else {
                    buildVersion = 0
                }

                buildVersionLoadingState = .success
            } catch {
                print(error)
                buildVersionLoadingState = .failed
            }
        }
    }
}

struct DPIConfigSheetView: View {
    @Binding var dpiConfig: Int
    @Binding var isRetinaMode: Bool
    @Binding var presented: Bool
    @State var stagedChanges: Float
    @FocusState var textFocused: Bool

    init(dpiConfig: Binding<Int>, isRetinaMode: Binding<Bool>, presented: Binding<Bool>) {
        self._dpiConfig = dpiConfig
        self._isRetinaMode = isRetinaMode
        self._presented = presented
        self.stagedChanges = Float(dpiConfig.wrappedValue)
    }

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("configDpi.title")
                    .font(.schwarzerTitle())
                    .schwarzerGradientText()
                Spacer()
            }
            Divider()
                .overlay(SchwarzerTheme.border)

            VStack(alignment: .leading, spacing: 8) {
                Label("configDpi.preview", systemImage: "text.magnifyingglass")
                    .font(.schwarzerMono(12))
                    .foregroundColor(SchwarzerTheme.accent)

                VStack {
                    HStack {
                        Text("configDpi.previewText")
                            .padding(16)
                            .font(.system(size:
                                (10 * CGFloat(stagedChanges)) / 72 *
                                          (isRetinaMode ? 0.5 : 1)
                            ))
                            .foregroundColor(SchwarzerTheme.textPrimary)
                        Spacer()
                    }
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: 80)
                .background(SchwarzerTheme.surface)
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(SchwarzerTheme.border, lineWidth: 1)
                )
            }

            HStack {
                Slider(value: $stagedChanges, in: 96...480, step: 24, onEditingChanged: { _ in
                    textFocused = false
                })
                .tint(SchwarzerTheme.accent)

                TextField(String(), value: $stagedChanges, format: .number)
                    .font(.schwarzerMono(12))
                    .frame(width: 40)
                    .focused($textFocused)
                    .textFieldStyle(.roundedBorder)
                Text("configDpi.dpi")
                    .font(.schwarzerMono(12))
                    .foregroundColor(SchwarzerTheme.textSecondary)
            }
            Spacer()
            HStack {
                Spacer()
                Button("create.cancel") {
                    presented = false
                }
                .buttonStyle(.plain)
                .font(.schwarzerMono(12))
                .foregroundColor(SchwarzerTheme.textSecondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(SchwarzerTheme.border, lineWidth: 0.5))
                .keyboardShortcut(.cancelAction)

                Button("button.ok") {
                    dpiConfig = Int(stagedChanges)
                    presented = false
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
        .padding()
        .background(SchwarzerTheme.background)
        .frame(width: ViewWidth.medium, height: 260)
    }
}

struct SettingItemView<Content: View>: View {
    let title: String.LocalizationValue
    let loadingState: LoadingState
    @ViewBuilder var content: () -> Content

    @Namespace private var viewId
    @Namespace private var progressViewId

    var body: some View {
        HStack {
            Text(String(localized: title))
                .font(.schwarzerMono(13))
                .foregroundColor(SchwarzerTheme.textPrimary)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack {
                switch loadingState {
                case .loading, .modifying:
                    ProgressView()
                        .progressViewStyle(.circular)
                        .controlSize(.small)
                        .matchedGeometryEffect(id: progressViewId, in: viewId)
                case .success:
                    content()
                        .labelsHidden()
                        .disabled(loadingState != .success)
                case .failed:
                    Text("config.notAvailable")
                        .font(.caption).foregroundStyle(.red)
                        .multilineTextAlignment(.trailing)
                }
            }.animation(.default, value: loadingState)
        }
    }
}
