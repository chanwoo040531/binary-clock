//
//  BinaryClockWidget.swift
//  BinaryClockWidget
//
//  Created by 김찬우 on 10/3/23.
//

import WidgetKit
import SwiftUI

struct ClockEntry: TimelineEntry {
    var date: Date
}

struct ClockTimelineProvider: TimelineProvider {
    
    func placeholder(in context: Context) -> ClockEntry {
        ClockEntry(date: Date())
    }
    
    func getSnapshot(in context: Context, completion: @escaping (ClockEntry) -> Void) {
        let entry = ClockEntry(date: Date())
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<ClockEntry>) -> Void) {
        let currentDate = Date()
        guard let nextUpdateDate = Calendar.current.date(byAdding: .second, value: 60, to: currentDate) else {
            completion(Timeline(entries: [ClockEntry(date: currentDate)], policy: .atEnd))
            return
        }

        let entries = [ClockEntry(date: currentDate)]
        let timeline = Timeline(entries: entries, policy: .after(nextUpdateDate))
        completion(timeline)
    }
}

struct CircleView: View {
    var isEnabled: Bool
    var size: CGFloat
    let colorData = ColorData()

    var body: some View {
        Circle()
            .fill(isEnabled ? colorData.loadColor(option: .bit) : Color.clear)
            .overlay(Circle().stroke(Color.white, lineWidth: 2))
            .frame(width: size, height: size)
    }
}

struct BinaryClockState {
    let hourBits: [Bool]
    let minuteBits: [Bool]

    init(date: Date, calendar: Calendar = .current) {
        let components = calendar.dateComponents([.hour, .minute], from: date)
        let currentHour = components.hour ?? 0
        let normalizedHour = currentHour % 12 == 0 ? 12 : currentHour % 12
        let currentMinute = components.minute ?? 0

        hourBits = BinaryClockState.bits(for: normalizedHour, count: 4)
        minuteBits = BinaryClockState.bits(for: currentMinute, count: 6)
    }

    private static func bits(for value: Int, count: Int) -> [Bool] {
        (0..<count).reversed().map { bit in
            value & (1 << bit) > 0
        }
    }
}

struct BinaryClockWidgetEntryView : View {
    var entry: ClockTimelineProvider.Entry
    let colorData = ColorData()

    var body: some View {
        let clockState = BinaryClockState(date: entry.date)

        GeometryReader { geometry in
            let size = geometry.size.width * 0.1

            VStack(alignment: /*@START_MENU_TOKEN@*/.center/*@END_MENU_TOKEN@*/) {
                Spacer().frame(width: size)
                HStack {
                    ForEach(Array(clockState.hourBits.enumerated()), id: \.offset) { _, isEnabled in
                        CircleView(isEnabled: isEnabled, size: size)
                        Spacer()
                    }
                    Spacer().frame(width: 0)
                }.frame(width: geometry.size.width)
                Spacer().frame(height: size)
                HStack {
                    ForEach(Array(clockState.minuteBits.enumerated()), id: \.offset) { _, isEnabled in
                        CircleView(isEnabled: isEnabled, size: size)
                        Spacer()
                    }
                    Spacer().frame(width: 0)
                }.frame(width: geometry.size.width)
                Spacer().frame(width: size)
            }
        }.containerBackground(for: .widget) {
            colorData.loadColor(option: .background)
        }
    }
}

struct BinaryClockWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(
            kind: "BinaryClockWidget", 
            provider: ClockTimelineProvider()
        ) { entry in
            BinaryClockWidgetEntryView(entry: entry)
        }
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
