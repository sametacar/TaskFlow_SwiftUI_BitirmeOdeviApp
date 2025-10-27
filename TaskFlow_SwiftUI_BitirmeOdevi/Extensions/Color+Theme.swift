//
//  Color+Theme.swift
//  TaskFlow_SwiftUI_BitirmeOdevi
//
//  Created by vili on 21.10.2025.
//

import SwiftUI

extension Color {
    static let customBackground = Color(
        light: Color(red: 0.95, green: 0.95, blue: 0.97), // Light mode: Açık gri-beyaz
        dark: Color(red: 0.11, green: 0.11, blue: 0.12)    // Dark mode: Soft siyah (#1C1C1E)
    )

    static let customSecondaryBackground = Color(
        light: .white,
        dark: Color(red: 0.17, green: 0.17, blue: 0.18)    // Dark mode: Biraz daha açık (#2C2C2E)
    )
}

extension Color {
    init(light: Color, dark: Color) {
        self.init(uiColor: UIColor(light: UIColor(light), dark: UIColor(dark)))
    }
}

extension UIColor {
    convenience init(light: UIColor, dark: UIColor) {
        self.init { traitCollection in
            switch traitCollection.userInterfaceStyle {
            case .dark:
                return dark
            case .light, .unspecified:
                return light
            @unknown default:
                return light
            }
        }
    }
}
