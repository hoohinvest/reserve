//
//  Theme.swift
//  Reserve
//

import SwiftUI

extension Color {
    static let reservePrimary = Color(red: 0.15, green: 0.35, blue: 0.55)
    static let reserveBackground = Color(red: 0.97, green: 0.97, blue: 0.98)
    static let reserveCardBackground = Color.white
    static let reserveGreen = Color(red: 0.2, green: 0.6, blue: 0.4)
    static let reserveRed = Color(red: 0.85, green: 0.3, blue: 0.25)
    static let reserveSecondary = Color(red: 0.45, green: 0.45, blue: 0.5)
    static let reserveBorder = Color(red: 0.9, green: 0.9, blue: 0.92)
}

extension View {
    func reserveCard() -> some View {
        self
            .padding()
            .background(Color.reserveCardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 2)
    }
}
