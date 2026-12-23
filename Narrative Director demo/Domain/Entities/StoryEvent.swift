//
//  StoryEvent.swift
//  Narrative Director demo
//
//  Created by Артем Буторин on 07.12.2026.
//

struct StoryEvent: Codable, Identifiable {
    let id: String
    let location: String
    let vibeDescription: String
    let characterId: String
    let emotion: String
    let dialogue: String
    let choices: [DialogueChoice]
}
