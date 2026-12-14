import SwiftUI

// MARK: - Học bằng thẻ (flashcard)

struct StudySessionView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @AppStorage("autoSpeak") private var autoSpeak = true

    let title: String
    @State private var queue: [Word]
    @State private var index = 0
    @State private var flipped = false
    @State private var stats: [Rating: Int] = [:]
    @State private var requeued: Set<String> = []

    init(title: String, words: [Word]) {
        self.title = title
        _queue = State(initialValue: words)
    }

    var body: some View {
        Group {
            if queue.isEmpty {
                EmptyHint(icon: "checkmark.seal.fill", title: "Không có từ nào",
                          message: "Phần này đã xong. Quay lại sau nhé!")
            } else if index >= queue.count {
                summary
            } else {
                session(queue[index])
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(.systemGroupedBackground))
    }

    private func session(_ w: Word) -> some View {
        VStack(spacing: 18) {
            VStack(spacing: 6) {
                ProgressView(value: Double(index), total: Double(queue.count))
                Text("\(index + 1) / \(queue.count)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }

            FlashCard(word: w, flipped: flipped)
                .onTapGesture { withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) { flipped.toggle() } }

            Spacer(minLength: 0)

            if flipped {
                VStack(spacing: 8) {
                    Text("Bạn nhớ từ này đến mức nào?")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 10) {
                        ForEach(Rating.allCases, id: \.self) { r in
                            Button { rate(w, r) } label: {
                                Text(r.label)
                                    .font(.body.weight(.semibold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .foregroundStyle(.white)
                                    .background(r.color.gradient, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            } else {
                Button {
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) { flipped = true }
                } label: {
                    Text("Lật thẻ xem nghĩa")
                        .font(.body.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .glassButton(prominent: true)
            }
        }
        .padding()
        .task(id: index) {
            if autoSpeak, index < queue.count { Speaker.shared.speak(queue[index].word) }
        }
    }

    private func rate(_ w: Word, _ r: Rating) {
        store.rate(w, r)
        stats[r, default: 0] += 1
        if r == .again && !requeued.contains(w.id) {
            queue.append(w)
            requeued.insert(w.id)
        }
        var t = Transaction()
        t.disablesAnimations = true
        withTransaction(t) {
            flipped = false
            index += 1
        }
    }

    private var summary: some View {
        VStack(spacing: 20) {
            Spacer()
            Text("🎉").font(.system(size: 72))
            Text("Hoàn thành!").font(.largeTitle.bold())
            Text("Bạn vừa ôn \(Set(queue.map(\.id)).count) từ.")
                .foregroundStyle(.secondary)
            HStack(spacing: 12) {
                ForEach(Rating.allCases, id: \.self) { r in
                    VStack(spacing: 4) {
                        Text("\(stats[r] ?? 0)").font(.title2.bold().monospacedDigit())
                        Text(r.label).font(.caption).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(r.color.opacity(0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
            }
            Text("Những từ bấm \"Quên\" hoặc \"Khó\" sẽ quay lại sớm để bạn ôn tiếp.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Spacer()
            Button {
                dismiss()
            } label: {
                Text("Xong").font(.body.weight(.semibold)).frame(maxWidth: .infinity).padding(.vertical, 6)
            }
            .glassButton(prominent: true)
        }
        .padding()
    }
}

struct FlashCard: View {
    let word: Word
    let flipped: Bool

    var body: some View {
        ZStack {
            front
                .opacity(flipped ? 0 : 1)
            back
                .opacity(flipped ? 1 : 0)
                .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
        }
        .padding(24)
        .frame(maxWidth: .infinity, minHeight: 340)
        .glassBackground(RoundedRectangle(cornerRadius: Radius.big, style: .continuous))
        .rotation3DEffect(.degrees(flipped ? 180 : 0), axis: (x: 0, y: 1, z: 0), perspective: 0.6)
    }

    private var front: some View {
        VStack(spacing: 14) {
            Pill(text: Vocab.topic(word.topicID)?.title ?? "", color: Vocab.topic(word.topicID)?.color ?? .gray)
            Text(word.word)
                .font(.system(size: 40, weight: .bold, design: .rounded))
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.5)
            Text(word.ipa)
                .font(.title3)
                .foregroundStyle(.secondary)
            Text(word.pos)
                .font(.subheadline.italic())
                .foregroundStyle(.secondary)
            SpeakButton(text: word.word, size: .title)
            Text("Chạm vào thẻ để lật")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
    }

    private var back: some View {
        VStack(spacing: 14) {
            HStack(spacing: 6) {
                Text(word.word).font(.headline)
                Text("(\(word.pos))").font(.subheadline.italic()).foregroundStyle(.secondary)
                SpeakButton(text: word.word, size: .body)
            }
            Text(word.meaning)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.6)
            Divider()
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .top) {
                    Text(word.example).font(.body.italic())
                    Spacer(minLength: 0)
                    SpeakButton(text: word.example, size: .body)
                }
                Text(word.exampleVi)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct EmptyHint: View {
    let icon: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text(title).font(.title3.bold())
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Trắc nghiệm

struct MCQ: Identifiable, Hashable {
    let id: String
    let prompt: String
    let hint: String?
    let options: [String]
    let answer: Int
    let explain: String
    let speak: String?
}

enum QuizKind { case grammar, vocab }

enum QuizMaker {
    static func grammar(_ qs: [GQuestion]) -> [MCQ] {
        qs.map {
            MCQ(id: $0.id, prompt: $0.text, hint: Grammar.lesson(of: $0.id)?.title,
                options: $0.options, answer: $0.answer, explain: $0.explain, speak: nil)
        }
    }

    /// Nửa số câu hỏi nghĩa tiếng Việt, nửa còn lại hỏi ngược từ tiếng Anh.
    static func vocab(_ words: [Word], count: Int = 10) -> [MCQ] {
        Array(words.shuffled().prefix(count)).enumerated().map { i, w in
            let others = Vocab.all.filter { $0.id != w.id && $0.meaning != w.meaning }
            let same = others.filter { $0.topicID == w.topicID }.shuffled()
            var picks = Array(same.prefix(3))
            if picks.count < 3 {
                let need = 3 - picks.count
                let chosen = Set(picks.map(\.id))
                let extra = others.filter { !chosen.contains($0.id) }.shuffled().prefix(need)
                picks.append(contentsOf: extra)
            }
            let reverse = i % 2 == 1
            var opts = (picks.map { reverse ? $0.word : $0.meaning }) + [reverse ? w.word : w.meaning]
            opts.shuffle()
            let correct = reverse ? w.word : w.meaning
            let explain = "\(w.word) \(w.ipa) (\(w.pos)): \(w.meaning)\n\(w.example)\n→ \(w.exampleVi)"
            return MCQ(id: w.id,
                       prompt: reverse ? w.meaning : w.word,
                       hint: reverse ? "Chọn từ tiếng Anh đúng nghĩa" : "\(w.ipa) · \(w.pos)",
                       options: opts,
                       answer: opts.firstIndex(of: correct) ?? 0,
                       explain: explain,
                       speak: reverse ? nil : w.word)
        }
    }
}

struct QuizSessionView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    let title: String
    let kind: QuizKind
    @State private var lessonID: String?
    @State private var questions: [MCQ]
    @State private var index = 0
    @State private var picked: Int?
    @State private var correct = 0
    @State private var wrong: [MCQ] = []

    init(title: String, questions: [MCQ], kind: QuizKind, lessonID: String?) {
        self.title = title
        self.kind = kind
        _questions = State(initialValue: questions)
        _lessonID = State(initialValue: lessonID)
    }

    var body: some View {
        Group {
            if questions.isEmpty {
                EmptyHint(icon: "questionmark.circle", title: "Chưa có câu hỏi",
                          message: "Hãy học vài từ trước rồi quay lại làm trắc nghiệm.")
            } else if index >= questions.count {
                summary
            } else {
                question(questions[index])
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(.systemGroupedBackground))
    }

    private func question(_ q: MCQ) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(spacing: 6) {
                    ProgressView(value: Double(index), total: Double(questions.count))
                    HStack {
                        Text("Câu \(index + 1) / \(questions.count)")
                        Spacer()
                        Text("Đúng \(correct)")
                    }
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 8) {
                    if let h = q.hint {
                        Text(h).font(.caption).foregroundStyle(.secondary)
                    }
                    HStack(alignment: .top) {
                        Text(q.prompt)
                            .font(kind == .vocab ? .title.bold() : .title3.weight(.medium))
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                        if let s = q.speak { SpeakButton(text: s) }
                    }
                }
                .cardStyle()

                ForEach(Array(q.options.enumerated()), id: \.offset) { i, opt in
                    OptionButton(letter: ["A", "B", "C", "D", "E"][min(i, 4)], text: opt,
                                 state: optionState(i, q)) {
                        pick(i, q)
                    }
                    .disabled(picked != nil)
                }

                if let p = picked {
                    let ok = p == q.answer
                    VStack(alignment: .leading, spacing: 8) {
                        Label(ok ? "Chính xác!" : "Chưa đúng. Đáp án: \(q.options[q.answer])",
                              systemImage: ok ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .font(.headline)
                            .foregroundStyle(ok ? .green : .red)
                        Text(q.explain)
                            .font(.subheadline)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .cardStyle(tint: (ok ? Color.green : Color.red).opacity(0.15))

                    Button {
                        picked = nil
                        index += 1
                        if index >= questions.count { finish() }
                    } label: {
                        Text(index + 1 >= questions.count ? "Xem kết quả" : "Câu tiếp theo")
                            .font(.body.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                    }
                    .glassButton(prominent: true)
                }
            }
            .padding()
        }
    }

    private func optionState(_ i: Int, _ q: MCQ) -> OptionButton.Look {
        guard let p = picked else { return .normal }
        if i == q.answer { return .correct }
        if i == p { return .wrong }
        return .dimmed
    }

    private func pick(_ i: Int, _ q: MCQ) {
        withAnimation(.easeOut(duration: 0.2)) { picked = i }
        let ok = i == q.answer
        if ok { correct += 1 } else { wrong.append(q) }
        switch kind {
        case .grammar: store.answered(grammar: q.id, correct: ok)
        case .vocab: if !ok { store.relearn(q.id) }
        }
    }

    private func finish() {
        store.finishQuiz(lessonID: lessonID, correct: correct)
    }

    private var summary: some View {
        VStack(spacing: 18) {
            Spacer()
            let ratio = Double(correct) / Double(max(questions.count, 1))
            Text(ratio >= 0.8 ? "🏆" : ratio >= 0.5 ? "👍" : "💪").font(.system(size: 72))
            Text("\(correct) / \(questions.count) câu đúng")
                .font(.largeTitle.bold())
            Text(ratio >= 0.8 ? "Rất tốt! Bạn nắm chắc phần này rồi."
                 : ratio >= 0.5 ? "Khá ổn. Xem lại các câu sai để chắc hơn nhé."
                 : "Đừng nản. Đọc lại lý thuyết rồi làm lại nhé.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Spacer()
            if !wrong.isEmpty {
                Button {
                    questions = wrong.shuffled()
                    wrong = []
                    correct = 0
                    index = 0
                    lessonID = nil
                } label: {
                    Text("Làm lại \(wrong.count) câu sai")
                        .font(.body.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .glassButton()
            }
            Button {
                dismiss()
            } label: {
                Text("Xong").font(.body.weight(.semibold)).frame(maxWidth: .infinity).padding(.vertical, 6)
            }
            .glassButton(prominent: true)
        }
        .padding()
    }
}

struct OptionButton: View {
    enum Look { case normal, correct, wrong, dimmed }

    let letter: String
    let text: String
    let state: Look
    let action: () -> Void

    private var color: Color {
        switch state {
        case .normal, .dimmed: return .accentColor
        case .correct: return .green
        case .wrong: return .red
        }
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(letter)
                    .font(.headline)
                    .frame(width: 32, height: 32)
                    .foregroundStyle(state == .normal || state == .dimmed ? Color.primary : .white)
                    .background(state == .correct || state == .wrong ? color : Color(.tertiarySystemFill), in: Circle())
                Text(text)
                    .font(.body)
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(.primary)
                Spacer(minLength: 0)
                if state == .correct { Image(systemName: "checkmark").foregroundStyle(.green) }
                if state == .wrong { Image(systemName: "xmark").foregroundStyle(.red) }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(state == .correct || state == .wrong ? color.opacity(0.14) : Color(.secondarySystemGroupedBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(state == .correct || state == .wrong ? color : Color.clear, lineWidth: 1.5)
            )
            .opacity(state == .dimmed ? 0.55 : 1)
        }
        .buttonStyle(.plain)
    }
}
