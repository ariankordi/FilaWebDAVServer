import SwiftUI

@main
struct FilaWebDAVApp: App {
    @StateObject private var share = Share()

    var body: some Scene {
        WindowGroup {
            ConsoleView().environmentObject(share)
        }
    }
}
