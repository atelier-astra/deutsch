import Foundation

/// A learner-saved phrase or a question they chose incorrectly. Dates are local
/// reminders, not a prediction of mastery or an official score.
struct ReviewItem: Codable, Identifiable, Equatable {
    enum Kind: String, Codable { case phrase, question }
    var id: String
    var kind: Kind
    var prompt: String
    var answer: String
    var level: String
    var source: String
    var options: [String]
    var correctIndex: Int?
    var dueAt: Date
    var intervalDays: Int

    mutating func reviewed(remembered: Bool, now: Date = Date()) {
        if remembered {
            let intervals = [1, 3, 7, 14, 30]
            intervalDays = intervals.first(where: { $0 > intervalDays }) ?? 30
            dueAt = now.addingTimeInterval(TimeInterval(intervalDays) * 24 * 60 * 60)
        } else {
            intervalDays = 0
            dueAt = now
        }
    }
}
