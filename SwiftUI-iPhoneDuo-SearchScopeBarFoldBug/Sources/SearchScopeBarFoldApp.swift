import SwiftUI

@main
struct SearchScopeBarFoldApp: App {
    @State private var compactColumn: NavigationSplitViewColumn = .detail

    var body: some Scene {
        WindowGroup {
            NavigationSplitView(preferredCompactColumn: $compactColumn) {
                List {
                    NavigationLink("Documents") {
                        DocumentList()
                    }
                }
                .navigationTitle("Folders")
            } detail: {
                DocumentList()
            }
        }
    }
}

private struct DocumentList: View {
    @State private var query = ""
    @State private var isSearchPresented = false
    @State private var scope = "All"

    private let documents = ["Project Plan", "Meeting Notes"]

    var body: some View {
        List(documents.filter { query.isEmpty || $0.localizedCaseInsensitiveContains(query) }, id: \.self) { document in
            Text(document)
        }
        .navigationTitle("Documents")
        .searchable(text: $query, isPresented: $isSearchPresented, placement: .automatic, prompt: "Search")
        .searchScopes($scope, activation: .onTextEntry) {
            Text("All").tag("All")
            Text("Shared").tag("Shared")
            Text("Recents").tag("Recents")
            Text("Personal").tag("Personal")
        }
    }
}
