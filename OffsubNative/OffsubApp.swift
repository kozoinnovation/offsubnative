import SwiftUI

@main
struct OffsubApp: App {
    @StateObject private var store = SubscriptionStore()
    @StateObject private var notifications = NotificationManager()
    @AppStorage("offsub.prefersDarkMode") private var prefersDarkMode = false
    @AppStorage("offsub.usesSystemAppearance") private var usesSystemAppearance = true

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .environmentObject(notifications)
                .preferredColorScheme(colorSchemeOverride)
                .task {
                    await store.load()
                    await notifications.configure(with: store.subscriptions)
                }
                .onChange(of: store.subscriptions) { newValue in
                    Task {
                        await store.persist()
                        await notifications.configure(with: newValue)
                    }
                }
        }
    }

    private var colorSchemeOverride: ColorScheme? {
        usesSystemAppearance ? nil : (prefersDarkMode ? .dark : .light)
    }
}

