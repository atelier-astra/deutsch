import SwiftUI

/// A quiet starting point built entirely from the learner's saved activity.
struct TodayView: View {
    let content: GuideContent
    let palette: StudioPalette
    let openCourse: (String?) -> Void
    let openPractice: () -> Void
    let openReview: () -> Void
    @EnvironmentObject private var store: StudyStore
    @Environment(\.scenePhase) private var scenePhase
    @State private var now = Date()

    private var lessons: [GuideLesson] { content.course.flatMap(\.lessons) }
    private var last: GuideLesson? { lessons.first { $0.id == store.state.lastLesson } }
    private var due: Int { store.state.reviewItems.values.filter { $0.dueAt <= now }.count }
    private var completed: Int { store.state.completed.intersection(Set(lessons.map(\.id))).count }
    private var saved: Int { store.state.reviewItems.values.filter { $0.kind == .phrase }.count }
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            StudyHeader(eyebrow: "Your study desk · \(store.state.level)", title: "Today.", subtitle: "A little practice, at your own pace.", palette: palette)
                .padding(.horizontal, 28).padding(.top, 26).padding(.bottom, 12)
            StudyRule(palette: palette)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 22) {
                    TodayIndex(items: [("COURSE", "\(completed) / \(lessons.count) complete"), ("TO REVIEW", "\(due) ready"), ("SAVED", "\(saved) phrases")], palette: palette)
                    VStack(alignment: .leading, spacing: 0) {
                        TodaySectionTitle("PICK UP WHERE YOU LEFT OFF", palette: palette)
                        TodayActionRow(symbol: "book.closed", title: last?.title ?? "Choose your first lesson", detail: last?.desc ?? "Start with an A1 or A2 lesson in the course.", actionTitle: last == nil ? "Open course" : "Continue", palette: palette) { openCourse(last?.id) }
                        TodayActionRow(symbol: "text.book.closed", title: "Your review", detail: due == 0 ? "Save phrases or revisit questions to build a personal review." : "\(due) \(due == 1 ? "item is" : "items are") ready whenever you are.", actionTitle: "Open review", palette: palette, action: openReview)
                        TodayActionRow(symbol: "checkmark.circle", title: "A little practice", detail: "Ten short exercises from your \(store.state.level) course.", actionTitle: "Practise", palette: palette, action: openPractice)
                    }
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "sparkle").foregroundStyle(palette.amber)
                        Text("Every small step counts. Your progress stays on this Mac.")
                            .font(.system(size: 12.5, design: .serif)).italic().foregroundStyle(palette.inkSecondary)
                    }.padding(.top, 2)
                }.padding(28).frame(maxWidth: .infinity, alignment: .leading)
            }
        }.foregroundStyle(palette.inkPrimary)
            .onAppear { now = Date() }
            .onChange(of: scenePhase) { _, phase in if phase == .active { now = Date() } }
    }
}

