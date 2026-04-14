import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = DropletViewModel()

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.04, green: 0.086, blue: 0.157),
                    Color(red: 0.102, green: 0.04, blue: 0.157)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                DropletCanvas(viewModel: viewModel)

                ToolbarView(
                    selectedColor: $viewModel.selectedColor,
                    onClear: { viewModel.clearAll() }
                )
            }
        }
    }
}
