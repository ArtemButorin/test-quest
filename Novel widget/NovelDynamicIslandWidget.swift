//
//  NovelDynamicIslandWidget.swift
//  Narrative Director demo
//
//  Created by Артем Буторин on 08.12.2026.
//

import WidgetKit
import SwiftUI
import ActivityKit

struct NovelDynamicIslandWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: NovelActivityAttributes.self) { context in
            // Вид на экране блокировки
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(context.attributes.storyTitle.uppercased())
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text(context.state.chapterTitle)
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                }
                Spacer()
                HStack(spacing: 12) {
                    Label("\(context.state.sanity)", systemImage: "brain.head.profile")
                        .foregroundStyle(Color(red: 0.48, green: 0.62, blue: 0.62))
                    Label("\(context.state.obsession)", systemImage: "flame.fill")
                        .foregroundStyle(Color(red: 0.72, green: 0.29, blue: 0.22))
                }
                .font(.caption.bold())
            }
            .padding()
            .background(Color.black)
        } dynamicIsland: { context in
            DynamicIsland {
                // Развернутый Остров при долгом нажатии
                DynamicIslandExpandedRegion(.leading) {
                    VStack(alignment: .leading) {
                        Text("РАССУДОК")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(.secondary)
                        Label("\(context.state.sanity)%", systemImage: "brain.head.profile")
                            .font(.headline)
                            .foregroundStyle(Color(red: 0.48, green: 0.62, blue: 0.62))
                    }
                    .padding(.leading, 8)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing) {
                        Text("ОДЕРЖИМОСТЬ")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(.secondary)
                        Label("\(context.state.obsession)%", systemImage: "flame.fill")
                            .font(.headline)
                            .foregroundStyle(Color(red: 0.72, green: 0.29, blue: 0.22))
                    }
                    .padding(.trailing, 8)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text(context.state.chapterTitle)
                        .font(.caption)
                        .foregroundStyle(.gray)
                }
            } compactLeading: {
                // Слева от камеры: Рассудок
                HStack(spacing: 4) {
                    Image(systemName: "brain.head.profile")
                        .foregroundStyle(Color(red: 0.48, green: 0.62, blue: 0.62))
                    Text("\(context.state.sanity)")
                        .font(.caption2.bold())
                }
            } compactTrailing: {
                // Справа от камеры: Одержимость
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(Color(red: 0.72, green: 0.29, blue: 0.22))
                    Text("\(context.state.obsession)")
                        .font(.caption2.bold())
                }
            } minimal: {
                Image(systemName: "eye.fill")
                    .foregroundStyle(Color(red: 0.72, green: 0.29, blue: 0.22))
            }
        }
    }
}
