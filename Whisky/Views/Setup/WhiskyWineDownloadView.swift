//
//  WhiskyWineDownloadView.swift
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

struct WhiskyWineDownloadView: View {
    @State private var fractionProgress: Double = 0
    @State private var completedBytes: Int64 = 0
    @State private var totalBytes: Int64 = 0
    @State private var downloadSpeed: Double = 0
    @State private var downloadTask: URLSessionDownloadTask?
    @State private var observation: NSKeyValueObservation?
    @State private var startTime: Date?
    @State private var downloadFailed: Bool = false
    @State private var failureReason: String = ""
    @Binding var tarLocation: URL
    @Binding var path: [SetupStage]
    var body: some View {
        ZStack {
            SchwarzerTheme.background.ignoresSafeArea()
            SchwarzerTheme.backgroundGradient.ignoresSafeArea()

            VStack {
                VStack {
                    Text("setup.whiskywine.download")
                        .font(.schwarzerTitle())
                        .schwarzerGradientText()
                    Text("setup.whiskywine.download.subtitle")
                        .font(.schwarzerBody())
                        .foregroundColor(SchwarzerTheme.textSecondary)
                    Spacer()
                    if downloadFailed {
                        VStack(spacing: 12) {
                            Image(systemName: "xmark.circle")
                                .resizable()
                                .frame(width: 60, height: 60)
                                .foregroundStyle(SchwarzerTheme.danger)
                            Text("Failed to download WhiskyWine")
                                .font(.schwarzerMono(12))
                                .foregroundColor(SchwarzerTheme.textPrimary)
                            Text(failureReason)
                                .font(.schwarzerMono(11))
                                .foregroundColor(SchwarzerTheme.textSecondary)
                                .multilineTextAlignment(.center)
                            HStack {
                                Button("setup.quit") {
                                    exit(0)
                                }
                                .keyboardShortcut(.cancelAction)
                                Button("setup.retry") {
                                    startDownload()
                                }
                                .keyboardShortcut(.defaultAction)
                            }
                        }
                        .padding(.horizontal)
                    } else {
                        VStack {
                            ProgressView(value: fractionProgress, total: 1)
                                .tint(SchwarzerTheme.accent)
                            HStack {
                                HStack {
                                    Text(String(format: String(localized: "setup.whiskywine.progress"),
                                                formatBytes(bytes: completedBytes),
                                                formatBytes(bytes: totalBytes)))
                                    + Text(String(" "))
                                    + (shouldShowEstimate() ?
                                       Text(String(format: String(localized: "setup.whiskywine.eta"),
                                                   formatRemainingTime(remainingBytes: totalBytes - completedBytes)))
                                       : Text(String()))
                                    Spacer()
                                }
                                .font(.schwarzerMono(12))
                                .foregroundColor(SchwarzerTheme.textSecondary)
                                .monospacedDigit()
                            }
                        }
                        .padding(.horizontal)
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
            startDownload()
        }
    }

    func startDownload() {
        downloadFailed = false
        fractionProgress = 0
        completedBytes = 0
        totalBytes = 0

        Task {
            guard let url = URL(string: "https://data.getwhisky.app/Wine/Libraries.tar.gz") else {
                downloadFailed = true
                failureReason = "Invalid download URL."
                return
            }

            downloadTask = URLSession(configuration: .ephemeral).downloadTask(with: url) { fileUrl, response, error in
                Task.detached {
                    await self.handleDownloadCompletion(fileUrl: fileUrl, response: response, error: error)
                }
            }
            observation = downloadTask?.observe(\.countOfBytesReceived) { task, _ in
                Task {
                    await MainActor.run {
                        let currentTime = Date()
                        let elapsedTime = currentTime.timeIntervalSince(startTime ?? currentTime)
                        if completedBytes > 0 {
                            downloadSpeed = Double(completedBytes) / elapsedTime
                        }
                        totalBytes = task.countOfBytesExpectedToReceive
                        completedBytes = task.countOfBytesReceived
                        fractionProgress = Double(completedBytes) / Double(totalBytes)
                    }
                }
            }
            startTime = Date()
            downloadTask?.resume()
        }
    }

    @MainActor
    func handleDownloadCompletion(fileUrl: URL?, response: URLResponse?, error: Error?) {
        if let error {
            downloadFailed = true
            failureReason = error.localizedDescription
            return
        }
        if let httpResponse = response as? HTTPURLResponse,
           !(200..<300).contains(httpResponse.statusCode) {
            downloadFailed = true
            failureReason = "Server returned HTTP \(httpResponse.statusCode)."
            return
        }
        guard let fileUrl else {
            downloadFailed = true
            failureReason = "No file was downloaded."
            return
        }
        tarLocation = fileUrl
        proceed()
    }

    func formatBytes(bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        formatter.zeroPadsFractionDigits = true
        return formatter.string(fromByteCount: bytes)
    }

    func shouldShowEstimate() -> Bool {
        let elapsedTime = Date().timeIntervalSince(startTime ?? Date())
        return Int(elapsedTime.rounded()) > 5 && completedBytes != 0
    }

    func formatRemainingTime(remainingBytes: Int64) -> String {
        let remainingTimeInSeconds = Double(remainingBytes) / downloadSpeed

        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute, .second]
        formatter.unitsStyle = .full
        if shouldShowEstimate() {
            return formatter.string(from: TimeInterval(remainingTimeInSeconds)) ?? ""
        } else {
            return ""
        }
    }

    func proceed() {
        path.append(.whiskyWineInstall)
    }
}
