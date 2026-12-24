import SwiftUI
import AVFoundation

struct ReferenceView: View {
    let palette: StudioPalette
    private let sheets: [(String, String)] = [
        ("Articles at a glance", "Nominative: der · die · das · die\nAccusative: den · die · das · die\nDative: dem · der · dem · den\nDative plural nouns often add -n: mit den Kindern."),
        ("The verb sein", "ich bin · du bist · er/sie/es ist\nwir/sie/Sie sind · ihr seid"),
        ("Sentence order", "Heute lerne ich Deutsch.\nLernst du heute Deutsch?\n…, weil ich Deutsch lerne.\nIch möchte Deutsch lernen."),
        ("Talking about the past", "Perfekt: haben or sein + past participle.\nIch habe Deutsch gelernt.\nIch bin nach Berlin gefahren."),
        ("Useful question words", "wer / was — who / what\nwo / wohin — where / where to\nwann / wie — when / how\nwarum / wie viel — why / how much"),
        ("Small words, big help", "bitte / danke — please / thank you\nnicht / kein — not / no, not a\nheute / morgen / gestern — today / tomorrow / yesterday\nlinks / rechts / geradeaus — left / right / straight ahead"),
        ("Numbers", "null, eins, zwei, drei, vier, fünf\nsechs, sieben, acht, neun, zehn\nelf, zwölf, dreizehn, vierzehn, fünfzehn\nsechzehn, siebzehn, achtzehn, neunzehn, zwanzig\n21: einundzwanzig · 30: dreißig · 100: hundert"),
        ("The verb haben", "ich habe · du hast · er/sie/es hat\nwir/sie/Sie haben · ihr habt"),
        ("Handy modal verbs", "können — can · müssen — must\nwollen — want · dürfen — may\nmöchten — would like"),
        ("Everyday nouns", "das Wasser — water · das Brot — bread\nder Bahnhof — station · die Straße — street\ndas Haus — house · der Termin — appointment"),
        ("Preposition shortcuts", "mit dem Bus · bei der Arbeit\nauf dem Tisch (location) · auf den Tisch (destination)\num neun Uhr · am Montag"),
        ("Pronunciation clues", "ei: mein · ie: sieben · sch: Schule\nz: Zeit · w: Wasser · ß: heißen")
    ]
    var body: some View {
        StudyPage(palette: palette) {
            StudyHeader(eyebrow: "A little reference", title: "German at a glance.", subtitle: "Useful patterns to return to whenever you need them.", palette: palette)
            HStack {
                StudyEyebrow(text: "Reference sheets", palette: palette)
                Spacer()
                Text("\(sheets.count) ENTRIES").font(.system(size: 10, design: .monospaced)).foregroundStyle(palette.inkTertiary)
            }
            VStack(alignment: .leading, spacing: 0) {
                StudyRule(palette: palette)
                ForEach(sheets.indices, id: \.self) { i in
                    HStack(alignment: .top, spacing: 18) {
                        Text(String(format: "%02d", i + 1)).font(.system(size: 10, design: .monospaced)).foregroundStyle(palette.inkTertiary).frame(width: 24, alignment: .leading)
                        Text(sheets[i].0).font(.system(size: 16, design: .serif)).frame(width: 180, alignment: .leading)
                        Text(sheets[i].1).font(.system(size: 12.5)).lineSpacing(4).foregroundStyle(palette.inkSecondary).textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading)
                    }.padding(.vertical, 12)
                    StudyRule(palette: palette)
                }
            }
        }
    }
}

struct AudioView: View {
    let palette: StudioPalette
    @EnvironmentObject var store: StudyStore
    private var voices: [AVSpeechSynthesisVoice] {
        AVSpeechSynthesisVoice.speechVoices().filter { $0.language.lowercased().hasPrefix("de") }.sorted { $0.name < $1.name }
    }
    var body: some View {
        StudyPage(palette: palette) {
            StudyHeader(eyebrow: "Your audio", title: "Choose a German voice.", subtitle: "Listen with a voice available on your Mac. Synthetic speech differs from official exam recordings.", palette: palette)
            StudyRule(palette: palette)
            Picker("German voice", selection: $store.state.voice) {
                Text("Device default").tag("")
                ForEach(voices, id: \.identifier) { voice in Text("\(voice.name) · \(voice.language)").tag(voice.identifier) }
            }.frame(maxWidth: 390).focusEffectDisabled()
            if voices.isEmpty { Text("No German voices are currently listed. Add a voice in macOS System Settings.").foregroundStyle(palette.inkSecondary) }
            if !store.state.voice.isEmpty && !voices.contains(where: { $0.identifier == store.state.voice }) {
                Text("Your saved voice is unavailable; the device default will be used.").foregroundStyle(palette.inkSecondary)
            }
            HStack {
                StudyButton(title: "Preview voice", palette: palette, primary: true) { store.speak("Guten Tag! Ich lerne Deutsch, Schritt für Schritt.") }
                StudyButton(title: "Stop audio", palette: palette) { store.stopSpeech() }
            }
        }
    }
}
