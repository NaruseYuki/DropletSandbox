import XCTest
@testable import DropletSandbox

final class ColorBlendingTests: XCTestCase {

    private let accuracy: CGFloat = 0.001

    func testEqualSizeBlend() {
        let blue = PresetColors.blue
        let red = PresetColors.red
        let area: CGFloat = 100

        let result = blendColors(blue, areaA: area, red, areaB: area)

        XCTAssertEqual(result.red, 0.6, accuracy: accuracy)
        XCTAssertEqual(result.green, 0.35, accuracy: accuracy)
        XCTAssertEqual(result.blue, 0.65, accuracy: accuracy)
    }

    func testUnequalSizeBlend() {
        let blue = PresetColors.blue
        let red = PresetColors.red
        let largeArea: CGFloat = 900
        let smallArea: CGFloat = 100

        let result = blendColors(blue, areaA: largeArea, red, areaB: smallArea)

        // Should be mostly blue
        XCTAssertLessThan(result.red, 0.4)
        XCTAssertGreaterThan(result.blue, 0.8)
    }

    func testSameColorBlend() {
        let blue = PresetColors.blue
        let result = blendColors(blue, areaA: 200, blue, areaB: 300)

        XCTAssertEqual(result.red, blue.red, accuracy: accuracy)
        XCTAssertEqual(result.green, blue.green, accuracy: accuracy)
        XCTAssertEqual(result.blue, blue.blue, accuracy: accuracy)
    }

    func testBlendComponentsInRange() {
        let c1 = DropletColor(red: 1.0, green: 1.0, blue: 1.0)
        let c2 = DropletColor(red: 0.0, green: 0.0, blue: 0.0)

        let result = blendColors(c1, areaA: 100, c2, areaB: 100)

        XCTAssertGreaterThanOrEqual(result.red, 0.0)
        XCTAssertLessThanOrEqual(result.red, 1.0)
        XCTAssertGreaterThanOrEqual(result.green, 0.0)
        XCTAssertLessThanOrEqual(result.green, 1.0)
        XCTAssertGreaterThanOrEqual(result.blue, 0.0)
        XCTAssertLessThanOrEqual(result.blue, 1.0)
    }
}
