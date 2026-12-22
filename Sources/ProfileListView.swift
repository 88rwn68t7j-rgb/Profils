import SwiftUI

struct ProfileListView: View {
    @EnvironmentObject var store: ProfileStore
    @State private var path: [Profile] = []
    @State private var adding = false
    @State private var name = ""
    @State private var home = "https://www.youtube.com"

    var body: some View {
        NavigationStack(path: $path) {
            List {
                ForEach(store.profiles) { profile in
                    NavigationLink(profile.name, value: profile)
                }
                .onDelete(perform: store.delete)
            }
            .navigationTitle("Profils")
            #if targetEnvironment(simulator)
            .task {
                let args = ProcessInfo.processInfo.arguments
                if args.contains("-demo"), store.profiles.isEmpty {
                    store.add(name: "Chaîne football", home: "https://www.youtube.com")
                    store.add(name: "Chaîne géopolitique", home: "https://www.youtube.com")
                }
                if args.contains("-open"), let first = store.profiles.first { path = [first] }
            }
            #endif
            .navigationDestination(for: Profile.self) { BrowserView(profile: $0) }
            .toolbar {
                Button { adding = true } label: { Image(systemName: "plus") }
            }
            .alert("Nouveau profil", isPresented: $adding) {
                TextField("Nom", text: $name)
                TextField("Page d'accueil", text: $home)
                    .textInputAutocapitalization(.never)
                Button("Créer") {
                    if !name.isEmpty { store.add(name: name, home: home) }
                    name = ""
                }
                Button("Annuler", role: .cancel) { name = "" }
            }
        }
    }
}
