//
//  AIStorytellerService.swift
//  Narrative Director demo
//
//  Created by Артем Буторин on 08.12.2026.
//

import Foundation
import FoundationModels

protocol AIStorytellerServiceProtocol {
    func generateFlavorText(promptTemplate: String, stats: [String: Int]) async -> String?
}

final class AppleAIStorytellerService: AIStorytellerServiceProtocol {
    
    func generateFlavorText(promptTemplate: String, stats: [String: Int]) async -> String? {
        var finalPrompt = promptTemplate
        for (key, value) in stats {
            finalPrompt = finalPrompt.replacingOccurrences(of: "{\(key)}", with: "\(value)")
        }
        
        // Проверяем доступность модели (в симуляторе вернёт false и не будет спамить ошибками)
        #if targetEnvironment(simulator)
        return fallbackFlavor(for: finalPrompt, stats: stats)
        #else
        guard case .available = SystemLanguageModel.default.availability else {
            return fallbackFlavor(for: finalPrompt, stats: stats)
        }
        
        do {
            let session = LanguageModelSession(
                instructions: """
                Ты — классический писатель XIX века. Напиши одно короткое, поэтичное \
                и загадочное предложение на русском языке, передающее атмосферу старинного замка. \
                Избегай слов о насилии. Без кавычек.
                """
            )
            let response = try await session.respond(to: finalPrompt)
            let text = response.content.trimmingCharacters(in: .whitespacesAndNewlines)
            return text.isEmpty ? fallbackFlavor(for: finalPrompt, stats: stats) : text
        } catch {
            // Если сработал цензор Apple или модель занята — бесшовно берём литературную вставку
            return fallbackFlavor(for: finalPrompt, stats: stats)
        }
        #endif
    }
    
    private func fallbackFlavor(for prompt: String, stats: [String: Int]) -> String {
        let sanity = stats["sanity"] ?? 75
        if sanity < 40 {
            return "Тени на стенах словно сгустились, повторяя очертания чьего-то безмолвного силуэта."
        } else if prompt.contains("портрет") || prompt.contains("взгляд") {
            return "В мерцании свечей казалось, что эти глаза хранят тайну, неподвластную времени."
        } else {
            return "Тяжёлые гобелены едва заметно колыхались от холодного ночного сквозняка."
        }
    }
}
