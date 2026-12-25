//
//  Unbound Bible
//  Copyright © Vladimir Rybant
//

import SwiftUI

struct HomeScreen: View {
    @State var model = HomeModel.shared
    
    var body: some View {
        TabView(selection: $model.route) {
            BibleScreen()
                .tag(HomeRoute.bible)
                .tabItem {
                    Image(systemName: "book")
                    Text("Bible")
                }
            SearchScreen()
                .tag(HomeRoute.search)
                .tabItem {
                    Image(systemName: "magnifyingglass")
                    Text("Search")
                }
            BookmarksScreen()
                .tag(HomeRoute.bookmarks)
                .tabItem {
                    Image(systemName: "bookmark")
                    Text("Bookmarks")
                }
            ShelfScreen()
                .tag(HomeRoute.shelf)
                .tabItem {
                    Image(systemName: "books.vertical")
                    Text("Modules")
                }
            #if os(iOS)
//            AboutScreen()
//                .tag(HomeRoute.about)
//                .tabItem {
//                    Image(systemName: "info")
//                    Text("About")
//                }
            #endif
        }
        .tabBarMinimizeBehavior(.onScrollDown)
//      .accentColor(Color("brandPrimary"))
    }
}

#Preview {
    HomeScreen()
}