private struct TodayIndex: View {
    let items: [(String, String)]
    let palette: StudioPalette
    var body: some View {
        HStack(spacing: 0) {
            ForEach(items.indices, id: \.self) { index in
                if index > 0 { Rectangle().fill(palette.hairline).frame(width: 0.75) }
                VStack(alignment: .leading, spacing: 4) {
                    StudyEyebrow(text: items[index].0, palette: palette)
                    Text(items[index].1).font(.system(size: 12, weight: .medium, design: .monospaced)).monospacedDigit()
                }.frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 13).padding(.vertical, 10)
            }
        }.fixedSize(horizontal: false, vertical: true)
            .background(palette.surfaceSubtle, in: RoundedRectangle(cornerRadius: 6))
            .overlay(RoundedRectangle(cornerRadius: 6).stroke(palette.hairlineStrong, lineWidth: 0.75))
    }
}
private struct TodaySectionTitle: View {
    let text: String
    let palette: StudioPalette
    init(_ text: String, palette: StudioPalette) { self.text = text; self.palette = palette }
    var body: some View {
        StudyEyebrow(text: text, palette: palette).padding(.bottom, 10).frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .bottom) { StudyRule(palette: palette) }
    }
}
private struct TodayActionRow: View {
    let symbol: String
    let title: String
    let detail: String
    let actionTitle: String
    let palette: StudioPalette
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: symbol).font(.system(size: 15)).foregroundStyle(palette.amber).frame(width: 24)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.system(size: 13, weight: .semibold)).foregroundStyle(palette.inkPrimary)
                    Text(detail).font(.system(size: 11.5)).foregroundStyle(palette.inkSecondary).fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
                Text(actionTitle).font(.system(size: 11.5, weight: .medium)).foregroundStyle(palette.inkSecondary)
                Image(systemName: "chevron.right").font(.system(size: 10)).foregroundStyle(palette.inkTertiary)
            }.padding(.vertical, 14).contentShape(Rectangle())
                .overlay(alignment: .bottom) { StudyRule(palette: palette) }
        }.buttonStyle(.plain).studioLedgerRow(palette: palette).studyFocus(palette)
    }
}

struct ReviewView: View {
    let content: GuideContent
    let palette: StudioPalette
    @EnvironmentObject private var store: StudyStore
    @Environment(\.scenePhase) private var scenePhase
    @State private var now = Date()
    @State private var showAll = false
    @State private var selectedID: String?
    @State private var revealed = false
    @State private var choice: Int?

