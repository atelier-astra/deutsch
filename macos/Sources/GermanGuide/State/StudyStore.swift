import Foundation
import SwiftUI
import AVFoundation

struct SavedStudy: Codable {
    var version = 1
    var level = "A1"
    var completed: Set<String> = []
    var answers: [String: Int] = [:]
    var drafts: [String: String] = [:]
    var timers: [String: ExamTimer] = [:]
    var voice = ""
    var reviewItems: [String: ReviewItem] = [:]
    var lastLesson: String? = nil
    var lastLessonStep = 0

    init() {}

    enum CodingKeys: String, CodingKey {
        case version, level, completed, answers, drafts, timers, voice, reviewItems, lastLesson, lastLessonStep
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        version = try values.decode(Int.self, forKey: .version)
        level = try values.decode(String.self, forKey: .level)
        completed = try values.decode(Set<String>.self, forKey: .completed)
        answers = try values.decode([String: Int].self, forKey: .answers)
        drafts = try values.decode([String: String].self, forKey: .drafts)
        timers = try values.decode([String: ExamTimer].self, forKey: .timers)
        voice = try values.decode(String.self, forKey: .voice)
        reviewItems = try values.decodeIfPresent([String: ReviewItem].self, forKey: .reviewItems) ?? [:]
        lastLesson = try values.decodeIfPresent(String.self, forKey: .lastLesson)
        lastLessonStep = try values.decodeIfPresent(Int.self, forKey: .lastLessonStep) ?? 0
    }
}

@MainActor final class StudyStore: ObservableObject {
    @Published var state: SavedStudy { didSet { save() } }
    @Published var error: String?
    private var maySave = true
    private let url: URL
    private let synthesizer = AVSpeechSynthesizer()

    init(url: URL? = nil) {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        self.url = url ?? base.appendingPathComponent("Atelier Astra/German Guide/progress.json")
        if FileManager.default.fileExists(atPath: self.url.path) {
            do {
                let decoded = try JSONDecoder().decode(SavedStudy.self, from: Data(contentsOf: self.url))
                guard decoded.version == 1 else { throw CocoaError(.fileReadCorruptFile) }
                state = decoded
            } catch {
                state = SavedStudy()
                self.error = "Your saved progress could not be read. It has not been overwritten. \(error.localizedDescription)"
                maySave = false
            }
        } else {
            state = SavedStudy()
        }
    }

    private func save() {
        guard maySave else { return }
        do {
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.sortedKeys]
            try encoder.encode(state).write(to: url, options: .atomic)
            error = nil
        } catch {
            self.error = "Progress could not be saved: \(error.localizedDescription)"
        }
    }

    /// The supplied id is stable across launches, for example phrase-lesson-step.
    func togglePhrase(id: String, prompt: String, answer: String, level: String, source: String) {
        var next = state
        if next.reviewItems[id] != nil {
            next.reviewItems.removeValue(forKey: id)
        } else {
            next.reviewItems[id] = ReviewItem(id: id, kind: .phrase, prompt: prompt, answer: answer,
                level: level, source: source, options: [], correctIndex: nil, dueAt: Date(), intervalDays: 0)
        }
        state = next
    }

    /// Save the existing answer and queue an incorrect question for later review.
    /// A subsequent change to the correct option does not erase the review item.
    func recordAnswer(id: String, selected: Int, correct: Int, prompt: String,
                      options: [String], explanation: String, level: String, source: String) {
        var next = state
        let key = "question-" + id
        let isRepeatedSelection = state.answers[id] == selected && state.reviewItems[key] != nil
        next.answers[id] = selected
        if selected != correct, options.indices.contains(correct), !isRepeatedSelection {
            next.reviewItems[key] = ReviewItem(id: key, kind: .question, prompt: prompt,
                answer: explanation, level: level, source: source, options: options,
                correctIndex: correct, dueAt: Date(), intervalDays: 0)
        }
        state = next
    }

    func markReviewed(id: String, remembered: Bool, now: Date = Date()) {
        guard var item = state.reviewItems[id] else { return }
        item.reviewed(remembered: remembered, now: now)
        state.reviewItems[id] = item
    }

    /// Produce a portable backup without exposing the on-disk path.
    func exportBackup() throws -> Data {
        guard maySave else { throw StudyBackupError.unreadableProgress }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(state)
    }

    /// Validate the full document and preserve the previous file before replacement.
    /// The caller should ask the learner to confirm the replacement first.
    func importBackup(_ data: Data) throws {
        let imported = try JSONDecoder().decode(SavedStudy.self, from: data)
        guard imported.version == 1, ["A1", "A2"].contains(imported.level), imported.lastLessonStep >= 0 else {
            throw CocoaError(.fileReadCorruptFile)
        }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let validated = try encoder.encode(imported)
        let files = FileManager.default
        try files.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        if files.fileExists(atPath: url.path) {
            let backup = url.deletingLastPathComponent().appendingPathComponent("progress-before-import-\(UUID().uuidString).json")
            try files.copyItem(at: url, to: backup)
        }
        try validated.write(to: url, options: .atomic)
        maySave = true
        state = imported
    }

    func speak(_ text: String) { speak(text, rate: 1) }

    /// Rate is a multiplier relative to the standard system speech rate.
    func speak(_ text: String, rate: Float) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        synthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = max(AVSpeechUtteranceMinimumSpeechRate, min(AVSpeechUtteranceMaximumSpeechRate, AVSpeechUtteranceDefaultSpeechRate * rate))
        utterance.voice = AVSpeechSynthesisVoice(identifier: state.voice) ?? AVSpeechSynthesisVoice(language: "de-DE")
        synthesizer.speak(utterance)
    }
    func stopSpeech() { synthesizer.stopSpeaking(at: .immediate) }
}

private enum StudyBackupError: LocalizedError {
    case unreadableProgress
    var errorDescription: String? { "Your existing progress could not be read, so an empty backup was not created." }
}
