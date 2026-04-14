import SwiftUI

struct DropletCanvas: View {
    @ObservedObject var viewModel: DropletViewModel
    @State private var draggedID: UUID?
    @State private var canvasSize: CGSize = .zero

    var body: some View {
        GeometryReader { geometry in
            TimelineView(.animation) { timeline in
                Canvas { context, size in
                    for droplet in viewModel.droplets {
                        drawDroplet(droplet, in: &context)
                    }
                }
            }
            .onChange(of: geometry.size) { newSize in
                canvasSize = newSize
                viewModel.updateBounds(newSize)
            }
            .onAppear {
                canvasSize = geometry.size
                viewModel.updateBounds(geometry.size)
            }
            .gesture(dragGesture)
            .onReceive(Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()) { _ in
                viewModel.tick(dt: 1.0 / 60.0)
            }
        }
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                if draggedID == nil {
                    draggedID = viewModel.beginDrag(at: value.startLocation)
                }
                if let id = draggedID {
                    viewModel.updateDrag(id: id, to: value.location)
                }
            }
            .onEnded { value in
                if let id = draggedID {
                    viewModel.endDrag(id: id)
                } else {
                    // No droplet was dragged — treat as tap
                    let dist = hypot(value.translation.width, value.translation.height)
                    if dist < 5 {
                        viewModel.addDroplet(at: value.startLocation)
                    }
                }
                draggedID = nil
            }
    }

    private func drawDroplet(_ droplet: Droplet, in context: inout GraphicsContext) {
        let center = droplet.position
        let r = droplet.radius
        let color = droplet.color

        // Layer 1: Glow
        let glowRect = CGRect(
            x: center.x - r * 1.5,
            y: center.y - r * 1.5,
            width: r * 3,
            height: r * 3
        )
        let glowGradient = Gradient(colors: [
            color.swiftUIColor.opacity(0.3),
            color.swiftUIColor.opacity(0)
        ])
        context.fill(
            Path(ellipseIn: glowRect),
            with: .radialGradient(
                glowGradient,
                center: center,
                startRadius: 0,
                endRadius: r * 1.5
            )
        )

        // Layer 2: Body
        let bodyRect = CGRect(
            x: center.x - r,
            y: center.y - r,
            width: r * 2,
            height: r * 2
        )
        let bodyGradient = Gradient(colors: [
            color.lighterTint,
            color.swiftUIColor
        ])
        context.fill(
            Path(ellipseIn: bodyRect),
            with: .radialGradient(
                bodyGradient,
                center: CGPoint(x: center.x - r * 0.2, y: center.y - r * 0.2),
                startRadius: 0,
                endRadius: r
            )
        )

        // Layer 3: Specular highlight
        let specRadius = r * 0.3
        let specCenter = CGPoint(x: center.x - r * 0.3, y: center.y - r * 0.35)
        let specRect = CGRect(
            x: specCenter.x - specRadius,
            y: specCenter.y - specRadius * 0.7,
            width: specRadius * 2,
            height: specRadius * 1.4
        )
        let specGradient = Gradient(colors: [
            Color.white.opacity(0.5),
            Color.white.opacity(0)
        ])
        context.fill(
            Path(ellipseIn: specRect),
            with: .radialGradient(
                specGradient,
                center: specCenter,
                startRadius: 0,
                endRadius: specRadius
            )
        )
    }
}
