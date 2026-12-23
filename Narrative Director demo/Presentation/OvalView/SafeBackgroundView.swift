//
//  SafeBackgroundView.swift
//  Narrative Director demo
//
//  Created by Артем Буторин on 08.12.2026.
//

import SwiftUI

// MARK: - Безопасная загрузка изображений (без спама в консоль)
struct SafeBackgroundView: View {
    let imageName: String
    
    var body: some View {
        if UIImage(named: imageName) != nil {
            Image(imageName)
                .resizable()
                .scaledToFill()
        } else {
            // Атмосферный процедурный фон, пока не добавлены картинки в Assets
            proceduralBackground(for: imageName)
        }
    }
    
    @ViewBuilder
    private func proceduralBackground(for name: String) -> some View {
        let colors: [Color] = {
            if name.contains("fire") {
                return [Color(hex: "#2B1109"), Color(hex: "#0D0807")]
            } else if name.contains("candlelight") || name.contains("dusk") {
                return [Color(hex: "#261E14"), Color(hex: "#0A0B0E")]
            } else if name.contains("portrait") {
                return [Color(hex: "#1F1618"), Color(hex: "#08090C")]
            } else {
                return [Color(hex: "#121622"), Color(hex: "#07080B")]
            }
        }()
        
        LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom)
    }
}

struct SafeCharacterPortrait: View {
    let characterKey: String
    let emotion: String
    let accentColor: String
    
    var body: some View {
        let assetName = "\(characterKey)_\(emotion)"
        
        if UIImage(named: assetName) != nil {
            Image(assetName)
                .resizable()
                .scaledToFit()
        } else {
            // Стильный готический медальон-силуэт, пока нет спрайтов персонажей
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(Color(hex: accentColor).opacity(0.12))
                        .frame(width: 110, height: 110)
                    
                    Circle()
                        .stroke(Color(hex: accentColor).opacity(0.45), lineWidth: 1.5)
                        .frame(width: 110, height: 110)
                    
                    Image(systemName: iconForCharacter(characterKey))
                        .font(.system(size: 42, weight: .thin))
                        .foregroundStyle(Color(hex: accentColor).opacity(0.85))
                }
                
                Text(emotion.uppercased())
                    .font(.system(size: 10, design: .serif))
                    .tracking(2)
                    .foregroundStyle(Color(hex: accentColor).opacity(0.6))
            }
        }
    }
    
    private func iconForCharacter(_ key: String) -> String {
        switch key {
        case "painter": return "paintbrush.pointed"
        case "maiden":  return "sparkles"
        case "pedro":   return "flame"
        default:        return "person.fill"
        }
    }
}
