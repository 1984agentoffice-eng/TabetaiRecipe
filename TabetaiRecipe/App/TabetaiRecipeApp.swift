import SwiftUI

@main
struct TabetaiRecipeApp: App {
    @State private var store = RecipeStore()
    @State private var timers = CookingTimers()

    var body: some Scene {
        WindowGroup {
            TabView {
                CreateView()
                    .tabItem { Label("つくる", systemImage: "fork.knife") }
                RecipeBookView()
                    .tabItem { Label("レシピ帳", systemImage: "book.closed") }
            }
            .environment(store)
            .environment(timers)
        }
    }
}
