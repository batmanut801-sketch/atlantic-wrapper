import SwiftUI

@main
struct AtlanticApp: App {
    var body: some Scene {
        WindowGroup {
            WrapperView()
                .ignoresSafeArea(edges: .bottom)
        }
    }
}
