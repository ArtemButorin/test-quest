//
//  NovelEngine.swift
//  Narrative Director demo
//
//  Created by Артем Буторин on 08.12.2026.
//

import SwiftUI
import Observation

@MainActor
@Observable
final class NovelEngineViewModel {
    let story: VisualNovelStory
    private let aiService: AIStorytellerServiceProtocol
    
    // Навигация и статы
    var currentSceneId: String
    var currentStepIndex: Int = 0
    var stats: [String: Int]
    
    // Состояние UI
    var currentBackground: String = ""
    var currentBGM: String = ""
    var activeStep: SceneStep?
    var displayedFullText: String = ""
    var isGeneratingAI: Bool = false
    var isTypingAnimationFinished: Bool = false
    var activeEnding: (id: String, title: String)?
    
    // Журнал улик и решений
    var journalEntries: [JournalEntry] = []
    var hasUnreadJournal: Bool = false
    
    init(
        story: VisualNovelStory,
        aiService: AIStorytellerServiceProtocol = AppleAIStorytellerService()
    ) {
        self.story = story
        self.aiService = aiService
        self.currentSceneId = story.meta.startScene
        self.stats = story.initialStats
        
        startNewSession()
    }
    
    var currentCharacter: CharacterInfo? {
        guard let charKey = activeStep?.char else { return nil }
        return story.characters[charKey]
    }
    
    // MARK: - Session Lifecycle
    func startNewSession() {
        stats = story.initialStats
        activeEnding = nil
        journalEntries = []
        hasUnreadJournal = false
        
        NovelLiveActivityManager.shared.start(
            storyTitle: story.meta.title,
            sanity: stats["sanity"] ?? 75,
            obsession: stats["obsession"] ?? 20
        )
        
        loadScene(id: story.meta.startScene)
    }
    
    func stopSession() {
        NovelLiveActivityManager.shared.end()
    }
    
    // MARK: - Navigation
    func loadScene(id: String) {
        guard let scene = story.scenes[id] else { return }
        currentSceneId = id
        currentStepIndex = 0
        currentBackground = scene.bg
        
        if currentBGM != scene.bgm {
            currentBGM = scene.bgm
            // AudioManager.shared.playBGM(scene.bgm)
        }
        
        syncLiveActivity()
        processCurrentStep()
    }
    
    func advance() {
        if !isTypingAnimationFinished {
            isTypingAnimationFinished = true
            return
        }
        
        guard let step = activeStep, step.type == .dialogue else { return }
        currentStepIndex += 1
        processCurrentStep()
    }
    
    func selectOption(_ option: ChoiceOption) {
        let sanityChange = option.statsDelta?["sanity"]
        let obsessionChange = option.statsDelta?["obsession"]
        
        if let deltas = option.statsDelta {
            for (key, delta) in deltas {
                let newValue = (stats[key] ?? 0) + delta
                stats[key] = max(0, min(100, newValue))
            }
        }
        
        // Записываем выбор игрока в журнал
        let entry = JournalEntry(
            kind: .decision,
            title: "Принятое решение",
            description: option.text,
            sanityDelta: sanityChange,
            obsessionDelta: obsessionChange
        )
        addJournalEntry(entry)
        syncLiveActivity()
        
        loadScene(id: option.nextScene)
    }
    
    // MARK: - Step Processor
    private func processCurrentStep() {
        guard let scene = story.scenes[currentSceneId],
              currentStepIndex < scene.steps.count else { return }
        
        let step = scene.steps[currentStepIndex]
        activeStep = step
        checkAutomaticClues(for: step)
        
        switch step.type {
        case .sfx:
            currentStepIndex += 1
            processCurrentStep()
            
        case .bgChange:
            if let newBg = step.bg {
                withAnimation(.easeInOut(duration: 1.0)) {
                    currentBackground = newBg
                }
            }
            currentStepIndex += 1
            processCurrentStep()
            
        case .jump:
            if let next = step.nextScene {
                loadScene(id: next)
            }
            
        case .conditionBranch:
            let target = evaluateCondition(step.condition) ? step.trueNext : step.falseNext
            if let target {
                loadScene(id: target)
            }
            
        case .dialogue:
            prepareDialogueText(for: step)
            
        case .choice:
            isTypingAnimationFinished = true
            
        case .end:
            activeEnding = (step.endingId ?? "UNKNOWN", step.title ?? "Финал")
            NovelLiveActivityManager.shared.end()
        }
    }
    
    private func prepareDialogueText(for step: SceneStep) {
        let baseText = step.text ?? ""
        isTypingAnimationFinished = false
        
        if let flavor = step.aiFlavor, flavor.enabled, let prompt = flavor.prompt {
            isGeneratingAI = true
            displayedFullText = baseText
            
            Task {
                let generated = await aiService.generateFlavorText(
                    promptTemplate: prompt,
                    stats: stats
                )
                if let generated, !generated.isEmpty {
                    self.displayedFullText = "\(baseText) \(generated)"
                }
                self.isGeneratingAI = false
            }
        } else {
            displayedFullText = baseText
        }
    }
    
    // Автоматический сбор улик по ID шагов из вашего JSON
    private func checkAutomaticClues(for step: SceneStep) {
        let knownClues: [String: (title: String, desc: String)] = [
            "s1_5": (
                "Каталог картин замка",
                "Небольшая книга, найденная на подушке. Содержит историю и описание всех полотен в покоях."
            ),
            "s1_disc_4": (
                "Овальный портрет в нише",
                "Погрудный портрет молодой девушки в филигранной раме. Пугает абсолютным правдоподобием жизни."
            ),
            "s2_2": (
                "Запись о Художнике",
                "Муж девушки был одержим искусством и не замечал, как работа в темной башне вытягивает из нее жизнь."
            )
        ]
        
        if let clue = knownClues[step.id] {
            let entry = JournalEntry(
                kind: .clue,
                title: clue.title,
                description: clue.desc,
                sanityDelta: nil,
                obsessionDelta: nil
            )
            addJournalEntry(entry)
        }
    }
    
    private func addJournalEntry(_ entry: JournalEntry) {
        guard !journalEntries.contains(where: { $0.description == entry.description }) else { return }
        journalEntries.insert(entry, at: 0)
        hasUnreadJournal = true
    }
    
    private func syncLiveActivity() {
        let chapterName: String
        if currentSceneId.starts(with: "act1") {
            chapterName = "Акт I: Замок в Апеннинах"
        } else if currentSceneId.starts(with: "act2") {
            chapterName = "Акт II: Высокая башня"
        } else {
            chapterName = "Эпилог"
        }
        
        NovelLiveActivityManager.shared.update(
            sanity: stats["sanity"] ?? 0,
            obsession: stats["obsession"] ?? 0,
            chapterTitle: chapterName
        )
    }
    
    private func evaluateCondition(_ condition: String?) -> Bool {
        guard let condition else { return false }
        let parts = condition.split(separator: " ").map(String.init)
        guard parts.count == 3,
              let statValue = stats[parts[0]],
              let threshold = Int(parts[2]) else { return false }
        
        switch parts[1] {
        case "<=": return statValue <= threshold
        case "<":  return statValue < threshold
        case ">=": return statValue >= threshold
        case ">":  return statValue > threshold
        case "==": return statValue == threshold
        default:   return false
        }
    }
}
