//
//  BottleVM.swift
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

import AppKit
import Foundation
import SemanticVersion
import WhiskyKit

// swiftlint:disable:next todo
// TODO: Don't use unchecked!
final class BottleVM: ObservableObject, @unchecked Sendable {
    @MainActor static let shared = BottleVM()

    var bottlesList = BottleData()
    @Published var bottles: [Bottle] = []

    @MainActor
    func loadBottles() {
        bottles = bottlesList.loadBottles()
    }

    func countActive() -> Int {
        return bottles.filter { $0.isAvailable == true }.count
    }

    @MainActor
    func createNewBottle(bottleName: String, winVersion: WinVersion, bottleURL: URL) -> URL? {
        let newBottleDir = bottleURL.appending(path: UUID().uuidString)

        do {
            try FileManager.default.createDirectory(atPath: newBottleDir.path(percentEncoded: false),
                                                    withIntermediateDirectories: true)
        } catch {
            print("Failed to create new bottle directory: \(error)")
            return nil
        }

        let bottle = Bottle(bottleUrl: newBottleDir, inFlight: true)
        bottle.settings.windowsVersion = winVersion
        bottle.settings.name = bottleName
        self.bottles.append(bottle)

        Task.detached {
            do {
                try await Wine.changeWinVersion(bottle: bottle, win: winVersion)
                let wineVer = try await Wine.wineVersion()
                let parsedWineVer = SemanticVersion(wineVer) ?? SemanticVersion(0, 0, 0)

                await MainActor.run {
                    bottle.settings.wineVersion = parsedWineVer
                    self.bottlesList.paths.append(newBottleDir)
                    self.loadBottles()
                }
            } catch {
                print("Failed to create new bottle: \(error)")
                await MainActor.run {
                    if let index = self.bottles.firstIndex(of: bottle) {
                        self.bottles.remove(at: index)
                    }

                    let alert = NSAlert()
                    alert.messageText = String(localized: "alert.message")
                    alert.informativeText = String(localized: "alert.info")
                    + " \(bottleName): "
                    + error.localizedDescription
                    alert.alertStyle = .critical
                    alert.addButton(withTitle: String(localized: "button.ok"))
                    alert.runModal()
                }
            }
        }
        return newBottleDir
    }
}
