import SwiftUI

@MainActor
final class DropletViewModel: ObservableObject {
    @Published private(set) var droplets: [Droplet] = []
    @Published var selectedColor: DropletColor = PresetColors.blue

    var physics = PhysicsEngine()
    private(set) var draggedDropletID: UUID?

    func updateBounds(_ size: CGSize) {
        physics.boundarySize = size
    }

    func addDroplet(at position: CGPoint) {
        let droplet = Droplet(position: position, color: selectedColor)
        droplets.append(droplet)
    }

    func beginDrag(at position: CGPoint) -> UUID? {
        // Hit test in reverse order (topmost first)
        for droplet in droplets.reversed() {
            let dx = droplet.position.x - position.x
            let dy = droplet.position.y - position.y
            let dist = sqrt(dx * dx + dy * dy)
            if dist <= droplet.radius {
                draggedDropletID = droplet.id
                return droplet.id
            }
        }
        return nil
    }

    func updateDrag(id: UUID, to position: CGPoint) {
        guard let index = droplets.firstIndex(where: { $0.id == id }) else { return }
        droplets[index].position = position
        droplets[index].velocity = .zero
    }

    func endDrag(id: UUID) {
        draggedDropletID = nil
    }

    func clearAll() {
        droplets.removeAll()
        draggedDropletID = nil
    }

    func tick(dt: CGFloat) {
        guard !droplets.isEmpty else { return }
        let newDroplets = physics.step(droplets, dt: dt, draggedID: draggedDropletID)
        if newDroplets != droplets {
            droplets = newDroplets
        }
        // If dragged droplet was merged, clear drag state
        if let dragID = draggedDropletID,
           !droplets.contains(where: { $0.id == dragID }) {
            draggedDropletID = nil
        }
    }
}
