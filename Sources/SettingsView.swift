import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: Store
    @AppStorage("examDate") private var examDate: Double = 0
    @AppStorage("dailyNew") private var dailyNew = 10
    @AppStorage("targetScore") private var target = 600
    @AppStorage("autoSpeak") private var autoSpeak = true
    @AppStorage("speechRate") private var speechRate = 0.45
    @AppStorage("appearance") private var appearance = 0
    @AppStorage("reminderOn") private var reminderOn = false
    @AppStorage("reminderTime") private var reminderTime: Double = 20 * 3600   // giây tính từ 0h

    @State private var showExam = false
    @State private var confirmReset = false
    @State private var permissionDenied = false

    private var reminderDate: Binding<Date> {
        Binding(
            get: { Calendar.current.startOfDay(for: Date()).addingTimeInterval(reminderTime) },
            set: { d in
                let c = Calendar.current.dateComponents([.hour, .minute], from: d)
                reminderTime = Double((c.hour ?? 20) * 3600 + (c.minute ?? 0) * 60)
                scheduleReminder()
            }
        )
    }

    private var version: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"
        return "\(v) (build \(b))"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Mục tiêu") {
                    Button {
                        showExam = true
                    } label: {
                        HStack {
                            Text("Ngày thi").foregroundStyle(.primary)
                            Spacer()
                            Text(examDate > 0 ? fmtDate(Date(timeIntervalSince1970: examDate)) : "Chưa đặt")
                                .foregroundStyle(.secondary)
                        }
                    }
                    Stepper("Điểm mục tiêu: \(target)", value: $target, in: 300...990, step: 50)
                    Stepper("Từ mới mỗi ngày: \(dailyNew)", value: $dailyNew, in: 5...30, step: 5)
                }

                Section {
                    Toggle("Nhắc học mỗi ngày", isOn: $reminderOn)
                        .onChange(of: reminderOn) { on in
                            if on { scheduleReminder() } else { Reminder.cancel() }
                        }
                    if reminderOn {
                        DatePicker("Giờ nhắc", selection: reminderDate, displayedComponents: .hourAndMinute)
                    }
                } header: {
                    Text("Nhắc nhở")
                } footer: {
                    if permissionDenied {
                        Text("App chưa được phép gửi thông báo. Vào Cài đặt > Thông báo > Ôn TOEIC để bật.")
                            .foregroundStyle(.red)
                    }
                }

                Section("Phát âm") {
                    Toggle("Tự đọc từ khi lật thẻ mới", isOn: $autoSpeak)
                    VStack(alignment: .leading) {
                        Text("Tốc độ đọc")
                        HStack {
                            Image(systemName: "tortoise.fill").foregroundStyle(.secondary)
                            Slider(value: $speechRate, in: 0.3...0.55)
                            Image(systemName: "hare.fill").foregroundStyle(.secondary)
                        }
                    }
                    Button("Nghe thử") { Speaker.shared.speak("Welcome to the TOEIC listening test.") }
                }

                Section("Giao diện") {
                    Picker("Chế độ", selection: $appearance) {
                        Text("Theo máy").tag(0)
                        Text("Sáng").tag(1)
                        Text("Tối").tag(2)
                    }
                    .pickerStyle(.segmented)
                }

                Section {
                    Button("Xoá toàn bộ tiến độ học", role: .destructive) { confirmReset = true }
                } footer: {
                    Text("Xoá lịch ôn từ vựng, kết quả ngữ pháp, sổ câu sai, điểm thi thử và chuỗi ngày học.")
                }

                Section {
                    HStack {
                        Text("Phiên bản")
                        Spacer()
                        Text("Ôn TOEIC \(version)").foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("Nội dung")
                        Spacer()
                        Text("\(Vocab.all.count) từ · \(Grammar.lessons.count) bài · \(Grammar.allQuestions.count) câu")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Cài đặt")
            .sheet(isPresented: $showExam) { ExamDateSheet() }
            .confirmationDialog("Xoá toàn bộ tiến độ?", isPresented: $confirmReset, titleVisibility: .visible) {
                Button("Xoá hết", role: .destructive) { store.resetAll() }
            } message: {
                Text("Không thể hoàn tác.")
            }
        }
    }

    private func scheduleReminder() {
        let h = Int(reminderTime) / 3600
        let m = (Int(reminderTime) % 3600) / 60
        Task {
            let ok = await Reminder.schedule(hour: h, minute: m)
            permissionDenied = !ok
            if !ok { reminderOn = false }
        }
    }
}
