import SwiftUI

struct CardState: Codable, Equatable {
    var ease: Double = 2.5
    var interval: Double = 0      // số ngày
    var due: Date = Date()
    var reps: Int = 0
    var lapses: Int = 0
    var firstSeen: Date = Date()
}

enum Rating: Int, Hashable, CaseIterable {
    case again, hard, good, easy

    var label: String {
        switch self {
        case .again: return "Quên"
        case .hard: return "Khó"
        case .good: return "Nhớ"
        case .easy: return "Dễ"
        }
    }
    var color: Color {
        switch self {
        case .again: return .red
        case .hard: return .orange
        case .good: return .green
        case .easy: return .blue
        }
    }
}

enum WordStatus {
    case new, learning, mastered

    var label: String {
        switch self {
        case .new: return "Mới"
        case .learning: return "Đang học"
        case .mastered: return "Đã thuộc"
        }
    }
    var color: Color {
        switch self {
        case .new: return .gray
        case .learning: return .orange
        case .mastered: return .green
        }
    }
}

struct ScoreEntry: Codable, Identifiable, Equatable {
    var id = UUID()
    var date: Date
    var listening: Int
    var reading: Int
    var note: String = ""
    var total: Int { listening + reading }
}

private struct SaveData: Codable {
    var cards: [String: CardState] = [:]
    var scores: [ScoreEntry] = []
    var studyDays: [String] = []
    var lessonBest: [String: Int] = [:]
    var wrongQuestions: [String] = []
    var newCountDay: String = ""
    var newCount: Int = 0
    var quizCount: Int = 0
}

enum DayKey {
    private static let f: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = .current
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()
    static func of(_ d: Date) -> String { f.string(from: d) }
    static var today: String { of(Date()) }
}

@MainActor
final class Store: ObservableObject {
    @Published private(set) var cards: [String: CardState] = [:]
    @Published private(set) var scores: [ScoreEntry] = []
    @Published private(set) var studyDays: Set<String> = []
    @Published private(set) var lessonBest: [String: Int] = [:]
    @Published private(set) var wrongQuestions: Set<String> = []
    @Published private(set) var quizCount = 0
    private var newCountDay = ""
    private var newCount = 0

    private let url: URL = FileManager.default
        .urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("ontoeic.json")

    init() { load() }

    // MARK: Lưu trữ

    private func load() {
        guard let data = try? Data(contentsOf: url),
              let s = try? JSONDecoder().decode(SaveData.self, from: data) else { return }
        cards = s.cards
        scores = s.scores.sorted { $0.date < $1.date }
        studyDays = Set(s.studyDays)
        lessonBest = s.lessonBest
        wrongQuestions = Set(s.wrongQuestions)
        newCountDay = s.newCountDay
        newCount = s.newCount
        quizCount = s.quizCount
    }

    private func save() {
        let s = SaveData(cards: cards, scores: scores, studyDays: Array(studyDays),
                         lessonBest: lessonBest, wrongQuestions: Array(wrongQuestions),
                         newCountDay: newCountDay, newCount: newCount, quizCount: quizCount)
        if let data = try? JSONEncoder().encode(s) {
            try? data.write(to: url, options: .atomic)
        }
    }

    func resetAll() {
        cards = [:]; scores = []; studyDays = []; lessonBest = [:]
        wrongQuestions = []; newCountDay = ""; newCount = 0; quizCount = 0
        save()
    }

    // MARK: Từ vựng

    func status(_ w: Word) -> WordStatus {
        guard let c = cards[w.id] else { return .new }
        return c.interval >= 21 ? .mastered : .learning
    }

    func card(_ w: Word) -> CardState? { cards[w.id] }

    var newWordsToday: Int { newCountDay == DayKey.today ? newCount : 0 }

    func unseenWords(in topic: Topic? = nil, limit: Int) -> [Word] {
        guard limit > 0 else { return [] }
        let source = topic?.words ?? Vocab.all
        return Array(source.filter { cards[$0.id] == nil }.prefix(limit))
    }

