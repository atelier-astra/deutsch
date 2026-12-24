import SwiftUI

// Small, joined controls and ruled ledgers follow the same visual grammar as Luster.
private struct LearningIndexCell: View {
    let label: String
    let value: String
    let palette: StudioPalette
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label.uppercased()).font(.system(size: 9, weight: .semibold, design: .monospaced)).tracking(0.7).foregroundStyle(palette.inkTertiary)
            Text(value).font(.system(size: 12, weight: .medium, design: .monospaced)).foregroundStyle(palette.inkPrimary)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 13).padding(.vertical, 10)
    }
}

private struct LearningIndex: View {
    let items: [(String, String)]
    let palette: StudioPalette
    var body: some View {
        HStack(spacing: 0) {
            ForEach(items.indices, id: \.self) { index in
                if index > 0 { Rectangle().fill(palette.hairline).frame(width: 0.75) }
                LearningIndexCell(label: items[index].0, value: items[index].1, palette: palette)
            }
        }.fixedSize(horizontal: false, vertical: true)
            .background(palette.surfaceSubtle, in: RoundedRectangle(cornerRadius: 6))
            .overlay(RoundedRectangle(cornerRadius: 6).stroke(palette.hairlineStrong, lineWidth: 0.75))
            .accessibilityElement(children: .contain)
    }
}

struct LevelPicker: View {
    let palette: StudioPalette
    @EnvironmentObject var store: StudyStore
    var body: some View {
        HStack(spacing: 0) {
            ForEach(["A1", "A2"], id: \.self) { level in
                Button { store.state.level = level } label: {
                    Text(level + (level == "A1" ? "  Beginner" : "  Elementary"))
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(store.state.level == level ? palette.ctaInk : palette.inkSecondary)
                        .padding(.horizontal, 14).padding(.vertical, 7)
                        .background(store.state.level == level ? palette.ctaFill : Color.clear)
                        .contentShape(Rectangle())
                }.buttonStyle(.plain).studyFocus(palette)
                    .accessibilityLabel("\(level), \(level == "A1" ? "Beginner" : "Elementary")")
                    .accessibilityAddTraits(store.state.level == level ? .isSelected : [])
            }
        }.clipShape(RoundedRectangle(cornerRadius: 6))
            .overlay(RoundedRectangle(cornerRadius: 6).stroke(palette.hairlineStrong, lineWidth: 0.75))
    }
}

private struct LearningAudioButton: View {
    let text: String
    let label: String
    let palette: StudioPalette
    @EnvironmentObject private var store: StudyStore
    var body: some View {
        Button { store.speak(text) } label: {
            HStack(spacing: 4) { Image(systemName: "speaker.wave.2"); Text(label) }
                .font(.system(size: 10.5, weight: .medium)).foregroundStyle(palette.inkSecondary)
                .padding(.horizontal, 8).padding(.vertical, 5)
                .overlay(RoundedRectangle(cornerRadius: 5).stroke(palette.hairlineStrong, lineWidth: 0.75))
        }.buttonStyle(.plain).studyFocus(palette)
            .accessibilityLabel("Listen to \(text)")
            .help("Listen to device-generated German speech")
    }
}

