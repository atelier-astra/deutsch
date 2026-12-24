import SwiftUI

/// Original short dialogues for independent A1–A2 practice.
private struct EverydaySituation: Identifiable, Sendable {
    let id, level, title, context: String
    let lines: [(german: String, english: String)]
    let prompt, model, modelTranslation: String
    var audio: String { lines.map(\.german).joined(separator: " ") }
}

private let everydaySituations: [EverydaySituation] = [
    .init(id: "introduction", level: "A1", title: "Meeting someone", context: "Introduce yourself to someone at a language course.", lines: [
        ("Hallo! Ich heiße Lina. Wie heißt du?", "Hello! My name is Lina. What is your name?"),
        ("Ich heiße Sam. Freut mich!", "My name is Sam. Nice to meet you!"),
        ("Woher kommst du?", "Where are you from?"),
        ("Ich komme aus Indien und wohne jetzt in Hannover.", "I come from India and now live in Hanover.")
    ], prompt: "Introduce yourself. Say your name and where you live.", model: "Hallo! Ich heiße Sam und wohne in Hannover. Freut mich!", modelTranslation: "Hello! My name is Sam and I live in Hanover. Nice to meet you!"),
    .init(id: "bakery", level: "A1", title: "At the bakery", context: "Buy a bread roll and ask the price.", lines: [
        ("Guten Morgen. Ich hätte gern ein Brötchen, bitte.", "Good morning. I would like a bread roll, please."),
        ("Gerne. Möchten Sie noch etwas?", "Certainly. Would you like anything else?"),
        ("Nein, danke. Was kostet das?", "No, thank you. How much is that?"),
        ("Ein Euro fünfzig, bitte.", "One euro fifty, please.")
    ], prompt: "Ask politely for two bread rolls.", model: "Ich hätte gern zwei Brötchen, bitte.", modelTranslation: "I would like two bread rolls, please."),
    .init(id: "train", level: "A1", title: "At the station", context: "Ask where to find the platform for a train.", lines: [
        ("Entschuldigung, wo ist Gleis drei?", "Excuse me, where is platform three?"),
        ("Gleis drei ist dort, links neben der Treppe.", "Platform three is over there, to the left of the stairs."),
        ("Vielen Dank!", "Thank you very much!"),
        ("Gern geschehen.", "You are welcome.")
    ], prompt: "Ask where platform two is.", model: "Entschuldigung, wo ist Gleis zwei?", modelTranslation: "Excuse me, where is platform two?"),
    .init(id: "appointment", level: "A2", title: "Changing an appointment", context: "Call an office to ask for another appointment.", lines: [
        ("Guten Tag. Ich habe am Dienstag einen Termin.", "Hello. I have an appointment on Tuesday."),
        ("Wie kann ich Ihnen helfen?", "How can I help you?"),
        ("Ich kann leider nicht kommen. Können wir den Termin verschieben?", "Unfortunately I cannot come. Can we reschedule the appointment?"),
        ("Ja, am Donnerstag um zehn Uhr wäre ein Termin frei.", "Yes, an appointment would be available on Thursday at ten.")
    ], prompt: "Say that you cannot come on Monday and ask for another appointment.", model: "Ich kann am Montag leider nicht kommen. Haben Sie einen anderen Termin?", modelTranslation: "Unfortunately I cannot come on Monday. Do you have another appointment?"),
    .init(id: "pharmacy", level: "A2", title: "At the pharmacy", context: "Ask whether a product is available; consult the pharmacist about its use.", lines: [
        ("Guten Tag. Haben Sie dieses Produkt?", "Hello. Do you have this product?"),
        ("Ja, einen Moment bitte.", "Yes, one moment please."),
        ("Können Sie mir bitte erklären, wie ich es verwende?", "Could you please explain how I use it?"),
        ("Ja, natürlich. Ich erkläre es Ihnen.", "Yes, of course. I will explain it to you.")
    ], prompt: "Ask the pharmacist to explain how to use a product.", model: "Können Sie mir bitte erklären, wie ich dieses Produkt verwende?", modelTranslation: "Could you please explain how I use this product?"),
    .init(id: "housing", level: "A2", title: "Asking about housing", context: "Ask an office which documents to bring to a housing appointment.", lines: [
        ("Guten Tag. Ich habe nächste Woche einen Termin wegen meiner Wohnung.", "Hello. I have an appointment next week about my apartment."),
        ("Welche Unterlagen muss ich mitbringen?", "Which documents do I need to bring?"),
        ("Bitte bringen Sie Ihren Ausweis und Ihren Mietvertrag mit.", "Please bring your identification and your rental agreement."),
        ("Vielen Dank. Soll ich vorher einen Termin bestätigen?", "Thank you. Should I confirm the appointment beforehand?")
    ], prompt: "Ask which documents you should bring to your appointment.", model: "Welche Unterlagen soll ich zu meinem Termin mitbringen?", modelTranslation: "Which documents should I bring to my appointment?")
]