    func dueWords(in topic: Topic? = nil) -> [Word] {
        let now = Date()
        let source = topic?.words ?? Vocab.all
        return source
            .filter { (cards[$0.id]?.due ?? .distantFuture) <= now }
            .sorted { (cards[$0.id]?.due ?? now) < (cards[$1.id]?.due ?? now) }
    }

    func learnedWords(in topic: Topic? = nil) -> [Word] {
        (topic?.words ?? Vocab.all).filter { cards[$0.id] != nil }
    }

    var learnedCount: Int { cards.count }
    var masteredCount: Int { cards.values.filter { $0.interval >= 21 }.count }

    /// Lặp lại ngắt quãng (kiểu SM-2 rút gọn).
    func rate(_ w: Word, _ r: Rating) {
        let isNew = cards[w.id] == nil
        var c = cards[w.id] ?? CardState()
        let now = Date()
        switch r {
        case .again:
            if c.reps > 0 { c.lapses += 1 }
            c.reps = 0
            c.interval = 0
            c.ease = max(1.3, c.ease - 0.2)
        case .hard:
            c.interval = max(1, (c.interval * 1.2).rounded())
            c.ease = max(1.3, c.ease - 0.15)
            c.reps += 1
        case .good:
            if c.reps == 0 { c.interval = 1 }
            else if c.reps == 1 { c.interval = 3 }
            else { c.interval = max(c.interval + 1, (c.interval * c.ease).rounded()) }
            c.reps += 1
        case .easy:
            if c.reps == 0 { c.interval = 3 }
            else { c.interval = max(c.interval + 2, (max(c.interval, 1) * c.ease * 1.3).rounded()) }
            c.ease += 0.15
            c.reps += 1
        }
        if r == .again {
            c.due = now.addingTimeInterval(10 * 60)
        } else {
            let start = Calendar.current.startOfDay(for: now)
            c.due = Calendar.current.date(byAdding: .day, value: Int(c.interval), to: start) ?? now
        }
        cards[w.id] = c
        if isNew {
            if newCountDay != DayKey.today { newCountDay = DayKey.today; newCount = 0 }
            newCount += 1
        }
        markStudied()
    }

    /// Trả lời sai ở trắc nghiệm từ vựng thì đưa từ đó về ôn lại ngay.
    func relearn(_ wordID: String) {
        guard var c = cards[wordID] else { return }
        c.due = Date()
        c.interval = min(c.interval, 1)
        cards[wordID] = c
        save()
    }

    // MARK: Ngữ pháp & trắc nghiệm

    func answered(grammar id: String, correct: Bool) {
        if correct { wrongQuestions.remove(id) } else { wrongQuestions.insert(id) }
        save()
    }

    func finishQuiz(lessonID: String?, correct: Int) {
        quizCount += 1
        if let lessonID, correct > (lessonBest[lessonID] ?? -1) {
            lessonBest[lessonID] = correct
        }
        markStudied()
    }

    var wrongGrammar: [GQuestion] {
        Grammar.allQuestions.filter { wrongQuestions.contains($0.id) }
    }

    // MARK: Điểm thi thử

    func addScore(_ e: ScoreEntry) {
        scores.append(e)
        scores.sort { $0.date < $1.date }
        markStudied()
    }

    func deleteScores(_ ids: [UUID]) {
        scores.removeAll { ids.contains($0.id) }
        save()
    }

    var bestScore: Int? { scores.map(\.total).max() }

    // MARK: Chuỗi ngày học

    func markStudied() {
        studyDays.insert(DayKey.today)
        save()
    }

    var studiedToday: Bool { studyDays.contains(DayKey.today) }

    var streak: Int {
        let cal = Calendar.current
        var d = Date()
        if !studyDays.contains(DayKey.of(d)) {
            d = cal.date(byAdding: .day, value: -1, to: d) ?? d
        }
        var n = 0
        while studyDays.contains(DayKey.of(d)) {
            n += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: d) else { break }
            d = prev
        }
        return n
    }
}
