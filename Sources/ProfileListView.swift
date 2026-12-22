import SwiftUI

struct ProfileListView: View {
    @EnvironmentObject var store: ProfileStore
    @State private var adding = false
    @State private var name = ""
    @State private var home = "https://www.youtube.com"

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.profiles) { profile in
                    NavigationLink(profile.name, value: profile)
                }
                .onDelete(perform: store.delete)
            }
            .navigationTitle("Profils")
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
