import SwiftUI

/// Native shell for the Vingo home-screen prototype.
/// The prototype itself is the bundled `Prototype/index.html` (same build as the shared web link).
@main
struct VingoPrototypeApp: App {
    var body: some Scene {
        WindowGroup {
            PrototypeView()
                .ignoresSafeArea()
                .background(Color.white)
        }
    }
}