struct EverydayView: View {
    let palette: StudioPalette
    @EnvironmentObject private var store: StudyStore
    @State private var selected = "introduction"
    @State private var showTranslation = false
    @State private var showModel = false
    private var situation: EverydaySituation { everydaySituations.first { $0.id == selected } ?? everydaySituations[0] }
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            StudyHeader(eyebrow: "Everyday German · A1 / A2", title: "In real life.", subtitle: "Short conversations for familiar moments, at your own pace.", palette: palette)
                .padding(.horizontal, 28).padding(.top, 26).padding(.bottom, 12)
            StudyRule(palette: palette)
            HStack(alignment: .top, spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        StudyEyebrow(text: "Situations", palette: palette).padding(.bottom, 9)
                        ForEach(everydaySituations) { item in
                            Button { selected = item.id; showTranslation = false; showModel = false } label: {
                                HStack(spacing: 8) {
                                    Text(item.level).font(.system(size: 9, weight: .medium, design: .monospaced)).foregroundStyle(palette.inkTertiary)
                                    Text(item.title).font(.system(size: 11.5, weight: selected == item.id ? .semibold : .regular)).foregroundStyle(selected == item.id ? palette.inkPrimary : palette.inkSecondary)
                                    Spacer(minLength: 0)
                                }.frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 9).padding(.vertical, 10)
                                    .background(selected == item.id ? palette.surfaceHover : .clear)
                                    .overlay(alignment: .leading) { if selected == item.id { Rectangle().fill(palette.amber).frame(width: 2) } }
                                    .contentShape(Rectangle())
                            }.buttonStyle(.plain).studyFocus(palette).accessibilityAddTraits(selected == item.id ? .isSelected : [])
                            StudyRule(palette: palette)
                        }
                    }
                }.frame(width: 180).padding(.leading, 28).padding(.top, 18)
                Rectangle().fill(palette.hairline).frame(width: 0.75).padding(.horizontal, 14)
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 14) {
                        StudyEyebrow(text: "\(situation.level) · PRACTICAL CONVERSATION", palette: palette)
                        Text(situation.title).font(.system(size: 23, design: .serif))
                        Text(situation.context).font(.system(size: 12.5, design: .serif)).italic().foregroundStyle(palette.inkSecondary)
                        HStack(spacing: 8) {
                            StudyButton(title: "▶ Listen", palette: palette) { store.speak(situation.audio) }
                            StudyButton(title: "▶ Slower", palette: palette) { store.speak(situation.audio, rate: 0.75) }
                            StudyButton(title: "Stop", palette: palette) { store.stopSpeech() }
                            StudyButton(title: showTranslation ? "Hide translation" : "Show translation", palette: palette) { showTranslation.toggle() }
                        }
                        Text("Synthetic speech uses a German voice available on your Mac.").font(.system(size: 11)).foregroundStyle(palette.inkSecondary)
                        StudyRule(palette: palette)
                        ForEach(situation.lines.indices, id: \.self) { i in
                            VStack(alignment: .leading, spacing: 4) {
                                HStack(alignment: .firstTextBaseline) {
                                    Text(situation.lines[i].german).font(.system(size: 14, weight: .medium)).textSelection(.enabled)
                                    Spacer()
                                    SpeakButton(text: situation.lines[i].german, palette: palette)
                                }
                                if showTranslation { Text(situation.lines[i].english).font(.system(size: 12)).foregroundStyle(palette.inkSecondary).textSelection(.enabled) }
                            }.padding(.vertical, 4)
                            StudyRule(palette: palette)
                        }
                        StudyEyebrow(text: "YOUR TURN", palette: palette).padding(.top, 3)
                        Text(situation.prompt).font(.system(size: 13, weight: .medium))
                        TextEditor(text: Binding(get: { store.state.drafts["everyday-\(situation.id)"] ?? "" }, set: { store.state.drafts["everyday-\(situation.id)"] = $0 }))
                            .font(.system(size: 13)).frame(minHeight: 90).scrollContentBackground(.hidden).padding(8)
                            .background(palette.surfaceSubtle, in: RoundedRectangle(cornerRadius: 6)).studyFocus(palette)
                            .accessibilityLabel("Your response for \(situation.title)")
                        Text("Saved on this Mac. Write or say your answer aloud; this exercise is self-reviewed.").font(.system(size: 11)).foregroundStyle(palette.inkSecondary)
                        StudyButton(title: showModel ? "Hide example" : "Show one possible answer", palette: palette) { showModel.toggle() }
                        if showModel {
                            Text(situation.model).font(.system(size: 14, weight: .medium)).textSelection(.enabled)
                            Text(situation.modelTranslation).font(.system(size: 12)).foregroundStyle(palette.inkSecondary)
                            SpeakButton(text: situation.model, palette: palette)
                            Text("There can be more than one good answer.").font(.system(size: 11, design: .serif)).italic().foregroundStyle(palette.inkSecondary)
                        }
                    }.frame(maxWidth: .infinity, alignment: .leading).padding(.trailing, 28).padding(.vertical, 18)
                }.id(situation.id)
            }.frame(maxHeight: .infinity, alignment: .top)
        }.foregroundStyle(palette.inkPrimary)
    }
}
