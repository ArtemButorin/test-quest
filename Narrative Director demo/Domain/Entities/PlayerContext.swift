//
//  PlayerContext.swift
//  Narrative Director demo
//
//  Created by Артем Буторин on 07.12.2026.
//

/// Текущее состояние мира и психологический контекст игрока
struct PlayerContext {
    var currentLocation: String
    var recentMemories: [String] // Короткие факты: "игрок соврал", "игрок помог"
    var currentMoodPrompt: String // Текущий эмоциональный фон сцены
}
