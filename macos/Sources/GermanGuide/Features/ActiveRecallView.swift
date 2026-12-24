import SwiftUI

private struct RecallCard {
    let id: String
    let lesson: String
    let level: String
    let step: GuideStep
}
private enum RecallMode: String, CaseIterable, Identifiable {
    case translate = "Translate"
    case missing = "Missing word"
    case arrange = "Arrange words"
    var id: String { rawValue }
}

/// Active recall uses existing course examples; the learner decides whether their answer works.
struct ActiveRecallView: View {
    let content: GuideContent
    let palette: StudioPalette
    @EnvironmentObject private var store: StudyStore
    @State private var mode: RecallMode = .translate
    @State private var cards: [RecallCard] = []
    @State private var index = 0
    @State private var answer = ""
    @State private var revealed = false
    @State private var arranged: [Int] = []
    @State private var tokenOrder: [Int] = []

    private var card: RecallCard? { cards.indices.contains(index) ? cards[index] : nil }
    private var words: [String] { card?.step.de.split(whereSeparator: \.isWhitespace).map(String.init) ?? [] }
    private var gap: Int? {
        words.indices.filter { words[$0].filter(\.isLetter).count >= 3 }.max { words[$0].filter(\.isLetter).count < words[$1].filter(\.isLetter).count }
    }
    private var promptWithGap: String {
        guard let gap else { return card?.step.de ?? "" }
        return words.enumerated().map { $0.offset == gap ? "______" : $0.element }.joined(separator: " ")
    }
    private func restart() {
        cards = content.course.filter { $0.level == store.state.level }.flatMap { unit in
            unit.lessons.flatMap { lesson in
                lesson.steps.enumerated().map { i, step in RecallCard(id: "phrase-\(lesson.id)-\(i)", lesson: lesson.title, level: unit.level, step: step) }
            }
        }.shuffled().prefix(10).map { $0 }
        index = 0
        resetAnswer()
    }
    private func resetAnswer() {
        answer = ""; revealed = false; arranged = []
        tokenOrder = Array(words.indices).shuffled()
    }
    private func next() { index += 1; resetAnswer() }
    private func saveForReview() {
        guard let card, store.state.reviewItems[card.id] == nil else { return }
        store.togglePhrase(id: card.id, prompt: card.step.en, answer: card.step.de, level: card.level, source: card.lesson)
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 14) {
                StudyHeader(eyebrow: "Active recall · \(store.state.level)", title: "Try it yourself.", subtitle: "Put the language together before revealing an example answer.", palette: palette)
                HStack(spacing: 10) {
                    LevelPicker(palette: palette)
                    HStack(spacing: 0) {
                        ForEach(RecallMode.allCases) { item in
                            Button { mode = item; resetAnswer() } label: {
                                Text(item.rawValue).font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(mode == item ? palette.ctaInk : palette.inkSecondary)
                                    .padding(.horizontal, 11).padding(.vertical, 7)
                                    .background(mode == item ? palette.ctaFill : .clear).contentShape(Rectangle())
                            }.buttonStyle(.plain).studyFocus(palette).accessibilityAddTraits(mode == item ? .isSelected : [])
                        }
                    }.clipShape(RoundedRectangle(cornerRadius: 6))
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(palette.hairlineStrong, lineWidth: 0.75))
                    Spacer(minLength: 0)
                }
            }.padding(.horizontal, 28).padding(.top, 28).padding(.bottom, 16)
            StudyRule(palette: palette)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    if let card {
                        HStack {
                            StudyEyebrow(text: "\(card.lesson) · \(index + 1) / \(cards.count)", palette: palette)
                            Spacer()
                            SpeakButton(text: card.step.de, palette: palette)
                        }
                        Text(mode == .translate ? "How would you say this in German?" : mode == .missing ? "Complete the phrase." : "Recreate the phrase in order.")
                            .font(.system(size: 23, design: .serif))
                        Text(mode == .missing && gap != nil ? promptWithGap : card.step.en)
                            .font(.system(size: 18, design: .serif)).foregroundStyle(palette.inkPrimary)
                            .textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
                        if mode == .arrange && words.count > 1 {
                            Text(arranged.isEmpty ? "Select the words below." : arranged.map { words[$0] }.joined(separator: " "))
                                .font(.system(size: 16, design: .monospaced)).frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                                .padding(.horizontal, 12).background(palette.surfaceSubtle, in: RoundedRectangle(cornerRadius: 6))
                            FlowLayout(spacing: 7) {
                                ForEach(tokenOrder, id: \.self) { i in
                                    if !arranged.contains(i) {
                                        StudyButton(title: words[i], palette: palette) { arranged.append(i) }
                                    }
                                }
                            }
                            if !arranged.isEmpty { StudyButton(title: "Undo last word", palette: palette) { arranged.removeLast() } }
                        } else {
                            TextField(mode == .missing && gap != nil ? "Type the missing word" : "Type your German answer", text: $answer, axis: .vertical)
                                .textFieldStyle(.plain).font(.system(size: 14)).padding(12).frame(minHeight: 44)
                                .background(palette.surfaceSubtle, in: RoundedRectangle(cornerRadius: 6)).studyFocus(palette)
                                .accessibilityLabel(mode == .missing && gap != nil ? "Type the missing word" : "Type your German answer")
                        }
                        if !revealed {
                            StudyButton(title: "Show example answer", palette: palette, primary: true) { revealed = true }
                        } else {
                            StudyRule(palette: palette)
                            StudyEyebrow(text: "Example answer", palette: palette)
                            Text(card.step.de).font(.system(size: 20, design: .serif)).textSelection(.enabled)
                            Text(card.step.explain).font(.system(size: 12.5)).foregroundStyle(palette.inkSecondary).fixedSize(horizontal: false, vertical: true)
                            Text("Other correct phrasings can work too. Compare your answer with the example and decide what you want to revisit.")
                                .font(.system(size: 12, design: .serif)).italic().foregroundStyle(palette.inkSecondary)
                            HStack {
                                StudyButton(title: store.state.reviewItems[card.id] == nil ? "Save for review" : "Saved · next example", palette: palette) { saveForReview(); next() }
                                StudyButton(title: "Next example →", palette: palette, primary: true) { next() }
                            }
                        }
                    } else if !cards.isEmpty {
                        StudyEyebrow(text: "Practice complete", palette: palette)
                        Text("Well done.").font(.system(size: 26, design: .serif))
                        Text("Return whenever you want another set.").foregroundStyle(palette.inkSecondary)
                        StudyButton(title: "Practise again", palette: palette, primary: true) { restart() }
                    }
                }.frame(maxWidth: 760, alignment: .leading).frame(maxWidth: .infinity, alignment: .leading).padding(28)
            }
        }.foregroundStyle(palette.inkPrimary)
            .onAppear { if cards.isEmpty { restart() } }
            .onChange(of: store.state.level) { _, _ in restart() }
    }
}

/// A wrapping layout for word chips, with no geometry timers or background animation.
private struct FlowLayout: Layout {
    var spacing: CGFloat = 7
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        layout(proposal: proposal, subviews: subviews).size
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(proposal: ProposedViewSize(width: bounds.width, height: bounds.height), subviews: subviews)
        for (index, position) in result.positions.enumerated() { subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified) }
    }
    private func layout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? 700
        var x: CGFloat = 0, y: CGFloat = 0, lineHeight: CGFloat = 0, positions: [CGPoint] = []
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > 0 && x + size.width > maxWidth { x = 0; y += lineHeight + spacing; lineHeight = 0 }
            positions.append(CGPoint(x: x, y: y)); x += size.width + spacing; lineHeight = max(lineHeight, size.height)
        }
        return (CGSize(width: maxWidth, height: y + lineHeight), positions)
    }
}
