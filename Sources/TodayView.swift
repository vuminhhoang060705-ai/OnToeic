import SwiftUI

struct TodayView: View {
    @EnvironmentObject var store: Store
    @AppStorage("examDate") private var examDate: Double = 0
    @AppStorage("targetScore") private var target = 600
    @AppStorage("dailyNew") private var dailyNew = 10
    @State private var showDatePicker = false

    private var daysLeft: Int? { daysUntil(examDate) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    countdownCard
                    streakCard
                    tasksCard
                    phaseCard
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Hôm nay")
            .sheet(isPresented: $showDatePicker) { ExamDateSheet() }
        }
    }

    // MARK: Đếm ngược

    private var countdownCard: some View {
        HStack(spacing: 14) {
            Image(systemName: "flag.checkered")
                .font(.title)
                .foregroundStyle(.indigo)
                .frame(width: 44)
            VStack(alignment: .leading, spacing: 4) {
                if let d = daysLeft {
                    if d > 0 {
                        Text("Còn **\(d) ngày** đến ngày thi")
                            .font(.title3)
                    } else if d == 0 {
                        Text("Hôm nay là ngày thi. Cố lên! 💪")
                            .font(.title3.weight(.semibold))
                    } else {
                        Text("Ngày thi đã qua")
                            .font(.title3.weight(.semibold))
                    }
                    Text("Mục tiêu: \(target) điểm · Thi ngày \(fmtDate(Date(timeIntervalSince1970: examDate)))")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    Text("Chưa đặt ngày thi")
                        .font(.title3.weight(.semibold))
                    Text("Đặt ngày thi để app chia lộ trình cho bạn.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
            Button(daysLeft == nil ? "Đặt" : "Sửa") { showDatePicker = true }
                .glassButton()
        }
        .cardStyle()
    }

    // MARK: Chuỗi ngày

    private var streakCard: some View {
        HStack(spacing: 14) {
            Text(store.streak > 0 ? "🔥" : "🌱")
                .font(.largeTitle)
                .frame(width: 44)
            VStack(alignment: .leading, spacing: 4) {
                Text(store.streak > 0 ? "\(store.streak) ngày học liên tiếp" : "Bắt đầu chuỗi ngày học")
                    .font(.headline)
                Text(store.studiedToday ? "Hôm nay bạn đã học rồi, giỏi lắm!" : "Hôm nay chưa học, làm một bài nhỏ nhé.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            VStack(spacing: 2) {
                Text("\(store.learnedCount)")
                    .font(.title2.bold().monospacedDigit())
                Text("từ đã học")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .cardStyle()
    }

    // MARK: Việc hôm nay

    private var tasksCard: some View {
        let newLeft = max(0, dailyNew - store.newWordsToday)
        let newWords = store.unseenWords(limit: newLeft)
        let due = store.dueWords()
        let wrong = store.wrongGrammar
        let allNewDone = store.unseenWords(limit: 1).isEmpty

        return VStack(alignment: .leading, spacing: 12) {
            Text("Việc hôm nay")
                .font(.headline)

            NavigationLink {
                StudySessionView(title: "Từ mới hôm nay", words: newWords)
            } label: {
                TaskRow(icon: "sparkles", color: .orange, title: "Học từ mới",
                        detail: allNewDone ? "Bạn đã học hết kho từ vựng 🎉"
                            : newLeft > 0 ? "Còn \(newLeft)/\(dailyNew) từ cho hôm nay"
                            : "Đã xong \(dailyNew) từ hôm nay 🎉",
                        done: newLeft == 0 || allNewDone)
            }
            .disabled(newWords.isEmpty)

            NavigationLink {
                StudySessionView(title: "Ôn tập", words: due)
            } label: {
                TaskRow(icon: "arrow.triangle.2.circlepath", color: .blue, title: "Ôn từ đến hạn",
                        detail: due.isEmpty ? "Không có từ nào cần ôn lúc này" : "\(due.count) từ cần ôn",
                        done: due.isEmpty && store.learnedCount > 0)
            }
            .disabled(due.isEmpty)

            NavigationLink {
                QuizSessionView(title: "Luyện Part 5",
                                questions: QuizMaker.grammar(Array(Grammar.allQuestions.shuffled().prefix(10))),
                                kind: .grammar, lessonID: nil)
            } label: {
                TaskRow(icon: "pencil.and.list.clipboard", color: .purple, title: "Làm 10 câu ngữ pháp",
                        detail: "Trộn ngẫu nhiên từ 10 bài, giống Part 5", done: false)
            }

            if !wrong.isEmpty {
                NavigationLink {
                    QuizSessionView(title: "Sổ câu sai", questions: QuizMaker.grammar(wrong.shuffled()),
                                    kind: .grammar, lessonID: nil)
                } label: {
                    TaskRow(icon: "exclamationmark.bubble.fill", color: .red, title: "Làm lại câu sai",
                            detail: "\(wrong.count) câu bạn từng làm sai", done: false)
                }
            }
        }
        .buttonStyle(.plain)
        .cardStyle()
    }

    // MARK: Giai đoạn hiện tại

    private var phaseCard: some View {
        let p = Roadmap.phases[Roadmap.current(daysLeft: daysLeft)]
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: p.icon).foregroundStyle(p.color)
                Text(p.title).font(.headline)
                Spacer()
                Pill(text: p.when, color: p.color)
            }
            ForEach(p.tips, id: \.self) { t in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "checkmark.circle")
                        .foregroundStyle(p.color)
                        .font(.subheadline)
                    Text(t).font(.subheadline)
                }
            }
        }
        .cardStyle()
    }
}

struct TaskRow: View {
    let icon: String
    let color: Color
    let title: String
    let detail: String
    let done: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: done ? "checkmark.circle.fill" : icon)
                .font(.title3)
                .foregroundStyle(done ? .green : color)
                .frame(width: 40, height: 40)
                .background((done ? Color.green : color).opacity(0.15), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.body.weight(.semibold))
                Text(detail).font(.caption).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .contentShape(Rectangle())
    }
}

struct ExamDateSheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("examDate") private var examDate: Double = 0
    @AppStorage("targetScore") private var target = 600
    @State private var date = Calendar.current.date(byAdding: .month, value: 4, to: Date()) ?? Date()

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker("Ngày thi", selection: $date, in: Date()..., displayedComponents: .date)
                        .datePickerStyle(.graphical)
                }
                Section("Điểm mục tiêu") {
                    Stepper("\(target) điểm", value: $target, in: 300...990, step: 50)
                }
                if examDate > 0 {
                    Section {
                        Button("Xoá ngày thi", role: .destructive) {
                            examDate = 0
                            dismiss()
                        }
                    }
                }
            }
            .navigationTitle("Ngày thi")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Huỷ") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Lưu") {
                        examDate = Calendar.current.startOfDay(for: date).timeIntervalSince1970
                        dismiss()
                    }
                }
            }
            .onAppear {
                if examDate > 0 { date = Date(timeIntervalSince1970: examDate) }
            }
        }
    }
}
