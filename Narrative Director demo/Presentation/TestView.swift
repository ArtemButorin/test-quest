//
//  TestView.swift
//  Narrative Director demo
//
//  Created by Артем Буторин on 07.12.2026.
//

import SwiftUI

struct TestView: View {
    @State private var director = NarrativeDirector()
    @State private var currentEvent: StoryEvent?
    
    // Состояние мира
    @State private var location = "elevator"
    @State private var currentMood = "Начало поездки, легкая настороженность и ожидание"
    @State private var memories: [String] = []
    
    // UI состояния
    @State private var displayedText = ""
    @State private var showDebugSheet = false
    @State private var typingTask: Task<Void, Never>?
    
    var body: some View {
        ZStack {
            // Атмосферный фон в зависимости от локации
            backgroundGradient
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                // Верхняя панель: Локация + Кнопка "Мозги ИИ"
                headerBar
                
                // Визуальная сцена (Спрайт персонажа + Диалоговое окно)
                if let event = currentEvent {
                    sceneView(event: event)
                } else {
                    emptyStateView
                }
                
                Spacer()
                
                // Живая полоска памяти ИИ (что режиссер помнит о твоих поступках)
                memoryStrip
            }
            .padding()
        }
        .sheet(isPresented: $showDebugSheet) {
            debugOverlayView
        }
        .onAppear {
            startNewStory()
        }
    }
    
    // MARK: - Компоненты интерфейса
    
    private var backgroundGradient: some View {
        LinearGradient(
            colors: location == "elevator"
                ? [Color(red: 0.12, green: 0.14, blue: 0.22), Color(red: 0.05, green: 0.06, blue: 0.1)]
                : [Color(red: 0.05, green: 0.15, blue: 0.20), Color(red: 0.02, green: 0.04, blue: 0.08)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    private var headerBar: some View {
        HStack {
            Picker("Локация", selection: $location) {
                Text("🛗 Лифт").tag("elevator")
                Text("🌧 Улица").tag("street_night")
            }
            .pickerStyle(.segmented)
            .frame(width: 190)
            .onChange(of: location) { _, _ in
                triggerNextScene()
            }
            
            Spacer()
            
            // Кнопка открытия рентгена ИИ
            Button {
                showDebugSheet = true
            } label: {
                Label("AI X-Ray", systemImage: "brain.head.profile")
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.green.opacity(0.2))
                    .foregroundColor(.green)
                    .clipShape(Capsule())
            }
            
            Button {
                startNewStory()
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .padding(8)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }
        }
    }
    
    private func sceneView(event: StoryEvent) -> some View {
        VStack(spacing: 16) {
            // Имитация фото-спрайта персонажа
            ZStack {
                Circle()
                    .fill(.ultraThinMaterial)
                    .frame(width: 130, height: 130)
                    .shadow(color: .black.opacity(0.4), radius: 15)
                
                Text(event.emotion)
                    .font(.system(size: 70))
                    .id(event.id)
                    .transition(.scale.combined(with: .opacity))
            }
            .padding(.top, 10)
            
            // Плашка текущего вайба, который вычислил ИИ
            Text("Вайб: \(currentMood)")
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.6))
                .lineLimit(1)
            
            // Диалоговое окно новеллы
            VStack(alignment: .leading, spacing: 10) {
                Text(event.characterId.uppercased())
                    .font(.caption.bold())
                    .foregroundColor(.cyan)
                
                Text(displayedText)
                    .font(.body)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, minHeight: 75, alignment: .topLeading)
            }
            .padding()
            .background(.ultraThinMaterial)
            .cornerRadius(16)
            
            // Кнопки выбора игрока
            VStack(spacing: 10) {
                ForEach(event.choices) { choice in
                    Button {
                        handleChoice(choice)
                    } label: {
                        HStack {
                            Text(choice.text)
                                .font(.subheadline.weight(.medium))
                                .multilineTextAlignment(.leading)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .opacity(0.6)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.white.opacity(0.12))
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                }
            }
        }
        .animation(.spring(response: 0.4), value: event.id)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 12) {
            Text("События в этой локации закончились")
                .foregroundColor(.white.opacity(0.7))
            Button("Переключиться на другую локацию или начать заново") {
                startNewStory()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(.top, 80)
    }
    
    private var memoryStrip: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("ПАМЯТЬ МИРА (\(memories.count)):")
                .font(.caption2.bold())
                .foregroundColor(.white.opacity(0.5))
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    if memories.isEmpty {
                        Text("Пока нет значимых поступков...")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.4))
                    } else {
                        ForEach(memories, id: \.self) { mem in
                            Text(mem)
                                .font(.caption2)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Color.cyan.opacity(0.2))
                                .foregroundColor(.cyan)
                                .clipShape(Capsule())
                        }
                    }
                }
            }
        }
    }
    
    private var debugOverlayView: some View {
        NavigationStack {
            ScrollView {
                Text(director.lastDecisionDebugLog)
                    .font(.system(.caption, design: .monospaced))
                    .foregroundColor(.green)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
            }
            .background(Color.black)
            .navigationTitle("🧠 AI Director X-Ray")
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.medium, .large])
    }
    
    // MARK: - Игровая логика
    
    private func startNewStory() {
        director.resetHistory()
        memories.removeAll()
        location = "elevator"
        currentMood = "Начало поездки, легкая настороженность и ожидание"
        triggerNextScene()
    }
    
    private func handleChoice(_ choice: DialogueChoice) {
        // 1. Обновляем настроение и записываем поступок в память мира
        currentMood = choice.moodImpact
        memories.append(choice.memoryAdded)
        
        // 2. Просим AI Director подобрать следующую сцену под новое состояние
        triggerNextScene()
    }
    
    private func triggerNextScene() {
        let context = PlayerContext(
            currentLocation: location,
            recentMemories: memories,
            currentMoodPrompt: currentMood
        )
        
        currentEvent = director.selectNextEvent(for: context)
        
        if let text = currentEvent?.dialogue {
            animateText(text)
        }
    }
    
    private func animateText(_ fullText: String) {
        typingTask?.cancel()
        displayedText = ""
        typingTask = Task {
            for char in fullText {
                if Task.isCancelled { return }
                displayedText.append(char)
                try? await Task.sleep(nanoseconds: 20_000_000) // Скорость печати
            }
        }
    }
}
