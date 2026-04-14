import XCTest
@testable import DropletSandbox

final class PhysicsEngineTests: XCTestCase {

    private let accuracy: CGFloat = 0.01
    private var engine: PhysicsEngine!

    override func setUp() {
        engine = PhysicsEngine()
        engine.boundarySize = CGSize(width: 400, height: 800)
    }

    func testNoMergeWhenFarApart() {
        let a = Droplet(position: CGPoint(x: 50, y: 50), radius: 20, color: PresetColors.blue)
        let b = Droplet(position: CGPoint(x: 200, y: 200), radius: 20, color: PresetColors.red)

        let result = engine.detectMerges([a, b])
        XCTAssertEqual(result.count, 2)
    }

    func testMergeWhenClose() {
        let a = Droplet(position: CGPoint(x: 100, y: 100), radius: 20, color: PresetColors.blue)
        let b = Droplet(position: CGPoint(x: 120, y: 100), radius: 20, color: PresetColors.red)
        // distance = 20, threshold = (20+20)*0.7 = 28 → 20 < 28 → merge

        let result = engine.detectMerges([a, b])
        XCTAssertEqual(result.count, 1)
    }

    func testMergedRadiusConservesArea() {
        let a = Droplet(position: CGPoint(x: 100, y: 100), radius: 20, color: PresetColors.blue)
        let b = Droplet(position: CGPoint(x: 115, y: 100), radius: 15, color: PresetColors.red)

        let result = engine.detectMerges([a, b])
        XCTAssertEqual(result.count, 1)

        let merged = result[0]
        let expectedRadius = sqrt((a.area + b.area) / .pi)
        XCTAssertEqual(merged.radius, expectedRadius, accuracy: accuracy)
    }

    func testMergedPositionIsAreaWeighted() {
        let a = Droplet(position: CGPoint(x: 100, y: 100), radius: 20, color: PresetColors.blue)
        let b = Droplet(position: CGPoint(x: 115, y: 100), radius: 10, color: PresetColors.red)

        let result = engine.detectMerges([a, b])
        XCTAssertEqual(result.count, 1)

        let merged = result[0]
        // Larger droplet (a) should pull position toward itself
        XCTAssertLessThan(merged.position.x, 110)
        XCTAssertGreaterThan(merged.position.x, 100)
    }

    func testChainMerge() {
        // Three droplets in a line, each close enough to merge
        let a = Droplet(position: CGPoint(x: 100, y: 100), radius: 20, color: PresetColors.blue)
        let b = Droplet(position: CGPoint(x: 120, y: 100), radius: 20, color: PresetColors.red)
        let c = Droplet(position: CGPoint(x: 140, y: 100), radius: 20, color: PresetColors.green)

        let result = engine.detectMerges([a, b, c])
        // After first merge (a+b), the merged droplet has larger radius and may overlap c
        XCTAssertLessThanOrEqual(result.count, 2)
    }

    func testBoundaryClampX() {
        let d = Droplet(position: CGPoint(x: 395, y: 100), radius: 20, color: PresetColors.blue)

        let result = engine.enforceBoundaries([d])
        XCTAssertEqual(result[0].position.x, 380, accuracy: accuracy) // 400 - 20
    }

    func testBoundaryClampY() {
        let d = Droplet(position: CGPoint(x: 100, y: 790), radius: 20, color: PresetColors.blue)

        let result = engine.enforceBoundaries([d])
        XCTAssertEqual(result[0].position.y, 780, accuracy: accuracy) // 800 - 20
    }

    func testBoundaryZerosVelocity() {
        let d = Droplet(
            position: CGPoint(x: 395, y: 100),
            radius: 20,
            color: PresetColors.blue,
            velocity: CGVector(dx: 50, dy: 0)
        )

        let result = engine.enforceBoundaries([d])
        XCTAssertEqual(result[0].velocity.dx, 0, accuracy: accuracy)
    }

    func testDampingReducesVelocity() {
        let d = Droplet(
            position: CGPoint(x: 100, y: 100),
            radius: 20,
            color: PresetColors.blue,
            velocity: CGVector(dx: 100, dy: 100)
        )

        let result = engine.applyDamping([d])
        XCTAssertLessThan(abs(result[0].velocity.dx), 100)
        XCTAssertLessThan(abs(result[0].velocity.dy), 100)
    }

    func testStepIntegration() {
        let d = Droplet(
            position: CGPoint(x: 100, y: 100),
            radius: 20,
            color: PresetColors.blue,
            velocity: CGVector(dx: 60, dy: 0)
        )

        let result = engine.step([d], dt: 1.0 / 60.0)
        XCTAssertGreaterThan(result[0].position.x, 100)
    }
}
