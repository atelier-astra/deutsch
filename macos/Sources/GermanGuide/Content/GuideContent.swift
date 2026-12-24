import Foundation

/// The guide is generated from the same source as the web and Android editions.
struct GuideContent: Decodable {
    let course: [GuideUnit]
    let notes: [String: GuideNote]
    let basics: [GuideBasics]
    let exam: [String: [String: [GuideExamItem]]]
    let listening: [String: [GuideListeningItem]]
    let mock: [String: [String: [GuideMockGroup]]]
    let mock2: [String: [String: [GuideMockGroup]]]
    let writing: [String: [[String]]]
    let writing2: [String: [[String]]]
    let speaking: [String: [[String]]]
    let speaking2: [String: [[String]]]

    static func rawData() throws -> Data {
        guard let url = Bundle.module.url(forResource: "guide-content", withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        return try Data(contentsOf: url)
    }

    static func load() throws -> GuideContent {
        try JSONDecoder().decode(GuideContent.self, from: rawData())
    }
}

struct GuideUnit: Decodable, Identifiable {
    let id, title, number, level: String
    let lessons: [GuideLesson]
}
struct GuideLesson: Decodable, Identifiable {
    let id, title, desc: String
    let duration: Int
    let steps: [GuideStep]
}
struct GuideStep: Decodable {
    let title, tag, de, en, explain, tip, q: String
    let options: [String]
    let answer: Int
    let feedback: String
}
struct GuideNote: Decodable {
    let goal: String
    let blocks: [[String]]
    let words: [[String]]
    let mistake, task, model: String
}
struct GuideBasics: Decodable, Identifiable {
    let id, label, intro, tip: String
    let groups: [GuideBasicsGroup]
    let quiz: [GuideQuiz]
}
struct GuideBasicsGroup: Decodable {
    let title: String
    let rows: [[String]]
}
struct GuideQuiz: Decodable {
    let q: String
    let options: [String]
    let answer: Int
    let explain: String
}
struct GuideExamItem: Decodable, Identifiable {
    let id: String
    let text, audio, translation, q, feedback, title, scenario, model: String?
    let options, points, checklist, starters: [String]?
    let answer: Int?
}
struct GuideListeningItem: Decodable, Identifiable {
    let id, title, context, audio, translation, words: String
    let qs: [GuideQuestion]
}
struct GuideMockGroup: Decodable {
    let title: String
    let text, audio: String?
    let qs: [GuideQuestion]
}
/// Listening workshop questions encode choices as a nested array; mock papers
/// put the options directly in the tuple. Normalize both formats at the boundary.
struct GuideQuestion: Decodable {
    let prompt: String
    let options: [String]
    let answer: Int
    let explanation: String

    init(from decoder: Decoder) throws {
        var values = try decoder.unkeyedContainer()
        prompt = try values.decode(String.self)
        if let nested = try? values.decode([String].self) {
            options = nested
        } else {
            var choices: [String] = []
            while let choice = try? values.decode(String.self) { choices.append(choice) }
            options = choices
        }
        answer = try values.decode(Int.self)
        explanation = try values.decode(String.self)
        guard values.isAtEnd, options.indices.contains(answer) else {
            throw DecodingError.dataCorruptedError(in: values, debugDescription: "Invalid practice question")
        }
    }
}
