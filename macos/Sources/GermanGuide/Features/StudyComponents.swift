import SwiftUI

struct StudyFocusIndicator: ViewModifier {
    let palette: StudioPalette
    @FocusState private var focused: Bool
    func body(content: Content) -> some View {
        content.focused($focused).focusEffectDisabled()
            .overlay { if focused { RoundedRectangle(cornerRadius: 5).stroke(palette.amber, lineWidth: 1.5).padding(-2) } }
    }
}
extension View {
    func studyFocus(_ palette: StudioPalette) -> some View { modifier(StudyFocusIndicator(palette: palette)) }
}

struct StudyPage<Content: View>: View {
    let palette: StudioPalette
    @ViewBuilder var content: Content
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) { content }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 28).padding(.top, 32).padding(.bottom, 28)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(palette.inkPrimary)
    }
}
struct StudyHeader: View {
    let eyebrow: String
    let title: String
    let subtitle: String
    let palette: StudioPalette
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            StudyEyebrow(text: eyebrow, palette: palette)
            Text(title).font(.system(size: 36, weight: .regular, design: .serif))
            Text(subtitle).font(.system(size: 12.5, design: .serif)).italic().foregroundStyle(palette.inkSecondary).fixedSize(horizontal: false, vertical: true)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(.bottom, 10)
    }
}
struct StudyEyebrow: View {
    let text: String
    let palette: StudioPalette
    var body: some View {
        Text(text.uppercased()).font(.system(size: 9, weight: .semibold, design: .monospaced)).tracking(1.2).foregroundStyle(palette.inkTertiary)
    }
}
struct StudyRule: View {
    let palette: StudioPalette
    var body: some View { Rectangle().fill(palette.hairline).frame(height: 1) }
}
struct StudyButton: View {
    let title: String
    let palette: StudioPalette
    var primary = false
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title).font(.system(size: 12, weight: .medium))
                .padding(.horizontal, 12).padding(.vertical, 8)
                .foregroundStyle(primary ? palette.ctaInk : palette.inkPrimary)
                .background(primary ? palette.ctaFill : palette.surfaceSubtle, in: RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(palette.hairlineStrong, lineWidth: primary ? 0 : 0.75))
        }.buttonStyle(StudioTactileButtonStyle()).studyFocus(palette)
    }
}
struct SpeakButton: View {
    let text: String
    let palette: StudioPalette
    @EnvironmentObject var store: StudyStore
    var body: some View {
        Button { store.speak(text) } label: { Label("Listen", systemImage: "speaker.wave.2") }
            .font(.system(size: 12, weight: .medium)).buttonStyle(.plain).foregroundStyle(palette.amber)
            .help("Listen to device-generated German speech").accessibilityLabel("Listen to \(text)").studyFocus(palette)
    }
}
struct StudyQuiz: View {
    let id: String
    let question: String
    let options: [String]
    let answer: Int
    let explanation: String
    let palette: StudioPalette
    var level: String? = nil
    var source: String = "Study guide"
    @EnvironmentObject var store: StudyStore
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(question).font(.system(size: 14, weight: .semibold)).fixedSize(horizontal: false, vertical: true)
            ForEach(options.indices, id: \.self) { index in
                Button { store.recordAnswer(id: id, selected: index, correct: answer, prompt: question, options: options, explanation: explanation, level: level ?? store.state.level, source: source) } label: {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: store.state.answers[id] == index ? "largecircle.fill.circle" : "circle").foregroundStyle(store.state.answers[id] == index ? palette.amber : palette.inkTertiary)
                        Text(options[index]).multilineTextAlignment(.leading)
                        Spacer()
                    }.font(.system(size: 13)).padding(.vertical, 6).contentShape(Rectangle())
                }.buttonStyle(.plain).studyFocus(palette)
            }
            if let choice = store.state.answers[id] {
                Text("\(choice == answer ? "Correct." : "Not quite.") \(explanation)")
                    .font(.system(size: 12)).foregroundStyle(choice == answer ? palette.sage : palette.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }.padding(.vertical, 8)
    }
}
