//
//  DialogueChoice.swift
//  Narrative Director demo
//
//  Created by Артем Буторин on 07.12.2026.
//

struct DialogueChoice: Codable, Identifiable {
    var id: String { text }
    let text: String
    let moodImpact: String
    let memoryAdded: String
}
