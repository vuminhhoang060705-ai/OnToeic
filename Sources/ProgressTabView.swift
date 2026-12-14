import SwiftUI
import Charts

struct ProgressTabView: View {
    @EnvironmentObject var store: Store
    @AppStorage("targetScore") private var target = 600
    @AppStorage("examDate") private var examDate: Double = 0
    @State private var showAdd = false

    var body: some View {
        NavigationStack {
            List {
                Section("Thống kê") {
                    HStack {
                        StatBlock(value: "\(store.learnedCount)", label: "từ đã học", color: .orange)
                        StatBlock(value: "\(store.masteredCount)", label: "từ đã thuộc", color: .green)
                    }
                    .padding(.vertical, 4)
                    HStack {
                        StatBlock(value: "\(store.lessonBest.count)/\(Grammar.lessons.count)", label: "bài ngữ pháp", color: .purple)
                        StatBlock(value: "\(store.studyDays.count)", label: "ngày đã học", color: .indigo)
                        StatBlock(value: "\(store.streak)", label: "ngày liên tiếp", color: .red)
                    }
                    .padding(.vertical, 4)
                }

                scoresSection
                roadmapSection
                formatSection
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Tiến độ")
            .sheet(isPresented: $showAdd) { AddScoreSheet() }
        }
    }

    // MARK: Điểm thi thử

    private var scoresSection: some View {
        Section {
            if store.scores.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Chưa có điểm thi thử").font(.headline)
                    Text("Làm một đề TOEIC đầy đủ rồi nhập điểm vào đây để xem mình tiến bộ thế nào.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            } else {
                ScoreChart(scores: store.scores, target: target)
                    .frame(height: 200)
                    .padding(.vertical, 8)
                ForEach(Array(store.scores.reversed())) { s in
                    ScoreRow(entry: s, target: target)
                }
                .onDelete { offsets in
                    let rev = Array(store.scores.reversed())
                    store.deleteScores(offsets.map { rev[$0].id })
                }
            }
            Button {
                showAdd = true
            } label: {
                Label("Nhập điểm thi thử", systemImage: "plus.circle.fill")
            }
        } header: {
            Text("Điểm thi thử")
        } footer: {
            if let best = store.bestScore {
                Text(best >= target ? "Điểm cao nhất \(best), đã đạt mục tiêu \(target)! 🎉"
                     : "Điểm cao nhất \(best). Còn \(target - best) điểm nữa là đạt mục tiêu \(target).")
            }
        }
    }

    // MARK: Lộ trình

    private var roadmapSection: some View {
        let current = Roadmap.current(daysLeft: daysUntil(examDate))
        return Section("Lộ trình 3 giai đoạn") {
            ForEach(Roadmap.phases) { p in
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: p.icon).foregroundStyle(p.color)
                        Text(p.title).font(.headline)
                        Spacer()
                        if p.id == current { Pill(text: "Đang ở đây", color: p.color) }
                    }
                    Text(p.when).font(.caption).foregroundStyle(.secondary)
                    ForEach(p.tips, id: \.self) { t in
                        Text("• " + t).font(.subheadline)
                    }
                }
                .padding(.vertical, 4)
                .opacity(p.id < current ? 0.6 : 1)
            }
        }
    }

    // MARK: Cấu trúc đề

    private var formatSection: some View {
        Section {
            FormatRow(part: "Part 1", name: "Mô tả tranh", count: 6, color: .blue)
            FormatRow(part: "Part 2", name: "Hỏi – đáp", count: 25, color: .blue)
            FormatRow(part: "Part 3", name: "Hội thoại ngắn", count: 39, color: .blue)
            FormatRow(part: "Part 4", name: "Bài nói ngắn", count: 30, color: .blue)
            FormatRow(part: "Part 5", name: "Điền vào câu", count: 30, color: .green)
            FormatRow(part: "Part 6", name: "Điền vào đoạn văn", count: 16, color: .green)
            FormatRow(part: "Part 7", name: "Đọc hiểu", count: 54, color: .green)
        } header: {
            Text("Cấu trúc đề TOEIC Nghe – Đọc")
        } footer: {
            Text("Nghe: 100 câu trong khoảng 45 phút (Part 1–4). Đọc: 100 câu trong 75 phút (Part 5–7). Mỗi phần tối đa 495 điểm, tổng 990 điểm.")
        }
    }
}

struct FormatRow: View {
    let part: String
    let name: String
    let count: Int
    let color: Color

    var body: some View {
        HStack {
            Pill(text: part, color: color)
            Text(name)
            Spacer()
            Text("\(count) câu").foregroundStyle(.secondary).monospacedDigit()
        }
    }
}

struct ScoreChart: View {
    let scores: [ScoreEntry]
    let target: Int

    var body: some View {
        Chart {
            ForEach(scores) { s in
                LineMark(x: .value("Ngày", s.date), y: .value("Tổng", s.total))
                    .foregroundStyle(Color.indigo)
                    .interpolationMethod(.catmullRom)
                PointMark(x: .value("Ngày", s.date), y: .value("Tổng", s.total))
                    .foregroundStyle(Color.indigo)
            }
            RuleMark(y: .value("Mục tiêu", target))
                .foregroundStyle(Color.green)
                .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                .annotation(position: .top, alignment: .leading) {
                    Text("Mục tiêu \(target)").font(.caption2).foregroundStyle(.green)
                }
        }
        .chartYScale(domain: 0...990)
    }
}

struct ScoreRow: View {
    let entry: ScoreEntry
    let target: Int

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(fmtDate(entry.date)).font(.subheadline.weight(.semibold))
                Text("Nghe \(entry.listening) · Đọc \(entry.reading)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if !entry.note.isEmpty {
                    Text(entry.note).font(.caption).foregroundStyle(.secondary)
                }
            }
            Spacer()
            Text("\(entry.total)")
                .font(.title3.bold().monospacedDigit())
                .foregroundStyle(entry.total >= target ? .green : .primary)
        }
    }
}

struct AddScoreSheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var date = Date()
    @State private var listening = ""
    @State private var reading = ""
    @State private var note = ""

    private func parse(_ s: String) -> Int? {
        guard let v = Int(s.trimmingCharacters(in: .whitespaces)), (0...495).contains(v) else { return nil }
        return v
    }

    private var valid: Bool { parse(listening) != nil && parse(reading) != nil }

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Ngày làm đề", selection: $date, in: ...Date(), displayedComponents: .date)
                Section {
                    TextField("Điểm Nghe (0–495)", text: $listening)
                        .keyboardType(.numberPad)
                    TextField("Điểm Đọc (0–495)", text: $reading)
                        .keyboardType(.numberPad)
                } footer: {
                    if let l = parse(listening), let r = parse(reading) {
                        Text("Tổng: \(l + r) điểm")
                    } else {
                        Text("Mỗi phần từ 0 đến 495 điểm.")
                    }
                }
                Section {
                    TextField("Ghi chú (ví dụ: ETS 2024 Test 1)", text: $note)
                }
            }
            .navigationTitle("Điểm thi thử")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Huỷ") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Lưu") {
                        if let l = parse(listening), let r = parse(reading) {
                            store.addScore(ScoreEntry(date: date, listening: l, reading: r,
                                                      note: note.trimmingCharacters(in: .whitespaces)))
                            dismiss()
                        }
                    }
                    .disabled(!valid)
                }
            }
        }
    }
}
