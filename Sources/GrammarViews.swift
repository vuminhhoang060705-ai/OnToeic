import SwiftUI

struct GrammarHomeView: View {
    @EnvironmentObject var store: Store

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink {
                        QuizSessionView(title: "Luyện Part 5",
                                        questions: QuizMaker.grammar(Array(Grammar.allQuestions.shuffled().prefix(10))),
                                        kind: .grammar, lessonID: nil)
                    } label: {
                        TaskRow(icon: "shuffle", color: .purple, title: "Trộn 10 câu ngẫu nhiên",
                                detail: "Lấy từ cả 10 bài, giống Part 5", done: false)
                    }
                    let wrong = store.wrongGrammar
                    NavigationLink {
                        QuizSessionView(title: "Sổ câu sai", questions: QuizMaker.grammar(wrong.shuffled()),
                                        kind: .grammar, lessonID: nil)
                    } label: {
                        TaskRow(icon: "exclamationmark.bubble.fill", color: .red, title: "Sổ câu sai",
                                detail: wrong.isEmpty ? "Chưa có câu sai nào" : "\(wrong.count) câu cần làm lại",
                                done: false)
                    }
                    .disabled(wrong.isEmpty)
                } header: {
                    Text("Luyện tập")
                } footer: {
                    Text("Câu làm sai sẽ tự vào Sổ câu sai. Khi làm lại đúng, câu đó tự được xoá khỏi sổ.")
                }

                Section("Bài học cho người mới") {
                    ForEach(Array(Grammar.lessons.enumerated()), id: \.element.id) { i, l in
                        NavigationLink {
                            LessonDetailView(lesson: l)
                        } label: {
                            LessonRow(number: i + 1, lesson: l, best: store.lessonBest[l.id])
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Ngữ pháp")
        }
    }
}

struct LessonRow: View {
    let number: Int
    let lesson: Lesson
    let best: Int?

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: lesson.icon)
                .font(.headline)
                .foregroundStyle(.white)
                .frame(width: 40, height: 40)
                .background(lesson.color.gradient, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text("Bài \(number)").font(.caption).foregroundStyle(.secondary)
                Text(lesson.title).font(.body.weight(.semibold))
            }
            Spacer(minLength: 0)
            if let b = best {
                let full = b == lesson.questions.count
                Pill(text: "\(b)/\(lesson.questions.count)", color: full ? .green : .orange)
            }
        }
        .padding(.vertical, 2)
    }
}

struct LessonDetailView: View {
    @EnvironmentObject var store: Store
    let lesson: Lesson

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 14) {
                    Image(systemName: lesson.icon)
                        .font(.title2)
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background(lesson.color.gradient, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    Text(lesson.title).font(.title2.bold())
                }

                Text(lesson.intro)
                    .font(.body)
                    .foregroundStyle(.secondary)

                ForEach(lesson.sections) { s in
                    VStack(alignment: .leading, spacing: 10) {
                        Text(s.title).font(.headline).foregroundStyle(lesson.color)
                        richText(s.body)
                            .font(.subheadline)
                            .lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .cardStyle()
                }

                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "lightbulb.fill").foregroundStyle(.yellow)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Mẹo làm bài").font(.headline)
                        Text(lesson.tip).font(.subheadline)
                    }
                }
                .cardStyle(tint: Color.yellow.opacity(0.15))

                NavigationLink {
                    QuizSessionView(title: lesson.title, questions: QuizMaker.grammar(lesson.questions),
                                    kind: .grammar, lessonID: lesson.id)
                } label: {
                    Text("Làm \(lesson.questions.count) câu luyện tập")
                        .font(.body.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .glassButton(prominent: true)

                if let b = store.lessonBest[lesson.id] {
                    Text("Kết quả tốt nhất: \(b)/\(lesson.questions.count) câu đúng")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarTitleDisplayMode(.inline)
    }
}
