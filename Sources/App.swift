import SwiftUI

@main
struct ProfilsApp: App {
    @StateObject private var store = ProfileStore()
    var body: some Scene {
        WindowGroup { ProfileListView().environmentObject(store) }
    }
}
