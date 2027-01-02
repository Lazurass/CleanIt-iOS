//
//  CleanItWidgets.swift
//  CleanIt widget extension: renders the cleaning Live Activity on the
//  Lock Screen and in the Dynamic Island. Built by build.sh into
//  PlugIns/CleanItWidgets.appex (iOS 16.2+). The attributes type must stay
//  identical to the one in WQShortcuts.swift, which starts/updates it.
//
//  GPL-3.0-or-later.
//

import ActivityKit
import SwiftUI
import WidgetKit

struct CleanItActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var progress: Double
        var detail: String
    }
    var title: String
}

private let cleanItBlue = Color(red: 0.04, green: 0.42, blue: 1.0)

@main
struct CleanItWidgets: WidgetBundle {
    var body: some Widget {
        CleanItLiveActivity()
    }
}

struct CleanItLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: CleanItActivityAttributes.self) { context in
            HStack(spacing: 12) {
                Image(systemName: "trash.fill")
                    .font(.title2)
                    .foregroundStyle(cleanItBlue)
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(context.attributes.title)
                            .font(.subheadline.weight(.semibold))
                            .lineLimit(1)
                        Spacer(minLength: 8)
                        Text("\(Int(context.state.progress * 100))%")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(cleanItBlue)
                    }
                    ProgressView(value: context.state.progress)
                        .tint(cleanItBlue)
                    Text(context.state.detail)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .padding(14)
            .activityBackgroundTint(Color.black.opacity(0.85))
            .activitySystemActionForegroundColor(cleanItBlue)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "trash.fill")
                        .font(.title3)
                        .foregroundStyle(cleanItBlue)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("\(Int(context.state.progress * 100))%")
                        .font(.headline)
                        .foregroundStyle(cleanItBlue)
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(context.attributes.title)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 4) {
                        ProgressView(value: context.state.progress)
                            .tint(cleanItBlue)
                        Text(context.state.detail)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
            } compactLeading: {
                Image(systemName: "trash.fill")
                    .foregroundStyle(cleanItBlue)
            } compactTrailing: {
                Text("\(Int(context.state.progress * 100))%")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(cleanItBlue)
            } minimal: {
                Image(systemName: "trash.fill")
                    .foregroundStyle(cleanItBlue)
            }
            .keylineTint(cleanItBlue)
        }
    }
}
