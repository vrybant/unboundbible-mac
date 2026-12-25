//
//  Unbound Bible
//  Copyright © Vladimir Rybant.
//

import SwiftUI

public struct BibleScreen: View {
    @State var bibleModel = BibleModel.shared
    @State var bookmarksModel = BookmarksModel.shared
    @State var content: [RowData] = []
    @State var showAlert = false
    @State var selection: RowData? = nil
    
    var device: UIUserInterfaceIdiom {
        UIDevice.current.userInterfaceIdiom
    }
    
    var title: String {
        currBible.verseToString(currVerse, cutted: true) ?? ""
    }

    var selectedVerse: String {
        currBible.verseToString(currVerse, cutted: false) ?? ""
    }

    var currID: RowData? {
        content.first { $0.number == currVerse.number }
    }
    
    func update() {
        content = currBible.getChapter(book: currVerse.book, chapter: currVerse.chapter)
    }

    public var body: some View {
        NavigationStack(path: $bibleModel.route) {
            ScrollViewReader { proxy in
                List(content, id: \.self, selection: $selection) { item in
                    let string = "<l>\(item.number).</l> \(item.text)"
                    let attrString = parse(string)
                    let edgeInsets : EdgeInsets = .init(top: 1, leading: 15, bottom: 1, trailing: 15)
                    Text(attrString)
                        .id(item)
                        .listRowInsets(edgeInsets)
                        .listRowSeparator(.hidden)
                        .font(.body)
                        .dynamicTypeSize(.xLarge)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            handleAction(for: item)
                        }
                        .onLongPressGesture {
                        }
                        .alert(selectedVerse, isPresented: $showAlert, actions: {
                            Button("Copy") {
                                let verses = tools.get_Verses(options: copyOptions)
                                copyToPasteboard(parse(verses))
                                selection = nil
                            }
                            Button("Bookmark") {
                                if let bookmark = selection {
                                    bookmarksModel.content.insert(bookmark, at: 0)
                                }
                                selection = nil
                            }
                            Button("Cancel", role: .cancel) {
                                selection = nil
                            }
                        })
                    
                }
                .gesture(
                    DragGesture(minimumDistance: 30)
                        .onEnded { value in
                            let dx = value.translation.width
                            let dy = value.translation.height

                            // Detecting a horizontal swipe
                            guard abs(dx) > abs(dy) else { return }

                            if let id = content.first {
                                proxy.scrollTo(id, anchor: .top)
                            }

                            if dx < -50 {
                                currBible.nextChapter(verse: &currVerse)
                                update()
                            } else if dx > 50 {
                                currBible.previousChapter(verse: &currVerse)
                                update()
                            }
                        }
                )
                .onAppear {
                    update()
                    
                    if device == .phone {
                        if let id = currID {
                            Task { @MainActor in
                                await Task.yield()
                                withAnimation {
                                    proxy.scrollTo(id, anchor: .center)
                                }
                            }
                        }
                    }
                    
                }
                .listStyle(.plain)
                .toolbar {
                    ToolbarItem(placement: .principal) {
                        Button(title) {
                            bibleModel.route.append(.books)
                        }
                        .bold()
                    }
                }
                .navigationDestination(for: BibleRoute.self) { $0 }
                .safeNavigationBarTitleDisplayMode(.inline)
                
            }
        }
    }
    
    private func handleAction(for item: RowData) {
        selection = item
        currVerse.number = item.number
        Task {
            try? await Task.sleep(for: .seconds(0.05))
            showAlert = true
        }
    }

}

#Preview {
    BibleScreen()
}