    private var allItems: [ReviewItem] {
        store.state.reviewItems.values.sorted { lhs, rhs in lhs.dueAt == rhs.dueAt ? lhs.id < rhs.id : lhs.dueAt < rhs.dueAt }
    }
    private var dueCount: Int { allItems.filter { $0.dueAt <= now }.count }
    private var visibleItems: [ReviewItem] { showAll ? allItems : allItems.filter { $0.dueAt <= now } }
    private var selected: ReviewItem? { visibleItems.first { $0.id == selectedID } ?? visibleItems.first }
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            StudyHeader(eyebrow: "Your learning desk", title: "Personal review.", subtitle: "Saved phrases and questions, ready when you are.", palette: palette)
                .padding(.horizontal, 28).padding(.top, 26).padding(.bottom, 12)
            HStack(spacing: 0) {
                reviewTab("Ready · \(dueCount)", active: !showAll) { showAll = false; clearSelection() }
                reviewTab("All · \(allItems.count)", active: showAll) { showAll = true; clearSelection() }
            }.background(palette.surfaceSubtle, in: RoundedRectangle(cornerRadius: 6))
                .clipShape(RoundedRectangle(cornerRadius: 6)).overlay(RoundedRectangle(cornerRadius: 6).stroke(palette.hairlineStrong, lineWidth: 0.75))
                .fixedSize().padding(.horizontal, 28).padding(.bottom, 14)
            StudyRule(palette: palette)
            if visibleItems.isEmpty {
                VStack(alignment: .leading, spacing: 9) {
                    Text(allItems.isEmpty ? "Nothing saved yet." : "You’re all caught up.").font(.system(size: 23, design: .serif))
                    Text(allItems.isEmpty ? "Save a phrase from a lesson or phrasebook, or revisit a question you missed. It will appear here." : "There’s nothing ready to review right now. Open All to see your saved items.")
                        .font(.system(size: 13)).foregroundStyle(palette.inkSecondary).fixedSize(horizontal: false, vertical: true)
                }.padding(28).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            } else {
                HStack(alignment: .top, spacing: 0) {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 0) {
                            ForEach(visibleItems) { item in
                                Button { selectedID = item.id; revealed = false; choice = nil } label: {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(item.prompt).font(.system(size: 12, weight: selected?.id == item.id ? .semibold : .regular)).lineLimit(2).foregroundStyle(palette.inkPrimary)
                                        Text("\(item.level) · \(item.kind == .phrase ? "PHRASE" : "QUESTION")").font(.system(size: 9, design: .monospaced)).foregroundStyle(palette.inkTertiary)
                                    }.frame(maxWidth: .infinity, alignment: .leading).padding(10)
                                        .background(selected?.id == item.id ? palette.surfaceHover : .clear).contentShape(Rectangle())
                                }.buttonStyle(.plain).studyFocus(palette)
                                StudyRule(palette: palette)
                            }
                        }
                    }.frame(width: 225).padding(.leading, 28).padding(.top, 18)
                    Rectangle().fill(palette.hairline).frame(width: 0.75).padding(.horizontal, 14)
                    ScrollView(showsIndicators: false) {
                        if let item = selected { reviewDetail(item) }
                    }.padding(.trailing, 28).padding(.top, 18)
                }.frame(maxHeight: .infinity, alignment: .top)
            }
        }.foregroundStyle(palette.inkPrimary)
            .onAppear { now = Date() }
            .onChange(of: scenePhase) { _, phase in if phase == .active { now = Date() } }
    }
    private func clearSelection() { selectedID = nil; revealed = false; choice = nil }
    private func reviewTab(_ text: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text).font(.system(size: 11.5, weight: .medium)).padding(.horizontal, 13).padding(.vertical, 8)
                .foregroundStyle(active ? palette.ctaInk : palette.inkSecondary).background(active ? palette.ctaFill : .clear)
        }.buttonStyle(.plain).studyFocus(palette)
    }
    @ViewBuilder private func reviewDetail(_ item: ReviewItem) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            StudyEyebrow(text: "\(item.level) · \(item.source)", palette: palette)
            Text(item.prompt).font(.system(size: 24, design: .serif)).fixedSize(horizontal: false, vertical: true)
            if item.kind == .phrase {
                if revealed {
                    Text(item.answer).font(.system(size: 15)).foregroundStyle(palette.inkSecondary)
                    SpeakButton(text: item.answer, palette: palette)
                } else { StudyButton(title: "Reveal German", palette: palette) { revealed = true } }
            } else {
                ForEach(item.options.indices, id: \.self) { index in
                    Button { choice = index; revealed = true } label: {
                        HStack { Image(systemName: choice == index ? "largecircle.fill.circle" : "circle").foregroundStyle(choice == index ? palette.amber : palette.inkTertiary); Text(item.options[index]); Spacer() }
                            .padding(.vertical, 6).contentShape(Rectangle())
                    }.buttonStyle(.plain).studyFocus(palette)
                }
                if revealed, let choice, let correct = item.correctIndex, item.options.indices.contains(correct) {
                    Text("\(choice == correct ? "Correct." : "Not quite.") \(item.answer)").font(.system(size: 12)).foregroundStyle(choice == correct ? palette.sage : palette.inkSecondary)
                }
            }
            if revealed {
                StudyRule(palette: palette)
                Text("How did that feel?").font(.system(size: 13, weight: .medium))
                HStack {
                    StudyButton(title: "Review again soon", palette: palette) { store.markReviewed(id: item.id, remembered: false); clearSelection(); now = Date() }
                    StudyButton(title: "Remembered", palette: palette, primary: true) { store.markReviewed(id: item.id, remembered: true); clearSelection(); now = Date() }
                }
            }
            Text(item.dueAt <= now ? "Ready to review" : "Next review: \(item.dueAt.formatted(date: .abbreviated, time: .omitted))")
                .font(.system(size: 10, design: .monospaced)).foregroundStyle(palette.inkTertiary)
            Button(item.kind == .phrase ? "Remove saved phrase" : "Remove question from review") {
                store.state.reviewItems.removeValue(forKey: item.id)
                clearSelection()
            }.buttonStyle(.plain).font(.system(size: 11)).foregroundStyle(palette.inkSecondary).studyFocus(palette)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(.bottom, 28)
    }
}
