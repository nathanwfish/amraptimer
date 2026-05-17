import SwiftUI

@main
struct AMRAPTimerApp: App {
    var body: some Scene {
        WindowGroup {
            WorkoutTimerView()
                .onAppear {
                    UIApplication.shared.isIdleTimerDisabled = true
                }
                .onDisappear {
                    UIApplication.shared.isIdleTimerDisabled = false
                }
        }
    }
}
