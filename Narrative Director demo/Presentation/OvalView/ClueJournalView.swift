//
//  ClueJournalView.swift
//  Narrative Director demo
//
//  Created by Артем Буторин on 08.12.2026.
//

import SwiftUI

// MARK: - Журнал улик и ключевых решений
struct ClueJournalView: View {
    let entries: [JournalEntry]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "#0C0D12").ignoresSafeArea()
                
                if entries.isEmpty {
                    Text("Записи пока отсутствуют...")
                        .font(.system(.body, design: .serif))
                        .italic()
                        .foregroundStyle(Color(hex: "#8C7A5B"))
                } else {
                    ScrollView {
                        LazyVStack(spacing: 14) {
                            ForEach(entries) { entry in
                                journalCard(entry)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Записи и улики")
            .navigationBarTitleDisplayMode(.inline)
        }
        .preferredColorScheme(.dark)
    }
    
    private func journalCard(_ entry: JournalEntry) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: entry.kind == .clue ? "magnifyingglass" : "arrow.triangle.branch")
                    .font(.caption)
                    .foregroundStyle(Color(hex: "#D4C4A8"))
                
                Text(entry.title.uppercased())
                    .font(.system(.caption2, design: .serif, weight: .bold))
                    .tracking(1.5)
                    .foregroundStyle(Color(hex: "#8C7A5B"))
                
                Spacer()
                
                if let s = entry.sanityDelta, s != 0 {
                    Text("Рассудок \(s > 0 ? "+\(s)" : "\(s)")")
                        .font(.caption2)
                        .foregroundStyle(Color(hex: "#7A9E9F"))
                }
            }
            
            Text(entry.description)
                .font(.system(.subheadline, design: .serif))
                .foregroundStyle(Color(hex: "#E6E1D6"))
                .lineSpacing(4)
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color(hex: "#151720")))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(hex: "#8C7A5B").opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Анимация текста (Typewriter)
struct GothicTypewriterText: View {
    let fullText: String
    @Binding var isFinished: Bool
    
    @State private var visibleCharacterCount: Int = 0
    @State private var timerTask: Task<Void, Never>?
    
    var body: some View {
        Text(attributedString)
            .font(.system(.body, design: .serif))
            .lineSpacing(6)
            .onChange(of: fullText) { _, newValue in
                if isFinished {
                    // Если игрок уже скипнул анимацию (например, до прихода ответа от AI) — показываем сразу
                    timerTask?.cancel()
                    visibleCharacterCount = newValue.count
                } else {
                    startTyping(text: newValue)
                }
            }
            .onChange(of: isFinished) { _, finished in
                if finished {
                    timerTask?.cancel()
                    visibleCharacterCount = fullText.count
                }
            }
            .onAppear {
                if isFinished {
                    visibleCharacterCount = fullText.count
                } else {
                    startTyping(text: fullText)
                }
            }
            .onDisappear {
                timerTask?.cancel()
            }
    }
    
    private var attributedString: AttributedString {
        var result = AttributedString(fullText)
        result.foregroundColor = Color(hex: "#E6E1D6")
        
        let safeCount = min(visibleCharacterCount, fullText.count)
        if safeCount < fullText.count {
            let startIndex = result.index(
                result.startIndex,
                offsetByCharacters: safeCount
            )
            result[startIndex..<result.endIndex].foregroundColor = .clear
        }
        return result
    }
    
    private func startTyping(text: String) {
        timerTask?.cancel()
        visibleCharacterCount = 0
        
        guard !text.isEmpty else {
            isFinished = true
            return
        }
        
        timerTask = Task { @MainActor in
            for i in 1...text.count {
                if Task.isCancelled { return }
                try? await Task.sleep(for: .milliseconds(22))
                if Task.isCancelled { return }
                visibleCharacterCount = i
            }
            isFinished = true
        }
    }
}

// MARK: - Компоненты и расширения
struct StatPill: View {
    let icon: String
    let value: Int
    let accentColor: Color
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(accentColor)
            Text("\(value)")
                .font(.system(.caption, design: .serif, weight: .bold))
                .foregroundStyle(Color(hex: "#E6E1D6"))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(Capsule().fill(Color.black.opacity(0.68)))
        .overlay(Capsule().stroke(accentColor.opacity(0.45), lineWidth: 1))
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8) & 0xFF) / 255
        let b = Double(int & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
