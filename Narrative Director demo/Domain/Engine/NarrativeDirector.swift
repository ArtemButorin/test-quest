//
//  NarrativeDirector.swift
//  Narrative Director demo
//
//  Created by Артем Буторин on 07.12.2026.
//

import Foundation
import NaturalLanguage
import Observation

@Observable
final class NarrativeDirector {
    
    // Встроенная в iOS векторная модель для русского языка (0 МБ к весу приложения)
    private let embedding = NLEmbedding.sentenceEmbedding(for: .russian)
    
    private var allEvents: [StoryEvent] = []
    private var playedEventIds: Set<String> = []
    
    // Для отладки: хранит объяснение, почему ИИ выбрал последнее событие
    var lastDecisionDebugLog: String = "Ожидание запуска..."
    
    init() {
        loadEventsFromBundle()
    }
    
    /// Загрузка пула событий из events.json
    private func loadEventsFromBundle() {
        guard let url = Bundle.main.url(forResource: "events", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([StoryEvent].self, from: data) else {
            print("❌ Ошибка: Не удалось загрузить или распарсить events.json")
            return
        }
        self.allEvents = decoded
        print("✅ AI Director загрузил событий: \(allEvents.count)")
    }
    
    /// Главный метод: подбирает наиболее подходящее событие под текущий контекст
    func selectNextEvent(for context: PlayerContext) -> StoryEvent? {
        // 1. Жесткий фильтр: только подходящая локация и еще не виденные события
        let candidates = allEvents.filter { event in
            event.location == context.currentLocation && !playedEventIds.contains(event.id)
        }
        
        guard !candidates.isEmpty else {
            lastDecisionDebugLog = "Нет доступных событий для локации '\(context.currentLocation)'"
            return nil
        }
        
        // 2. Формируем единую строку текущего контекста (настроение + недавние действия)
        let memoriesText = context.recentMemories.suffix(3).joined(separator: ". ")
        let fullContextQuery = "\(context.currentMoodPrompt). \(memoriesText)"
        
        // 3. Оцениваем каждое событие с помощью семантических векторов
        var scoredEvents: [(event: StoryEvent, distance: Double)] = []
        
        for event in candidates {
            let distance = calculateSemanticDistance(between: fullContextQuery, and: event.vibeDescription)
            scoredEvents.append((event, distance))
        }
        
        // Сортируем: чем МЕНЬШЕ дистанция (от 0.0 до 2.0), тем ближе смысл
        scoredEvents.sort { $0.distance < $1.distance }
        
        // 4. Берем топ-2 самых подходящих по смыслу события и выбираем одно с небольшим весом случайности,
        // чтобы игра не была 100% рельсовой, но всегда попадала в атмосферу.
        let topCandidates = Array(scoredEvents.prefix(2))
        let chosen = topCandidates.randomElement() ?? scoredEvents[0]
        
        // Запоминаем, что событие уже сыграно
        playedEventIds.insert(chosen.event.id)
        
        // Пишем лог для твоей будущей Debug-шторки
        updateDebugLog(query: fullContextQuery, scored: scoredEvents, chosen: chosen.event)
        
        return chosen.event
    }
    
    /// Вычисление семантической близости через Apple NaturalLanguage
    private func calculateSemanticDistance(between textA: String, and textB: String) -> Double {
        guard let embedding = embedding else {
            // Fallback (запасной вариант для симулятора, если языковой пакет не докачан)
            return Double.random(in: 0.5...1.0)
        }
        
        let distance = embedding.distance(between: textA.lowercased(), and: textB.lowercased())
        // Если модель не смогла посчитать вектор (например, пустая строка), возвращаем максимум
        return distance.isNaN ? 2.0 : distance
    }
    
    /// Сброс прогресса для новой игры
    func resetHistory() {
        playedEventIds.removeAll()
    }
    
    private func updateDebugLog(query: String, scored: [(event: StoryEvent, distance: Double)], chosen: StoryEvent) {
        var log = "🧠 Контекст: \"\(query)\"\n"
        log += "🎯 Выбрано: [\(chosen.id)]\n"
        log += "📊 Рейтинг кандидатов (меньше = ближе):\n"
        for item in scored {
            let scoreStr = String(format: "%.3f", item.distance)
            log += " • \(item.event.id): \(scoreStr)\n"
        }
        self.lastDecisionDebugLog = log
    }
}

