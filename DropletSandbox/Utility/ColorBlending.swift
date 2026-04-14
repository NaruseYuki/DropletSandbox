import CoreGraphics

func blendColors(
    _ a: DropletColor, areaA: CGFloat,
    _ b: DropletColor, areaB: CGFloat
) -> DropletColor {
    let totalArea = areaA + areaB
    guard totalArea > 0 else { return a }

    return DropletColor(
        red: (areaA * a.red + areaB * b.red) / totalArea,
        green: (areaA * a.green + areaB * b.green) / totalArea,
        blue: (areaA * a.blue + areaB * b.blue) / totalArea
    )
}
