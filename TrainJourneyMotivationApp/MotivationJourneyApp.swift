import SwiftUI

@main
struct MotivationJourneyApp: App {
    @StateObject private var journeyManager = JourneyManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(journeyManager)
        }
    }
}
