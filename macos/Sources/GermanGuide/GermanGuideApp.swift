import SwiftUI

@main struct GermanGuideApp: App {
    @StateObject private var store = StudyStore()
    @State private var selection = "today"
    @State private var requestedLesson: String?
    @State private var practiceMode = "recall"
    private let loaded: Result<(GuideContent, Data), Error> = Result { (try GuideContent.load(), try GuideContent.rawData()) }
    private let items = [
        StudioNavItem(id: "today", title: "Today", symbol: "sun.max"),
        StudioNavItem(id: "basics", title: "Start here", symbol: "sparkles"),
        StudioNavItem(id: "course", title: "Course", symbol: "book.closed"),
        StudioNavItem(id: "practice", title: "Practice", symbol: "checkmark.circle"),
        StudioNavItem(id: "review", title: "Review", symbol: "arrow.triangle.2.circlepath"),
        StudioNavItem(id: "exam", title: "Exam preparation", symbol: "list.clipboard"),
        StudioNavItem(id: "mock", title: "Mock exams", symbol: "doc.text"),
        StudioNavItem(id: "phrases", title: "Phrasebook", symbol: "text.book.closed"),
        StudioNavItem(id: "reference", title: "Reference", symbol: "bookmark"),
        StudioNavItem(id: "audio", title: "Audio", symbol: "speaker.wave.2"),
        StudioNavItem(id: "data", title: "Backup", symbol: "externaldrive")
    ]
    var body: some Scene {
        WindowGroup("German, little by little") {
            StudioShell(selection: $selection, items: items) { selection, palette in
                Group {
                    switch loaded {
                    case .failure(let error):
                        StudyPage(palette: palette) {
                            StudyHeader(eyebrow: "Content unavailable", title: "The guide could not open.", subtitle: error.localizedDescription, palette: palette)
                        }
                    case .success(let pair):
                        let (content, data) = pair
                        switch selection {
                        case "today": TodayView(content: content, palette: palette, openCourse: { id in requestedLesson = id; self.selection = "course" }, openPractice: { practiceMode = "recall"; self.selection = "practice" }, openReview: { self.selection = "review" })
                        case "course": CourseView(content: content, palette: palette, requestedLesson: $requestedLesson)
                        case "practice": PracticeHubView(content: content, palette: palette, mode: $practiceMode)
                        case "review": ReviewView(content: content, palette: palette)
                        case "exam": ExamPreparationView(data: data, level: $store.state.level, answers: $store.state.answers, drafts: $store.state.drafts, palette: palette, speak: { store.speak($0) })
                        case "mock": MockExamsView(data: data, level: $store.state.level, answers: $store.state.answers, drafts: $store.state.drafts, timers: $store.state.timers, palette: palette, speak: { store.speak($0) })
                        case "phrases": PhrasebookView(content: content, palette: palette)
                        case "reference": ReferenceView(palette: palette)
                        case "audio": AudioView(palette: palette)
                        case "data": DataManagementView(palette: palette)
                        default: BasicsView(content: content, palette: palette)
                        }
                    }
                }
                .overlay(alignment: .bottom) {
                    if let error = store.error {
                        Text(error).font(.system(size: 12)).padding(12).background(palette.surfaceElevated, in: RoundedRectangle(cornerRadius: 8)).overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.hairlineStrong)).padding()
                    }
                }
            }.environmentObject(store)
        }.windowStyle(.hiddenTitleBar).defaultSize(width: 1000, height: 700)
    }
}