struct BasicsView: View {
    let content: GuideContent
    let palette: StudioPalette
    @State private var selected = "alphabet"
    private var topic: GuideBasics? { content.basics.first(where: { $0.id == selected }) }
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            StudyHeader(eyebrow: "First steps · A1", title: "Start here.", subtitle: "A little German, one useful word at a time.", palette: palette)
                .padding(.horizontal, 28).padding(.top, 26).padding(.bottom, 14)
            StudyRule(palette: palette)
            if let topic {
                LearningIndex(items: [("Topics", "\(content.basics.count) guides"), ("Selected", topic.label), ("Practice", "\(topic.quiz.count) questions")], palette: palette)
                    .padding(.horizontal, 28).padding(.top, 16).padding(.bottom, 14)
                HStack(alignment: .top, spacing: 0) {
                    ScrollView(showsIndicators: false) {
                      VStack(alignment: .leading, spacing: 0) {
                        StudyEyebrow(text: "Beginner's guide", palette: palette).padding(.bottom, 9)
                        ForEach(content.basics.indices, id: \.self) { index in
                            let item = content.basics[index]
                            Button { selected = item.id } label: {
                                HStack(spacing: 8) {
                                    Text(String(format: "%02d", index + 1)).font(.system(size: 9.5, design: .monospaced)).foregroundStyle(palette.inkTertiary)
                                    Text(item.label).font(.system(size: 11.5, weight: selected == item.id ? .semibold : .regular)).foregroundStyle(selected == item.id ? palette.inkPrimary : palette.inkSecondary).lineLimit(2)
                                    Spacer(minLength: 0)
                                }.padding(.horizontal, 9).padding(.vertical, 9)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(selected == item.id ? palette.surfaceHover : Color.clear)
                                    .overlay(alignment: .leading) { if selected == item.id { Rectangle().fill(palette.amber).frame(width: 2) } }
                                    .contentShape(Rectangle())
                            }.buttonStyle(.plain).studyFocus(palette)
                                .accessibilityAddTraits(selected == item.id ? .isSelected : [])
                            StudyRule(palette: palette)
                        }
                      }.frame(maxWidth: .infinity, alignment: .leading)
                    }.frame(width: 180).padding(.leading, 28)
                    Rectangle().fill(palette.hairline).frame(width: 0.75).padding(.horizontal, 14)
                    ScrollView(showsIndicators: false) {
                      VStack(alignment: .leading, spacing: 12) {
                        StudyEyebrow(text: "A1  /  \(topic.label)", palette: palette)
                        Text(topic.label).font(.system(size: 23, design: .serif)).foregroundStyle(palette.inkPrimary)
                        Text(topic.intro).font(.system(size: 13)).fixedSize(horizontal: false, vertical: true)
                        Text(topic.tip).font(.system(size: 12.5, design: .serif)).italic().foregroundStyle(palette.inkSecondary).fixedSize(horizontal: false, vertical: true)
                        if topic.id == "words" {
                            StudyRule(palette: palette)
                            Text("Articles begin in A1").font(.system(size: 17, design: .serif))
                            Text("Learn der Tisch (masculine), die Lampe (feminine) and das Buch (neuter) with their articles. Gender is grammatical, and German nouns are capitalised.").font(.system(size: 12.5))
                            Text("In A1, masculine der becomes den for a direct object: Ich sehe den Mann. You will also meet dative phrases such as mit dem Bus. In A2, build on dative forms: Ich gebe der Frau das Buch. A noun’s gender stays the same when its article changes.").font(.system(size: 12.5))
                        }
                        ForEach(topic.groups.indices, id: \.self) { groupIndex in
                            let group = topic.groups[groupIndex]
                            VStack(alignment: .leading, spacing: 0) {
                                HStack { Text(group.title).font(.system(size: 16, design: .serif)); Spacer(); Text("\(group.rows.count) ENTRIES").font(.system(size: 9, design: .monospaced)).foregroundStyle(palette.inkTertiary) }.padding(.vertical, 9)
                                StudyRule(palette: palette)
                                ForEach(group.rows.indices, id: \.self) { index in
                                    let row = group.rows[index]
                                    if row.count >= 2 {
                                        HStack(alignment: .center, spacing: 10) {
                                            VStack(alignment: .leading, spacing: 3) {
                                                Text(row[0]).font(.system(size: 13, weight: .medium))
                                                Text(row[1]).font(.system(size: 11.5)).foregroundStyle(palette.inkSecondary).fixedSize(horizontal: false, vertical: true)
                                            }
                                            Spacer(minLength: 8)
                                            LearningAudioButton(text: row[0], label: topic.id == "alphabet" ? "Letter" : "Listen", palette: palette)
                                            if topic.id == "alphabet", let range = row[1].range(of: "example: ") {
                                                let example = row[1][range.upperBound...].prefix { $0 != ";" && $0 != "(" }.trimmingCharacters(in: .whitespaces)
                                                if !example.isEmpty { LearningAudioButton(text: example, label: "Example", palette: palette) }
                                            }
                                        }.padding(.vertical, 8)
                                        StudyRule(palette: palette)
                                    }
                                }
                            }
                        }
                        Text("Try it yourself").font(.system(size: 18, design: .serif)).padding(.top, 4)
                        ForEach(topic.quiz.indices, id: \.self) { index in
                            let question = topic.quiz[index]
                            StudyQuiz(id: "basic-\(topic.id)-\(index)", question: question.q, options: question.options, answer: question.answer, explanation: question.explain, palette: palette, level: "A1", source: topic.label)
                            StudyRule(palette: palette)
                        }
                        Text("Audio uses your Mac’s German voice, when available.").font(.system(size: 11)).foregroundStyle(palette.inkSecondary)
                      }.frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.trailing, 28).padding(.bottom, 28)
                    }.id(topic.id)
                }.frame(maxHeight: .infinity, alignment: .top)
            }
        }.foregroundStyle(palette.inkPrimary)
    }
}

