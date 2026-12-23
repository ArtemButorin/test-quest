//
//  NovelGameView.swift
//  Narrative Director demo
//
//  Created by Артем Буторин on 08.12.2026.
//

import SwiftUI

struct NovelGameView: View {
    @State var viewModel: NovelEngineViewModel
    let onReturnToMenu: () -> Void
    
    @State private var isJournalPresented = false
    
    var body: some View {
        ZStack {
            // 1. Фон, жёстко ограниченный размерами экрана
            backgroundLayer
            
            // 2. Портрет персонажа в верхней половине экрана
            characterPortraitLayer
            
            // 3. Интерфейс (HUD сверху, диалог/выбор в нижней-средней зоне)
            VStack(spacing: 0) {
                topHudBar
                
                Spacer()
                
                if let ending = viewModel.activeEnding {
                    endingCard(title: ending.title)
                } else if viewModel.activeStep?.type == .choice {
                    choiceOverlay
                } else {
                    dialogueBox
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 36) // Поднимаем блок выше, чтобы пальцы не закрывали текст
        }
        .contentShape(Rectangle())
        .onTapGesture {
            viewModel.advance()
        }
        .sheet(isPresented: $isJournalPresented) {
            ClueJournalView(entries: viewModel.journalEntries)
                .backgroundStyle(Color.gray)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }
    
    // MARK: - Фон сцены
    private var backgroundLayer: some View {
        GeometryReader { geo in
            ZStack {
                Color(hex: "#0D0F14")
                
                SafeBackgroundView(imageName: viewModel.currentBackground)
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .opacity(0.85)
                
                LinearGradient(
                    colors: [
                        Color.black.opacity(0.35),
                        Color.black.opacity(0.15),
                        Color.black.opacity(0.85)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        }
        .ignoresSafeArea()
    }
    
    // MARK: - Спрайт персонажа
    private var characterPortraitLayer: some View {
        VStack {
            Spacer().frame(height: 70)
            
            if let step = viewModel.activeStep,
               let char = step.char,
               char != "narrator",
               let emotion = step.emotion {
                SafeCharacterPortrait(
                    characterKey: char,
                    emotion: emotion,
                    accentColor: viewModel.currentCharacter?.color ?? "#D4C4A8"
                )
                .frame(maxHeight: 320)
                .shadow(color: .black.opacity(0.8), radius: 16, y: 8)
                .transition(.opacity)
            }
            
            Spacer()
        }
        .animation(.easeInOut(duration: 0.35), value: viewModel.activeStep?.id)
    }
    
    // MARK: - Верхняя панель (Статы + Журнал)
    private var topHudBar: some View {
        HStack(spacing: 10) {
            StatPill(
                icon: "brain.head.profile",
                value: viewModel.stats["sanity"] ?? 0,
                accentColor: Color(hex: "#7A9E9F")
            )
            
            StatPill(
                icon: "flame.fill",
                value: viewModel.stats["obsession"] ?? 0,
                accentColor: Color(hex: "#B84A39")
            )
            
            Spacer()
            
            Button {
                viewModel.hasUnreadJournal = false
                isJournalPresented = true
            } label: {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "book.closed.fill")
                        .font(.subheadline)
                        .foregroundStyle(Color(hex: "#D4C4A8"))
                        .padding(10)
                        .background(Circle().fill(Color.black.opacity(0.75)))
                        .overlay(
                            Circle().stroke(Color(hex: "#8C7A5B").opacity(0.5), lineWidth: 1)
                        )
                    
                    if viewModel.hasUnreadJournal {
                        Circle()
                            .fill(Color(hex: "#B84A39"))
                            .frame(width: 9, height: 9)
                            .offset(x: 1, y: -1)
                    }
                }
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - Блок диалога (Адаптивный, не вылезает за края)
    private var dialogueBox: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let character = viewModel.currentCharacter, !character.name.isEmpty {
                HStack(spacing: 8) {
                    Text(character.name.uppercased())
                        .font(.system(.caption, design: .serif, weight: .bold))
                        .tracking(2)
                        .foregroundStyle(Color(hex: character.color))
                    
                    if viewModel.isGeneratingAI {
                        ProgressView()
                            .scaleEffect(0.65)
                            .tint(Color(hex: character.color))
                    }
                }
            }
            
            ScrollView {
                GothicTypewriterText(
                    fullText: viewModel.displayedFullText,
                    isFinished: $viewModel.isTypingAnimationFinished
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
                .onTapGesture {
                    viewModel.advance()
                }
            }
            .frame(minHeight: 80, maxHeight: 200)
            
            HStack {
                Text("Нажмите, чтобы продолжить")
                    .font(.system(size: 11, design: .serif))
                    .foregroundStyle(Color(hex: "#8C7A5B").opacity(0.7))
                
                Spacer()
                
                Image(systemName: "chevron.down")
                    .font(.caption2)
                    .foregroundStyle(
                        Color(hex: "#D4C4A8")
                            .opacity(viewModel.isTypingAnimationFinished ? 0.9 : 0)
                    )
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "#12141B").opacity(0.92))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(Color(hex: "#D4C4A8").opacity(0.35), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.8), radius: 20, y: 8)
    }
    
    // MARK: - Блок выбора
    private var choiceOverlay: some View {
        VStack(spacing: 12) {
            if let prompt = viewModel.activeStep?.promptText {
                Text(prompt)
                    .font(.system(.subheadline, design: .serif))
                    .italic()
                    .foregroundStyle(Color(hex: "#D4C4A8"))
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 4)
            }
            
            if let options = viewModel.activeStep?.options {
                ForEach(options) { option in
                    Button {
                        viewModel.selectOption(option)
                    } label: {
                        Text(option.text)
                            .font(.system(.callout, design: .serif))
                            .foregroundStyle(Color(hex: "#F2ECE1"))
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .padding(.horizontal, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(hex: "#181A22"))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(hex: "#8C7A5B").opacity(0.55), lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(18)
        .background(RoundedRectangle(cornerRadius: 20).fill(Color.black.opacity(0.85)))
    }
    
    // MARK: - Карточка концовки
    private func endingCard(title: String) -> some View {
        VStack(spacing: 16) {
            Text("ФИНАЛ ИСТОРИИ")
                .font(.caption)
                .tracking(3)
                .foregroundStyle(Color(hex: "#8C7A5B"))
            
            Text(title)
                .font(.system(.title2, design: .serif, weight: .semibold))
                .foregroundStyle(Color(hex: "#F2ECE1"))
                .multilineTextAlignment(.center)
            
            VStack(spacing: 10) {
                Button {
                    viewModel.startNewSession()
                } label: {
                    Text("Прочесть заново")
                        .font(.system(.callout, design: .serif, weight: .medium))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(Capsule().fill(Color(hex: "#D4C4A8")))
                }
                .buttonStyle(.plain)
                
                Button {
                    viewModel.stopSession()
                    onReturnToMenu()
                } label: {
                    Text("Выйти в главное меню")
                        .font(.system(.callout, design: .serif))
                        .foregroundStyle(Color(hex: "#D4C4A8"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(Capsule().fill(Color(hex: "#1A1C24")))
                        .overlay(
                            Capsule().stroke(Color(hex: "#8C7A5B").opacity(0.5), lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
            }
            .padding(.top, 4)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 20).fill(Color(hex: "#121318").opacity(0.96)))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color(hex: "#8C7A5B"), lineWidth: 1))
    }
}
