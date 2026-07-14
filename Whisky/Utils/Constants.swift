//
//  Constants.swift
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

import Foundation
import SwiftUI

enum ViewWidth {
    static let small: Double = 400
    static let medium: Double = 500
    static let large: Double = 600
}

enum SchwarzerTheme {
    // MARK: - Colors

    static let background = Color(hex: "#050508")
    static let surface = Color(hex: "#0f0f14")
    static let surfaceTranslucent = Color(hex: "#0f0f14").opacity(0.6)
    static let accent = Color(hex: "#7f93ff")
    static let accentLight = Color(hex: "#aab4ff")
    static let textPrimary = Color(hex: "#e2e8f0")
    static let textSecondary = Color(hex: "#8892b0")
    static let textMuted = Color(hex: "#a1a1aa")
    static let border = Color.white.opacity(0.05)
    static let borderHover = Color(hex: "#7f93ff").opacity(0.3)
    static let glowShadow = Color(hex: "#7f93ff").opacity(0.15)
    static let danger = Color(hex: "#ff4757")
    static let success = Color(hex: "#2ed573")
    static let warning = Color(hex: "#ffa502")

    // MARK: - Gradient

    static let titleGradient = LinearGradient(
        colors: [.white, Color(hex: "#a1a1aa")],
        startPoint: .top,
        endPoint: .bottom
    )

    static let backgroundGradient = RadialGradient(
        colors: [Color(hex: "#141928").opacity(0.4), .clear],
        center: .top,
        startRadius: 0,
        endRadius: 500
    )

    // MARK: - Fonts

    static let headerFont: Font = .system(size: 28, weight: .bold, design: .monospaced)
    static let titleFont: Font = .system(size: 20, weight: .semibold, design: .monospaced)
    static let bodyFont: Font = .system(size: 14, weight: .light, design: .default)
    static let monoFont: Font = .system(size: 12, weight: .regular, design: .monospaced)
    static let monoSmall: Font = .system(size: 11, weight: .regular, design: .monospaced)
    static let labelFont: Font = .system(size: 10, weight: .medium, design: .monospaced)

    // MARK: - Dimensions

    static let cornerRadius: CGFloat = 8
    static let smallCornerRadius: CGFloat = 6
    static let cardPadding: CGFloat = 16
    static let sidebarWidth: CGFloat = 260

    // MARK: - Animation

    static let hoverAnimation: Animation = .easeInOut(duration: 0.3)
    static let springAnimation: Animation = .spring(response: 0.4, dampingFraction: 0.8)
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let alpha, red, green, blue: UInt64
        switch hex.count {
        case 3:
            (alpha, red, green, blue) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (alpha, red, green, blue) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (alpha, red, green, blue) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (alpha, red, green, blue) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(red) / 255,
            green: Double(green) / 255,
            blue: Double(blue) / 255,
            opacity: Double(alpha) / 255
        )
    }
}

extension Font {
    static func schwarzerHeader(_ size: CGFloat = 28) -> Font {
        .system(size: size, weight: .bold, design: .monospaced)
    }

    static func schwarzerTitle(_ size: CGFloat = 20) -> Font {
        .system(size: size, weight: .semibold, design: .monospaced)
    }

    static func schwarzerBody(_ size: CGFloat = 14) -> Font {
        .system(size: size, weight: .light, design: .default)
    }

    static func schwarzerMono(_ size: CGFloat = 12) -> Font {
        .system(size: size, weight: .regular, design: .monospaced)
    }

    static func schwarzerLabel(_ size: CGFloat = 10) -> Font {
        .system(size: size, weight: .medium, design: .monospaced)
    }
}

// Card style modifier (like the .btn cards on schwarzerregen.com)
struct SchwarzerCardModifier: ViewModifier {
    @State private var isHovered = false
    var interactive: Bool = true

    func body(content: Content) -> some View {
        content
            .background(SchwarzerTheme.surfaceTranslucent)
            .clipShape(RoundedRectangle(cornerRadius: SchwarzerTheme.cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: SchwarzerTheme.cornerRadius)
                    .stroke(isHovered ? SchwarzerTheme.borderHover : SchwarzerTheme.border, lineWidth: 1)
            )
            .shadow(color: isHovered ? SchwarzerTheme.glowShadow : .clear, radius: 15, y: 5)
            .offset(y: isHovered && interactive ? -2 : 0)
            .animation(SchwarzerTheme.hoverAnimation, value: isHovered)
            .onHover { hovering in
                if interactive {
                    isHovered = hovering
                }
            }
    }
}

// Accent left bar that scales on hover (like schwarzerregen.com ::before)
struct SchwarzerAccentBarModifier: ViewModifier {
    @State private var isHovered = false

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .leading) {
                Rectangle()
                    .fill(SchwarzerTheme.accent)
                    .frame(width: 2)
                    .scaleEffect(y: isHovered ? 1 : 0, anchor: .bottom)
                    .animation(SchwarzerTheme.hoverAnimation, value: isHovered)
            }
            .onHover { isHovered = $0 }
    }
}

// Gradient text modifier
struct SchwarzerGradientText: ViewModifier {
    func body(content: Content) -> some View {
        content
            .foregroundStyle(SchwarzerTheme.titleGradient)
    }
}

// Blinking cursor modifier
struct BlinkingCursor: View {
    @State private var visible = true

    var body: some View {
        Text("_")
            .foregroundColor(SchwarzerTheme.accent)
            .font(.schwarzerMono())
            .opacity(visible ? 1 : 0)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.5).repeatForever()) {
                    visible.toggle()
                }
            }
    }
}

// View extension for convenience
extension View {
    func schwarzerCard(interactive: Bool = true) -> some View {
        modifier(SchwarzerCardModifier(interactive: interactive))
    }

    func schwarzerAccentBar() -> some View {
        modifier(SchwarzerAccentBarModifier())
    }

    func schwarzerGradientText() -> some View {
        modifier(SchwarzerGradientText())
    }
}