struct CourseView: View {
    let content: GuideContent
    let palette: StudioPalette
    @Binding var requestedLesson: String?
    @EnvironmentObject var store: StudyStore
    @State private var selectedLesson: String?
    @State private var stepIndex = 0
    @State private var search = ""
    var body: some View {
        StudyPage(palette: palette) {
            if let id = selectedLesson,
               let unit = content.course.first(where: { $0.lessons.contains(where: { $0.id == id }) }),
               let lesson = unit.lessons.first(where: { $0.id == id }), !lesson.steps.isEmpty {
                let step = lesson.steps[min(stepIndex, lesson.steps.count - 1)]
                StudyButton(title: "← All lessons", palette: palette) { selectedLesson = nil; stepIndex = 0 }
                StudyHeader(eyebrow: "\(unit.number) / \(unit.title) · \(unit.level)", title: lesson.title, subtitle: lesson.desc, palette: palette)
                StudyRule(palette: palette)
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 8) {
                        StudyEyebrow(text: "Say it in German · \(step.tag)", palette: palette)
                        Text(step.de).font(.system(size: 27, design: .serif))
                        Text(step.en).foregroundStyle(palette.inkSecondary)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 8) {
                        SpeakButton(text: step.de, palette: palette)
                        let phraseID = "phrase-\(lesson.id)-\(stepIndex)"
                        StudyButton(title: store.state.reviewItems[phraseID] == nil ? "Save phrase" : "Saved ✓", palette: palette) {
                            store.togglePhrase(id: phraseID, prompt: step.en, answer: step.de, level: unit.level, source: lesson.title)
                        }
                    }
                }.padding(.vertical, 8)
                StudyRule(palette: palette)
                HStack(spacing: 0) {
                    ForEach(lesson.steps.indices, id: \.self) { index in
                        Button { stepIndex = index } label: {
                            HStack(spacing: 6) {
                                Text(String(format: "%02d", index + 1)).font(.system(size: 9.5, design: .monospaced))
                                Text(lesson.steps[index].title).font(.system(size: 11, weight: .medium)).lineLimit(1)
                            }.foregroundStyle(stepIndex == index ? palette.ctaInk : palette.inkSecondary)
                                .padding(.horizontal, 10).padding(.vertical, 8)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(stepIndex == index ? palette.ctaFill : Color.clear).contentShape(Rectangle())
                        }.buttonStyle(.plain).studyFocus(palette)
                            .accessibilityAddTraits(stepIndex == index ? .isSelected : [])
                        if index < lesson.steps.count - 1 { Rectangle().fill(palette.hairline).frame(width: 0.75) }
                    }
                }.fixedSize(horizontal: false, vertical: true)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(palette.hairlineStrong, lineWidth: 0.75))
                StudyEyebrow(text: "Step \(stepIndex + 1) of \(lesson.steps.count)", palette: palette)
                Text(step.title).font(.system(size: 22, design: .serif))
                Text(step.explain).fixedSize(horizontal: false, vertical: true)
                Text(step.tip).font(.system(size: 13, design: .serif)).italic().foregroundStyle(palette.inkSecondary).fixedSize(horizontal: false, vertical: true)
                StudyQuiz(id: "lesson-\(lesson.id)-\(stepIndex)", question: step.q, options: step.options, answer: step.answer, explanation: step.feedback, palette: palette, level: unit.level, source: lesson.title)
                HStack {
                    if stepIndex > 0 { StudyButton(title: "← Back", palette: palette) { stepIndex -= 1 } }
                    Spacer()
                    if stepIndex + 1 < lesson.steps.count {
                        StudyButton(title: "Next step →", palette: palette, primary: true) { stepIndex += 1 }
                    } else {
                        StudyButton(title: store.state.completed.contains(lesson.id) ? "Completed ✓" : "Mark complete", palette: palette, primary: true) {
                            if store.state.completed.contains(lesson.id) { store.state.completed.remove(lesson.id) } else { store.state.completed.insert(lesson.id) }
                        }
                    }
                }
                if let note = content.notes[lesson.id] {
                    StudyRule(palette: palette)
                    Text("Let’s understand it.").font(.system(size: 22, design: .serif))
                    Text(note.goal).foregroundStyle(palette.inkSecondary)
                    ForEach(note.blocks.indices, id: \.self) { i in
                        let block = note.blocks[i]
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(block.indices, id: \.self) { j in Text(block[j]).font(.system(size: 13, weight: j == 0 || j == 2 ? .medium : .regular)) }
                        }
                    }
                    if !note.words.isEmpty {
                        StudyRule(palette: palette)
                        StudyEyebrow(text: "Useful words", palette: palette)
                        ForEach(note.words.indices, id: \.self) { i in
                            let word = note.words[i]
                            if word.count >= 2 {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(word[0]).font(.system(size: 14, weight: .medium))
                                        Text(word[1]).font(.system(size: 12)).foregroundStyle(palette.inkSecondary)
                                    }
                                    Spacer()
                                    SpeakButton(text: word[0], palette: palette)
                                }.padding(.vertical, 4)
                            }
                        }
                    }
                    Text(note.mistake).font(.system(size: 13, design: .serif)).italic().foregroundStyle(palette.inkSecondary)
                    Text(note.task)
                    DisclosureGroup("One possible answer") { Text(note.model).frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 8) }.focusEffectDisabled()
                }
            } else {
                StudyHeader(eyebrow: "Your learning path", title: "Your course.", subtitle: "Choose a lesson and take it one step at a time.", palette: palette)
                let total = content.course.flatMap(\.lessons).count
                let levelUnits = content.course.filter { $0.level == store.state.level }
                let levelLessons = levelUnits.flatMap(\.lessons)
                let completed = levelLessons.filter { store.state.completed.contains($0.id) }.count
                LearningIndex(items: [("Progress", "\(store.state.completed.count) / \(total) lessons"), ("Current level", store.state.level), ("Level complete", "\(completed) / \(levelLessons.count)"), ("Units", "\(levelUnits.count)")], palette: palette)
                HStack { LevelPicker(palette: palette); Spacer() }
                TextField("Search lessons", text: $search).textFieldStyle(.plain).padding(10).background(palette.surfaceSubtle, in: RoundedRectangle(cornerRadius: 6)).studyFocus(palette)
                ForEach(content.course.filter { $0.level == store.state.level }, id: \.id) { unit in
                    let lessons = unit.lessons.filter { search.isEmpty || $0.title.localizedCaseInsensitiveContains(search) || $0.desc.localizedCaseInsensitiveContains(search) }
                    if !lessons.isEmpty {
                        StudyRule(palette: palette)
                        StudyEyebrow(text: "Unit \(unit.number) · \(unit.level)", palette: palette)
                        Text(unit.title).font(.system(size: 21, design: .serif))
                        ForEach(lessons, id: \.id) { lesson in
                            Button { selectedLesson = lesson.id; stepIndex = 0 } label: {
                                HStack {
                                    Image(systemName: store.state.completed.contains(lesson.id) ? "checkmark.circle.fill" : "circle").foregroundStyle(store.state.completed.contains(lesson.id) ? palette.sage : palette.inkTertiary)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(lesson.title).font(.system(size: 14, weight: .medium))
                                        Text(lesson.desc).font(.system(size: 12)).foregroundStyle(palette.inkSecondary)
                                    }
                                    Spacer()
                                    Text("\(lesson.duration) MIN").font(.system(size: 10, design: .monospaced)).foregroundStyle(palette.inkTertiary)
                                    Image(systemName: "chevron.right").foregroundStyle(palette.inkTertiary)
                                }.padding(.vertical, 8).contentShape(Rectangle())
                            }.buttonStyle(.plain).studyFocus(palette)
                            StudyRule(palette: palette)
                        }
                    }
                }
            }
        }
        .onAppear {
            if let requestedLesson,
               let unit = content.course.first(where: { $0.lessons.contains(where: { $0.id == requestedLesson }) }),
               let lesson = unit.lessons.first(where: { $0.id == requestedLesson }) {
                selectedLesson = requestedLesson
                stepIndex = requestedLesson == store.state.lastLesson ? min(store.state.lastLessonStep, max(0, lesson.steps.count - 1)) : 0
                store.state.level = unit.level
                self.requestedLesson = nil
            }
        }
        .onChange(of: selectedLesson) { _, id in
            if let id { store.state.lastLesson = id; store.state.lastLessonStep = stepIndex }
        }
        .onChange(of: stepIndex) { _, index in
            if selectedLesson != nil { store.state.lastLessonStep = index }
        }
    }
}

