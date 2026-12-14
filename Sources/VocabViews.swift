import SwiftUI

struct VocabHomeView: View {
    @EnvironmentObject var store: Store
    @State private var query = ""
    @State private var selected: Word?

    private var results: [Word] {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !q.isEmpty else { return [] }
        return Vocab.all.filter { $0.word.lowercased().contains(q) || $0.meaning.lowercased().contains(q) }
    }

    var body: some View {
        NavigationStack {
            List {
                if query.isEmpty {
                    Section {
                        overview
                    }
                    Section("Chủ đề TOEIC") {
                        ForEach(Vocab.topics) { t in
                            NavigationLink {
                                TopicDetailView(topic: t)
                            } label: {
                                TopicRow(topic: t)
                            }
                        }
                    }
                } else {
                    Section("\(results.count) kết quả") {
                        ForEach(results) { w in
                            Button { selected = w } label: { WordRow(word: w) }
                                .buttonStyle(.plain)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Từ vựng")
            .searchable(text: $query, prompt: "Tìm từ tiếng Anh hoặc nghĩa")
            .sheet(item: $selected) { w in WordDetailSheet(word: w) }
        }
    }

    private var overview: some View {
        let total = Vocab.all.count
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                StatBlock(value: "\(store.learnedCount)", label: "đã học", color: .orange)
                StatBlock(value: "\(store.masteredCount)", label: "đã thuộc", color: .green)
                StatBlock(value: "\(total)", label: "tổng số từ", color: .indigo)
            }
            ProgressView(value: Double(store.learnedCount), total: Double(max(total, 1)))
                .tint(.orange)
            Text("Từ \"Đã thuộc\" là từ bạn nhớ được từ 3 tuần trở lên.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

struct StatBlock: View {
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.title2.bold().monospacedDigit())
                .foregroundStyle(color)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct TopicRow: View {
    @EnvironmentObject var store: Store
    let topic: Topic

    var body: some View {
        let learned = store.learnedWords(in: topic).count
        let due = store.dueWords(in: topic).count
        return HStack(spacing: 12) {
            Image(systemName: topic.icon)
                .font(.title3)
                .foregroundStyle(.white)
                .frame(width: 42, height: 42)
                .background(topic.color.gradient, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text(topic.title).font(.body.weight(.semibold))
                    if due > 0 { Pill(text: "\(due) cần ôn", color: .blue) }
                }
                ProgressView(value: Double(learned), total: Double(max(topic.words.count, 1)))
                    .tint(topic.color)
                Text("\(learned)/\(topic.words.count) từ")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct WordRow: View {
    @EnvironmentObject var store: Store
    let word: Word

    var body: some View {
        let st = store.status(word)
        return HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(word.word).font(.body.weight(.semibold))
                    Text(word.pos).font(.caption.italic()).foregroundStyle(.secondary)
                }
                Text(word.meaning)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            Spacer(minLength: 0)
            Pill(text: st.label, color: st.color)
        }
        .contentShape(Rectangle())
    }
}

struct TopicDetailView: View {
    @EnvironmentObject var store: Store
    let topic: Topic
    @State private var selected: Word?

    var body: some View {
        let unseen = store.unseenWords(in: topic, limit: 10)
        let due = store.dueWords(in: topic)
        let learned = store.learnedWords(in: topic)
        let quizPool = learned.count >= 4 ? learned : topic.words

        return List {
            Section {
                NavigationLink {
                    StudySessionView(title: topic.title, words: unseen)
                } label: {
                    TaskRow(icon: "sparkles", color: .orange, title: "Học từ mới",
                            detail: unseen.isEmpty ? "Đã học hết chủ đề này 🎉" : "\(unseen.count) từ tiếp theo",
                            done: unseen.isEmpty)
                }
                .disabled(unseen.isEmpty)

                NavigationLink {
                    StudySessionView(title: "Ôn · \(topic.title)", words: due)
                } label: {
                    TaskRow(icon: "arrow.triangle.2.circlepath", color: .blue, title: "Ôn tập",
                            detail: due.isEmpty ? "Chưa có từ đến hạn" : "\(due.count) từ cần ôn",
                            done: due.isEmpty && !learned.isEmpty)
                }
                .disabled(due.isEmpty)

                NavigationLink {
                    QuizSessionView(title: "Trắc nghiệm · \(topic.title)",
                                    questions: QuizMaker.vocab(quizPool), kind: .vocab, lessonID: nil)
                } label: {
                    TaskRow(icon: "checklist", color: .purple, title: "Trắc nghiệm 10 câu",
                            detail: learned.count >= 4 ? "Từ những từ bạn đã học" : "Từ toàn bộ chủ đề",
                            done: false)
                }
            }

            Section("\(topic.words.count) từ") {
                ForEach(topic.words) { w in
                    Button { selected = w } label: { WordRow(word: w) }
                        .buttonStyle(.plain)
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(topic.title)
        .sheet(item: $selected) { w in WordDetailSheet(word: w) }
    }
}

struct WordDetailSheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    let word: Word

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(word.word)
                                .font(.system(size: 34, weight: .bold, design: .rounded))
                            Spacer()
                            SpeakButton(text: word.word, size: .title2)
                        }
                        HStack(spacing: 8) {
                            Text(word.ipa).foregroundStyle(.secondary)
                            Text(word.pos).italic().foregroundStyle(.secondary)
                            let st = store.status(word)
                            Pill(text: st.label, color: st.color)
                        }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Nghĩa").font(.caption).foregroundStyle(.secondary)
                        Text(word.meaning).font(.title3.weight(.semibold))
                    }
                    .cardStyle()

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Ví dụ").font(.caption).foregroundStyle(.secondary)
                            Spacer()
                            SpeakButton(text: word.example, size: .body)
                        }
                        Text(word.example).font(.body.italic())
                        Text(word.exampleVi).font(.subheadline).foregroundStyle(.secondary)
                    }
                    .cardStyle()

                    if let c = store.card(word) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Lịch ôn").font(.caption).foregroundStyle(.secondary)
                            Text(c.due <= Date() ? "Cần ôn ngay" : "Ôn lại vào \(fmtDate(c.due))")
                                .font(.subheadline.weight(.semibold))
                            Text("Đã nhớ liên tục \(c.reps) lần · quên \(c.lapses) lần")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .cardStyle()
                    }
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Đóng") { dismiss() } }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
