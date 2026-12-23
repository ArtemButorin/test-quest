//
//  NovelLiveActivity.swift
//  Narrative Director demo
//
//  Created by Артем Буторин on 08.12.2026.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct NovelActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var sanity: Int
        var obsession: Int
        var chapterTitle: String
    }
    
    var storyTitle: String
}
