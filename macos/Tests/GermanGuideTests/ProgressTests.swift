import XCTest
@testable import GermanGuide

@MainActor final class ProgressTests: XCTestCase {
    func testProgressPersistsAnswersDraftsAndCompletion() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("progress.json")
        let store = StudyStore(url: url)
        store.state.level = "A2"
        store.state.completed.insert("greetings")
        store.state.answers["mock-2-A2-reading-0-0"] = 1
        store.state.drafts["mock-2-A2-writing-0"] = "Guten Tag"
        store.state.timers["2-A2-reading"] = ExamTimer(remaining: 42)
        let restored = StudyStore(url: url)
        XCTAssertEqual(restored.state.level, "A2")
        XCTAssertTrue(restored.state.completed.contains("greetings"))
        XCTAssertEqual(restored.state.answers["mock-2-A2-reading-0-0"], 1)
        XCTAssertEqual(restored.state.drafts["mock-2-A2-writing-0"], "Guten Tag")
        XCTAssertEqual(restored.state.timers["2-A2-reading"]?.remaining, 42)
    }

    func testUnreadableProgressIsNotOverwritten() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("progress.json")
        let original = Data("invalid".utf8)
        try original.write(to: url)
        let store = StudyStore(url: url)
        XCTAssertNotNil(store.error)
        XCTAssertThrowsError(try store.exportBackup())
        store.state.level = "A2"
        XCTAssertEqual(try Data(contentsOf: url), original)
    }

    func testTimerUsesWallClockAndNeverGoesNegative() {
        let start = Date(timeIntervalSince1970: 1000)
        let timer = ExamTimer(end: start.addingTimeInterval(30), remaining: 30)
        XCTAssertEqual(timer.seconds(at: start.addingTimeInterval(10)), 20)
        XCTAssertEqual(timer.seconds(at: start.addingTimeInterval(60)), 0)
        XCTAssertEqual(ExamTimer(remaining: 7).seconds(at: start), 7)
    }
    func testOldProgressLoadsWithoutReviewFields() throws {
        let old = #"{"version":1,"level":"A2","completed":["greetings"],"answers":{"old":1},"drafts":{"draft":"hello"},"timers":{},"voice":""}"#.data(using: .utf8)!
        let state = try JSONDecoder().decode(SavedStudy.self, from: old)
        XCTAssertEqual(state.level, "A2")
        XCTAssertEqual(state.answers["old"], 1)
        XCTAssertEqual(state.drafts["draft"], "hello")
        XCTAssertTrue(state.reviewItems.isEmpty)
        XCTAssertNil(state.lastLesson)
        XCTAssertEqual(state.lastLessonStep, 0)
    }

    func testMissedAnswersAndSpacedReviewPersist() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        let url = dir.appendingPathComponent("progress.json")
        let store = StudyStore(url: url)
        store.recordAnswer(id: "lesson-test-0", selected: 1, correct: 0, prompt: "Question?", options: ["Yes", "No"], explanation: "Yes.", level: "A1", source: "Lesson")
        XCTAssertEqual(store.state.answers["lesson-test-0"], 1)
        XCTAssertEqual(store.state.reviewItems["question-lesson-test-0"]?.correctIndex, 0)
        let start = Date(timeIntervalSince1970: 1000)
        store.markReviewed(id: "question-lesson-test-0", remembered: true, now: start)
        XCTAssertEqual(store.state.reviewItems["question-lesson-test-0"]?.dueAt, start.addingTimeInterval(86400))
        let restored = StudyStore(url: url)
        XCTAssertEqual(restored.state.reviewItems["question-lesson-test-0"]?.intervalDays, 1)
        restored.recordAnswer(id: "lesson-test-0", selected: 1, correct: 0, prompt: "Question?", options: ["Yes", "No"], explanation: "Yes.", level: "A1", source: "Lesson")
        XCTAssertEqual(restored.state.reviewItems["question-lesson-test-0"]?.dueAt, start.addingTimeInterval(86400))
        restored.markReviewed(id: "question-lesson-test-0", remembered: false, now: start)
        XCTAssertEqual(restored.state.reviewItems["question-lesson-test-0"]?.dueAt, start)
        restored.togglePhrase(id: "phrase-test", prompt: "Guten Tag", answer: "Hello", level: "A1", source: "Lesson")
        XCTAssertEqual(restored.state.reviewItems["phrase-test"]?.kind, .phrase)
        restored.togglePhrase(id: "phrase-test", prompt: "Guten Tag", answer: "Hello", level: "A1", source: "Lesson")
        XCTAssertNil(restored.state.reviewItems["phrase-test"])
    }

    func testImportRejectsInvalidBackupAndPreservesOldFile() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        let url = dir.appendingPathComponent("progress.json")
        let store = StudyStore(url: url)
        store.state.level = "A2"
        let original = try Data(contentsOf: url)
        XCTAssertThrowsError(try store.importBackup(Data("{}".utf8)))
        XCTAssertEqual(try Data(contentsOf: url), original)
        var replacement = SavedStudy()
        replacement.level = "A1"
        try store.importBackup(JSONEncoder().encode(replacement))
        XCTAssertEqual(store.state.level, "A1")
        let backups = try FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil).filter { $0.lastPathComponent.hasPrefix("progress-before-import-") }
        XCTAssertEqual(backups.count, 1)
        XCTAssertEqual(try Data(contentsOf: backups[0]), original)
    }
}
