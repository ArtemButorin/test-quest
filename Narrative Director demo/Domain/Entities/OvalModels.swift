//
//  OvalModels.swift
//  Narrative Director demo
//
//  Created by Артем Буторин on 08.12.2026.
//

import Foundation

// MARK: - Root Story Model
struct VisualNovelStory: Codable {
    let meta: StoryMeta
    let initialStats: [String: Int]
    let characters: [String: CharacterInfo]
    let scenes: [String: StoryScene]

    enum CodingKeys: String, CodingKey {
        case meta, characters, scenes
        case initialStats = "initial_stats"
    }
}

struct StoryMeta: Codable {
    let title: String
    let originalAuthor: String
    let version: String
    let startScene: String
    let assets: StoryAssets

    enum CodingKeys: String, CodingKey {
        case title, version, assets
        case originalAuthor = "original_author"
        case startScene = "start_scene"
    }
}

struct StoryAssets: Codable {
    let backgrounds: [String]
    let bgm: [String]
    let sfx: [String]
}

struct CharacterInfo: Codable {
    let name: String
    let color: String
    let emotions: [String]
}

struct StoryScene: Codable {
    let bg: String
    let bgm: String
    let steps: [SceneStep]
}

// MARK: - Steps & Choices
struct AIFlavor: Codable {
    let enabled: Bool
    let prompt: String?
}

struct ChoiceOption: Codable, Identifiable {
    var id: String { text }
    let text: String
    let statsDelta: [String: Int]?
    let nextScene: String

    enum CodingKeys: String, CodingKey {
        case text
        case statsDelta = "stats_delta"
        case nextScene = "next_scene"
    }
}

enum StepType: String, Codable {
    case dialogue, sfx, choice, jump
    case bgChange = "bg_change"
    case conditionBranch = "condition_branch"
    case end
}

struct SceneStep: Codable, Identifiable {
    let id: String
    let type: StepType
    let char: String?
    let emotion: String?
    let text: String?
    let aiFlavor: AIFlavor?
    let sound: String?
    let bg: String?
    let promptText: String?
    let options: [ChoiceOption]?
    let nextScene: String?
    let condition: String?
    let trueNext: String?
    let falseNext: String?
    let endingId: String?
    let title: String?
    let clueTitle: String?

    enum CodingKeys: String, CodingKey {
        case id, type, char, emotion, text, sound, bg, options, condition, title
        case aiFlavor = "ai_flavor"
        case promptText = "prompt_text"
        case nextScene = "next_scene"
        case trueNext = "true_next"
        case falseNext = "false_next"
        case endingId = "ending_id"
        case clueTitle = "clue_title"
    }
}

// MARK: - Journal & Clues
struct JournalEntry: Identifiable, Equatable {
    enum EntryKind {
        case clue
        case decision
    }
    
    let id = UUID()
    let kind: EntryKind
    let title: String
    let description: String
    let sanityDelta: Int?
    let obsessionDelta: Int?
}
