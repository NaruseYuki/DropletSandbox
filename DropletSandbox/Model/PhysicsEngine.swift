import Foundation
import CoreGraphics

struct PhysicsEngine {
    var boundarySize: CGSize = .zero
    let mergeFactor: CGFloat = 0.7
    let dampingFactor: CGFloat = 0.95

    func step(_ droplets: [Droplet], dt: CGFloat, draggedID: UUID? = nil) -> [Droplet] {
        guard !droplets.isEmpty else { return droplets }
        var result = applyVelocity(droplets, dt: dt, draggedID: draggedID)
        result = applyDamping(result, draggedID: draggedID)
        result = detectMerges(result)
        result = enforceBoundaries(result)
        return result
    }

    func applyVelocity(_ droplets: [Droplet], dt: CGFloat, draggedID: UUID? = nil) -> [Droplet] {
        droplets.map { droplet in
            if droplet.id == draggedID { return droplet }
            var d = droplet
            d.position.x += d.velocity.dx * dt
            d.position.y += d.velocity.dy * dt
            return d
        }
    }

    func applyDamping(_ droplets: [Droplet], draggedID: UUID? = nil) -> [Droplet] {
        droplets.map { droplet in
            if droplet.id == draggedID { return droplet }
            var d = droplet
            d.velocity.dx *= dampingFactor
            d.velocity.dy *= dampingFactor
            // Stop near-zero velocities
            if abs(d.velocity.dx) < 0.1 && abs(d.velocity.dy) < 0.1 {
                d.velocity = .zero
            }
            return d
        }
    }

    func detectMerges(_ droplets: [Droplet]) -> [Droplet] {
        var result = droplets
        var merged = true

        while merged {
            merged = false
            for i in 0..<result.count {
                for j in (i + 1)..<result.count {
                    let dx = result[i].position.x - result[j].position.x
                    let dy = result[i].position.y - result[j].position.y
                    let dist = sqrt(dx * dx + dy * dy)
                    let threshold = (result[i].radius + result[j].radius) * mergeFactor

                    if dist < threshold {
                        let a = result[i]
                        let b = result[j]
                        let newArea = a.area + b.area
                        let newRadius = sqrt(newArea / .pi)
                        let totalArea = a.area + b.area
                        let newPosition = CGPoint(
                            x: (a.area * a.position.x + b.area * b.position.x) / totalArea,
                            y: (a.area * a.position.y + b.area * b.position.y) / totalArea
                        )
                        let newColor = blendColors(a.color, areaA: a.area, b.color, areaB: b.area)
                        let newVelocity = CGVector(
                            dx: (a.area * a.velocity.dx + b.area * b.velocity.dx) / totalArea,
                            dy: (a.area * a.velocity.dy + b.area * b.velocity.dy) / totalArea
                        )

                        let mergedDroplet = Droplet(
                            position: newPosition,
                            radius: newRadius,
                            color: newColor,
                            velocity: newVelocity
                        )

                        result.remove(at: j)
                        result.remove(at: i)
                        result.append(mergedDroplet)
                        merged = true
                        break
                    }
                }
                if merged { break }
            }
        }

        return result
    }

    func enforceBoundaries(_ droplets: [Droplet]) -> [Droplet] {
        guard boundarySize.width > 0, boundarySize.height > 0 else { return droplets }

        return droplets.map { droplet in
            var d = droplet
            let minX = d.radius
            let maxX = boundarySize.width - d.radius
            let minY = d.radius
            let maxY = boundarySize.height - d.radius

            if d.position.x < minX {
                d.position.x = minX
                d.velocity.dx = 0
            } else if d.position.x > maxX {
                d.position.x = maxX
                d.velocity.dx = 0
            }

            if d.position.y < minY {
                d.position.y = minY
                d.velocity.dy = 0
            } else if d.position.y > maxY {
                d.position.y = maxY
                d.velocity.dy = 0
            }

            return d
        }
    }
}
