//
//  ActionView.swift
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

struct ActionView: View {
    let text: LocalizedStringKey
    let subtitle: String
    let actionName: LocalizedStringKey
    let action: () -> Void

    init(
        text: LocalizedStringKey,
        subtitle: String = "",
        actionName: LocalizedStringKey,
        action: @escaping () -> Void
    ) {
        self.text = text
        self.subtitle = subtitle
        self.actionName = actionName
        self.action = action
    }

    var body: some View {
        HStack(alignment: subtitle.isEmpty ? .center : .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text(text)
                    .font(.schwarzerMono(13))
                    .foregroundColor(SchwarzerTheme.textPrimary)

                if !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.schwarzerMono(11))
                        .foregroundColor(SchwarzerTheme.textSecondary)
                        .truncationMode(.middle)
                        .lineLimit(2)
                        .help(subtitle)
                }
            }
            Spacer()
            Button(actionName) {
                action()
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
        }
    }
}
