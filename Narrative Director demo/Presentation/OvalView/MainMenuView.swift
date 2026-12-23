//
//  MainMenuView.swift
//  Narrative Director demo
//
//  Created by Артем Буторин on 08.12.2026.
//

import SwiftUI

struct NovelRootView: View {
    let story: VisualNovelStory
    @State private var isPlaying = false
    
    var body: some View {
        ZStack {
            if isPlaying {
                NovelGameView(
                    viewModel: NovelEngineViewModel(story: story),
                    onReturnToMenu: {
                        withAnimation(.easeInOut(duration: 0.6)) {
                            isPlaying = false
                        }
                    }
                )
                .transition(.opacity)
            } else {
                MainMenuView(
                    title: story.meta.title,
                    author: story.meta.originalAuthor,
                    onStartGame: {
                        withAnimation(.easeInOut(duration: 0.6)) {
                            isPlaying = true
                        }
                    }
                )
                .transition(.opacity)
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct MainMenuView: View {
    let title: String
    let author: String
    let onStartGame: () -> Void
    
    @State private var pulseOpacity: Double = 0.4
    
    var body: some View {
        ZStack {
            Color(hex: "#07080A").ignoresSafeArea()
            
            SafeBackgroundView(imageName: "portrait_alcove_closeup")
                .opacity(0.28)
                .blur(radius: 2)
                .ignoresSafeArea()
            
            RadialGradient(
                colors: [.clear, Color.black.opacity(0.95)],
                center: .center,
                startRadius: 60,
                endRadius: 420
            )
            .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Spacer()
                
                Text(author.uppercased())
                    .font(.system(.caption, design: .serif))
                    .tracking(4)
                    .foregroundStyle(Color(hex: "#8C7A5B"))
                
                Text(title)
                    .font(.system(size: 38, weight: .bold, design: .serif))
                    .foregroundStyle(Color(hex: "#F2ECE1"))
                    .multilineTextAlignment(.center)
                    .shadow(color: .black, radius: 12, y: 4)
                
                Rectangle()
                    .fill(Color(hex: "#8C7A5B").opacity(0.4))
                    .frame(width: 80, height: 1)
                    .padding(.vertical, 8)
                
                Spacer()
                
                Button(action: onStartGame) {
                    Text("НАЧАТЬ ИГРУ")
                        .font(.system(.callout, design: .serif, weight: .semibold))
                        .tracking(3)
                        .foregroundStyle(Color(hex: "#F2ECE1"))
                        .padding(.horizontal, 40)
                        .padding(.vertical, 16)
                        .background(Capsule().fill(Color(hex: "#14161D")))
                        .overlay(
                            Capsule().stroke(
                                Color(hex: "#D4C4A8").opacity(pulseOpacity),
                                lineWidth: 1
                            )
                        )
                }
                .buttonStyle(.plain)
                .padding(.bottom, 60)
            }
            .padding(.horizontal, 32)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                pulseOpacity = 0.85
            }
        }
    }
}
