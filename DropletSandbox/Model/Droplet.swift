import SwiftUI

struct DropletColor: Equatable {
    var red: CGFloat
    var green: CGFloat
    var blue: CGFloat
    var alpha: CGFloat = 1.0

    var swiftUIColor: Color {
        Color(red: red, green: green, blue: blue, opacity: alpha)
    }

    var lighterTint: Color {
        Color(
            red: min(red + 0.3, 1.0),
            green: min(green + 0.3, 1.0),
            blue: min(blue + 0.3, 1.0),
            opacity: alpha
        )
    }
}

enum PresetColors {
    static let blue = DropletColor(red: 0.2, green: 0.5, blue: 1.0)
    static let red = DropletColor(red: 1.0, green: 0.2, blue: 0.3)
    static let green = DropletColor(red: 0.2, green: 0.9, blue: 0.4)
    static let amber = DropletColor(red: 1.0, green: 0.8, blue: 0.2)

    static let all: [DropletColor] = [blue, red, green, amber]
}

struct Droplet: Identifiable, Equatable {
    let id: UUID
    var position: CGPoint
    var radius: CGFloat
    var color: DropletColor
    var velocity: CGVector

    var area: CGFloat { .pi * radius * radius }

    init(
        id: UUID = UUID(),
        position: CGPoint,
        radius: CGFloat = 20.0,
        color: DropletColor = PresetColors.blue,
        velocity: CGVector = .zero
    ) {
        self.id = id
        self.position = position
        self.radius = radius
        self.color = color
        self.velocity = velocity
    }
}