private struct PracticeItem {
    let id: String
    let lesson: String
    let level: String
    let step: GuideStep
}

struct PracticeView: View {
    let content: GuideContent
    let palette: StudioPalette
    @EnvironmentObject var store: StudyStore
    @State private var pool: [PracticeItem] = []
    @State private var index = 0
    @State private var choice: Int?
    @State private var score = 0
    func reset() {
        pool = Array(content.course.filter { $0.level == store.state.level }.flatMap { unit in
            unit.lessons.flatMap { lesson in
                lesson.steps.enumerated().map { i, step in PracticeItem(id: "practice-\(lesson.id)-\(i)", lesson: lesson.title, level: unit.level, step: step) }
            }
        }.shuffled().prefix(10))
        index = 0; choice = nil; score = 0
    }
    var body: some View {
        StudyPage(palette: palette) {
            StudyHeader(eyebrow: "Time to practice", title: "Make it stick.", subtitle: "Try ten questions from your selected level.", palette: palette)
            LevelPicker(palette: palette).onChange(of: store.state.level) { _, _ in reset() }
            StudyRule(palette: palette)
            if index < pool.count {
                let practice = pool[index]
                let item = practice.step
                StudyEyebrow(text: "Question \(index + 1) / \(pool.count)", palette: palette)
                Text(item.q).font(.system(size: 21, design: .serif))
                Text(item.de).foregroundStyle(palette.inkSecondary)
                ForEach(item.options.indices, id: \.self) { i in
                    Button {
                        guard choice == nil else { return }
                        choice = i
                        store.recordAnswer(id: practice.id, selected: i, correct: item.answer, prompt: item.q, options: item.options, explanation: item.feedback, level: practice.level, source: practice.lesson)
                        if i == item.answer { score += 1 }
                    } label: {
                        HStack { Image(systemName: choice == i ? "largecircle.fill.circle" : "circle"); Text(item.options[i]); Spacer() }.padding(.vertical, 7).contentShape(Rectangle())
                    }.buttonStyle(.plain).studyFocus(palette)
                }
                if let choice {
                    Text("\(choice == item.answer ? "Correct." : "Not quite.") \(item.feedback)").foregroundStyle(palette.inkSecondary)
                    StudyButton(title: index + 1 == pool.count ? "See results →" : "Next question →", palette: palette, primary: true) { index += 1; self.choice = nil }
                }
            } else if !pool.isEmpty {
                Text("Gut gemacht!").font(.system(size: 23, design: .serif))
                Text("You answered \(score) out of \(pool.count) correctly.")
                StudyButton(title: "Practice again", palette: palette, primary: true, action: reset)
            }
        }.onAppear { if pool.isEmpty { reset() } }
    }
}

