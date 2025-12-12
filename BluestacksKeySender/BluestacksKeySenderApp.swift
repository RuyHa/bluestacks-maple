import SwiftUI

@main
struct BluestacksKeySenderApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView_Adb()
                .frame(minWidth: 600, minHeight: 600)
        }
        .windowResizability(.contentSize)
    }
}




