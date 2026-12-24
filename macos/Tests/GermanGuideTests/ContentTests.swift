import XCTest
@testable import GermanGuide

final class ContentTests: XCTestCase {
    func testBundledGuideContainsEverySourceSection() throws {
        let guide = try GuideContent.load()
        XCTAssertEqual(guide.course.count, 6)
        let lessons = guide.course.flatMap(\.lessons)
        XCTAssertEqual(lessons.count, 24)
        XCTAssertTrue(lessons.allSatisfy { guide.notes[$0.id] != nil && !$0.steps.isEmpty })
        XCTAssertEqual(guide.basics.count, 7)
        XCTAssertEqual(guide.listening.values.flatMap { $0 }.count, 12)
        for level in ["A1", "A2"] {
            XCTAssertNotNil(guide.exam[level])
            for paper in [guide.mock, guide.mock2] {
                for section in ["reading", "listening"] {
                    XCTAssertFalse(paper[level]?[section]?.isEmpty ?? true)
                }
            }
            for prompts in [guide.writing, guide.writing2, guide.speaking, guide.speaking2] {
                XCTAssertFalse(prompts[level]?.isEmpty ?? true)
            }
        }
    }
}
