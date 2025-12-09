import SwiftUI

@main
struct StepWidgetApp: App {
    @StateObject private var healthKitManager = HealthKitManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(healthKitManager)
                .task {
                    await healthKitManager.requestAuthorization()
                }
        }
    }
}
