//
//  NovelLiveActivityManager.swift
//  Narrative Director demo
//
//  Created by Артем Буторин on 08.12.2026.
//

import Foundation
import ActivityKit

@MainActor
final class NovelLiveActivityManager {
    static let shared = NovelLiveActivityManager()
    private var currentActivity: Activity<NovelActivityAttributes>?
    
    func start(storyTitle: String, sanity: Int, obsession: Int) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        
        let attributes = NovelActivityAttributes(storyTitle: storyTitle)
        let state = NovelActivityAttributes.ContentState(
            sanity: sanity,
            obsession: obsession,
            chapterTitle: "Замок в Апеннинах"
        )
        
        do {
            currentActivity = try Activity.request(
                attributes: attributes,
                content: .init(state: state, staleDate: nil)
            )
        } catch {
            print("Live Activity start error: \(error)")
        }
    }
    
    func update(sanity: Int, obsession: Int, chapterTitle: String) {
        guard let activity = currentActivity else { return }
        let updatedState = NovelActivityAttributes.ContentState(
            sanity: sanity,
            obsession: obsession,
            chapterTitle: chapterTitle
        )
        Task {
            await activity.update(.init(state: updatedState, staleDate: nil))
        }
    }
    
    func end() {
        guard let activity = currentActivity else { return }
        Task {
            await activity.end(nil, dismissalPolicy: .immediate)
            currentActivity = nil
        }
    }
}

