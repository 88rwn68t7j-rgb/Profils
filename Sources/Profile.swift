import Foundation
import WebKit

struct Profile: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var home: String
}

@MainActor
final class ProfileStore: ObservableObject {
    @Published var profiles: [Profile] = [] { didSet { save() } }
    private let key = "profiles"

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let list = try? JSONDecoder().decode([Profile].self, from: data) {
            profiles = list
        }
    }

    private func save() {
        UserDefaults.standard.set(try? JSONEncoder().encode(profiles), forKey: key)
    }

    func add(name: String, home: String) {
        profiles.append(Profile(name: name, home: home))
    }

    /// Supprime le profil et toutes ses données (cookies, connexions).
    func delete(_ offsets: IndexSet) {
        let ids = offsets.map { profiles[$0].id }
        profiles.remove(atOffsets: offsets)
        for id in ids {
            Task {
                // Laisse le temps à la vue web d'être libérée avant d'effacer.
                try? await Task.sleep(for: .seconds(1))
                try? await WKWebsiteDataStore.remove(forIdentifier: id)
            }
        }
    }
}
