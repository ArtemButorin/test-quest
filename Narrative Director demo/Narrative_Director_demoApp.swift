//
//  Narrative_Director_demoApp.swift
//  Narrative Director demo
//
//  Created by Артем Буторин on 07.12.2026.
//

import SwiftUI
import SwiftData

@main
struct Narrative_Director_demoApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

//    var body: some Scene {
//        WindowGroup {
//            TestView()
//                .preferredColorScheme(.dark)
//        }
//        .modelContainer(sharedModelContainer)
//    }

    var body: some Scene {
        WindowGroup {
            if let story = loadStoryFromBundle() {
                NovelRootView(story: story)
                    .preferredColorScheme(.dark)
            } else {
                Text("Ошибка загрузки сценария")
            }
        }
    }
    
    private func loadStoryFromBundle() -> VisualNovelStory? {
        guard let url = Bundle.main.url(forResource: "oval_portrait", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(VisualNovelStory.self, from: data)
    }
}
