import SwiftUI
import LocalAuthentication

@main
struct ProfilsApp: App {
    @StateObject private var store = ProfileStore()
    @Environment(\.scenePhase) private var phase
    @State private var unlocked = false

    var body: some Scene {
        WindowGroup {
            ZStack {
                ProfileListView().environmentObject(store)
                if !unlocked {
                    // Écran opaque tant que le propriétaire n'est pas reconnu.
                    Color(.systemBackground).ignoresSafeArea()
                    Button("Déverrouiller") { unlock() }
                        .buttonStyle(.borderedProminent)
                }
            }
            .onAppear {
                #if targetEnvironment(simulator)
                unlocked = true   // Captures automatiques : pas de Face ID dans le simulateur.
                #else
                unlock()
                #endif
            }
            .onChange(of: phase) { _, new in
                if new == .background { unlocked = false }
            }
        }
    }

    // Face ID, Touch ID ou code de l'iPhone.
    private func unlock() {
        LAContext().evaluatePolicy(.deviceOwnerAuthentication,
                                   localizedReason: "Ouvrir tes profils") { ok, _ in
            Task { @MainActor in if ok { unlocked = true } }
        }
    }
}
