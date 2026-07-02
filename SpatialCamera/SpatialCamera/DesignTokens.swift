import SwiftUI

enum AppColor {
    static let ink = Color(red: 0.102, green: 0.102, blue: 0.180)
    static let black = Color(red: 0.031, green: 0.031, blue: 0.031)
    static let paper = Color(red: 0.973, green: 0.980, blue: 0.988)
    static let quietText = Color(red: 0.420, green: 0.447, blue: 0.502)
    static let dimText = Color(red: 0.290, green: 0.290, blue: 0.290)
    static let mint = Color(red: 0.659, green: 0.902, blue: 0.812)
    static let peach = Color(red: 1.000, green: 0.827, blue: 0.714)
}

extension Font {
    static func instrument(_ size: CGFloat) -> Font {
        .system(size: size, weight: .light, design: .serif)
    }

    static func appleText(_ size: CGFloat, weight: Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    static func appleDisplay(_ size: CGFloat, weight: Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .default)
    }
}

extension Animation {
    static let quietSpring = Animation.spring(response: 0.42, dampingFraction: 0.88, blendDuration: 0.08)
    static let softFade = Animation.easeInOut(duration: 0.32)
}