struct PhrasebookView: View {
    let content: GuideContent
    let palette: StudioPalette
    @EnvironmentObject var store: StudyStore
    var body: some View {
        StudyPage(palette: palette) {
            StudyHeader(eyebrow: "Phrasebook", title: "Words worth keeping.", subtitle: "Useful examples from every lesson. Listen and repeat.", palette: palette)
            LevelPicker(palette: palette)
            ForEach(content.course.filter { $0.level == store.state.level }, id: \.id) { unit in
                StudyRule(palette: palette)
                Text(unit.title).font(.system(size: 21, design: .serif))
                ForEach(unit.lessons, id: \.id) { lesson in
                    ForEach(lesson.steps.indices, id: \.self) { i in
                        let step = lesson.steps[i]
                        HStack {
                            VStack(alignment: .leading, spacing: 4) { Text(step.de).font(.system(size: 15, weight: .medium)); Text(step.en).font(.system(size: 12)).foregroundStyle(palette.inkSecondary) }
                            Spacer()
                            SpeakButton(text: step.de, palette: palette)
                            let phraseID = "phrase-\(lesson.id)-\(i)"
                            StudyButton(title: store.state.reviewItems[phraseID] == nil ? "Save" : "Saved ✓", palette: palette) {
                                store.togglePhrase(id: phraseID, prompt: step.en, answer: step.de, level: unit.level, source: lesson.title)
                            }
                        }.padding(.vertical, 4)
                        StudyRule(palette: palette)
                    }
                }
            }
        }
    }
}
