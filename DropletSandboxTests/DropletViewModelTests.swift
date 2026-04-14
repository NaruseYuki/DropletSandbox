import XCTest
@testable import DropletSandbox

@MainActor
final class DropletViewModelTests: XCTestCase {

    private var vm: DropletViewModel!

    override func setUp() {
        vm = DropletViewModel()
        vm.updateBounds(CGSize(width: 400, height: 800))
    }

    func testAddDroplet() {
        vm.addDroplet(at: CGPoint(x: 100, y: 100))
        XCTAssertEqual(vm.droplets.count, 1)
        XCTAssertEqual(vm.droplets[0].position, CGPoint(x: 100, y: 100))
    }

    func testAddDropletUsesSelectedColor() {
        vm.selectedColor = PresetColors.red
        vm.addDroplet(at: CGPoint(x: 100, y: 100))
        XCTAssertEqual(vm.droplets[0].color, PresetColors.red)
    }

    func testClearAll() {
        vm.addDroplet(at: CGPoint(x: 100, y: 100))
        vm.addDroplet(at: CGPoint(x: 200, y: 200))
        vm.clearAll()
        XCTAssertTrue(vm.droplets.isEmpty)
    }

    func testDragMovesDroplet() {
        vm.addDroplet(at: CGPoint(x: 100, y: 100))
        let id = vm.beginDrag(at: CGPoint(x: 100, y: 100))
        XCTAssertNotNil(id)

        vm.updateDrag(id: id!, to: CGPoint(x: 200, y: 200))
        XCTAssertEqual(vm.droplets[0].position, CGPoint(x: 200, y: 200))

        vm.endDrag(id: id!)
    }

    func testDragHitTestFindsTopmost() {
        // Add two droplets at same position
        vm.addDroplet(at: CGPoint(x: 100, y: 100))
        vm.addDroplet(at: CGPoint(x: 100, y: 100))

        let secondID = vm.droplets[1].id
        let hitID = vm.beginDrag(at: CGPoint(x: 100, y: 100))

        // Should hit the second (topmost / most recently added)
        XCTAssertEqual(hitID, secondID)
    }

    func testTickCallsPhysics() {
        vm.addDroplet(at: CGPoint(x: 100, y: 100))
        // Give it a velocity by manipulating directly
        var d = vm.droplets[0]
        d.velocity = CGVector(dx: 600, dy: 0)
        // Replace via clearAll + manual insert
        vm.clearAll()
        // Use addDroplet then modify - but we can't modify directly.
        // Instead test tick with merging: add two close droplets
        vm.selectedColor = PresetColors.blue
        vm.addDroplet(at: CGPoint(x: 100, y: 100))
        vm.selectedColor = PresetColors.red
        vm.addDroplet(at: CGPoint(x: 110, y: 100))

        vm.tick(dt: 1.0 / 60.0)

        // After tick, the two close droplets should merge
        XCTAssertEqual(vm.droplets.count, 1)
    }
}
