import SwiftUI
import AVFoundation
import UserNotifications

// MARK: - Giao diện iOS 26/27: bo góc mượt + Liquid Glass

enum Radius {
    static let card: CGFloat = 26
    static let big: CGFloat = 36
}

extension View {
    /// Nền kính Liquid Glass (iOS 26+), máy cũ dùng kính mờ.
    @ViewBuilder
    func glassBackground<S: Shape>(_ shape: S, tint: Color? = nil) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            self.glassEffect(tint.map { Glass.regular.tint($0) } ?? .regular, in: shape)
        } else {
            self.background(.regularMaterial, in: shape)
        }
        #else
        self.background(.regularMaterial, in: shape)
        #endif
    }

    /// Nút kính hình viên thuốc.
    @ViewBuilder
    func glassButton(prominent: Bool = false) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            if prominent { self.buttonStyle(.glassProminent) } else { self.buttonStyle(.glass) }
        } else {
            if prominent { self.buttonStyle(.borderedProminent).buttonBorderShape(.capsule) }
            else { self.buttonStyle(.bordered).buttonBorderShape(.capsule) }
        }
        #else
        if prominent { self.buttonStyle(.borderedProminent).buttonBorderShape(.capsule) }
        else { self.buttonStyle(.bordered).buttonBorderShape(.capsule) }
        #endif
    }

    /// Thanh tab thu nhỏ khi cuộn (iOS 26+).
    @ViewBuilder
    func minimizeTabBarOnScroll() -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            self.tabBarMinimizeBehavior(.onScrollDown)
        } else {
            self
        }
        #else
        self
        #endif
    }

    /// Thẻ nội dung bo góc.
    func cardStyle(tint: Color? = nil) -> some View {
        self
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassBackground(RoundedRectangle(cornerRadius: Radius.card, style: .continuous), tint: tint)
    }
}

/// Văn bản có **in đậm** và xuống dòng.
func richText(_ s: String) -> Text {
    let opts = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
    if let a = try? AttributedString(markdown: s, options: opts) { return Text(a) }
    return Text(s)
}

struct Pill: View {
    let text: String
    let color: Color
    var body: some View {
        Text(text)
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 8).padding(.vertical, 3)
            .foregroundStyle(color)
            .background(color.opacity(0.15), in: Capsule())
    }
}

// MARK: - Phát âm

final class Speaker {
    static let shared = Speaker()
    private let synth = AVSpeechSynthesizer()

    func speak(_ text: String) {
        let rate = UserDefaults.standard.object(forKey: "speechRate") as? Double ?? 0.45
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? session.setActive(true)
        if synth.isSpeaking { synth.stopSpeaking(at: .immediate) }
        let u = AVSpeechUtterance(string: text)
        u.voice = AVSpeechSynthesisVoice(language: "en-US")
        u.rate = Float(rate)
        synth.speak(u)
    }
}

struct SpeakButton: View {
    let text: String
    var size: Font = .title3
    var body: some View {
        Button {
            Speaker.shared.speak(text)
        } label: {
            Image(systemName: "speaker.wave.2.fill")
                .font(size)
                .padding(10)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(Color.accentColor)
        .accessibilityLabel("Phát âm")
    }
}

// MARK: - Nhắc học hằng ngày

enum Reminder {
    static func schedule(hour: Int, minute: Int) async -> Bool {
        let c = UNUserNotificationCenter.current()
        let ok = (try? await c.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        guard ok else { return false }
        c.removePendingNotificationRequests(withIdentifiers: ["daily"])
        let content = UNMutableNotificationContent()
        content.title = "Đến giờ ôn TOEIC rồi 📚"
        content.body = "Học vài từ mới và ôn lại từ đến hạn, chỉ mất khoảng 15 phút."
        content.sound = .default
        var dc = DateComponents()
        dc.hour = hour
        dc.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: dc, repeats: true)
        let req = UNNotificationRequest(identifier: "daily", content: content, trigger: trigger)
        do { try await c.add(req); return true } catch { return false }
    }

    static func cancel() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["daily"])
    }
}

// MARK: - Lộ trình

struct RoadPhase: Identifiable {
    let id: Int
    let title: String
    let when: String
    let icon: String
    let color: Color
    let tips: [String]
}

enum Roadmap {
    static let phases: [RoadPhase] = [
        RoadPhase(id: 0, title: "Giai đoạn 1 · Xây nền", when: "Khoảng tháng đầu tiên",
              icon: "square.stack.3d.up.fill", color: .blue, tips: [
                "Mỗi ngày học 10–20 từ TOEIC mới và ôn hết các từ đến hạn.",
                "Học lần lượt 10 bài trong tab Ngữ pháp, mỗi bài làm phần luyện tập.",
                "Nghe Part 1 (tả tranh) và Part 2 (hỏi đáp) khoảng 15 phút mỗi ngày.",
              ]),
        RoadPhase(id: 1, title: "Giai đoạn 2 · Luyện theo Part", when: "Tháng 2–3",
              icon: "list.number", color: .orange, tips: [
                "Làm câu Part 5 mỗi ngày, xem lại Sổ câu sai.",
                "Luyện Part 3–4: đọc câu hỏi trước khi nghe.",
                "Mục tiêu khoảng 350 điểm Nghe và 250 điểm Đọc.",
              ]),
        RoadPhase(id: 2, title: "Giai đoạn 3 · Luyện đề", when: "Những tuần cuối",
              icon: "doc.text.magnifyingglass", color: .green, tips: [
                "Mỗi tuần làm 1–2 đề đầy đủ 2 tiếng, bấm giờ như thi thật.",
                "Chữa kỹ từng câu sai. Phần chữa đề quan trọng hơn số đề đã làm.",
                "Nhập điểm thi thử vào tab Tiến độ để theo dõi.",
              ]),
    ]

    static func current(daysLeft: Int?) -> Int {
        guard let d = daysLeft else { return 0 }
        if d > 105 { return 0 }
        if d > 45 { return 1 }
        return 2
    }
}

func daysUntil(_ t: Double) -> Int? {
    guard t > 0 else { return nil }
    let cal = Calendar.current
    let a = cal.startOfDay(for: Date())
    let b = cal.startOfDay(for: Date(timeIntervalSince1970: t))
    return cal.dateComponents([.day], from: a, to: b).day
}

private let viDate: DateFormatter = {
    let f = DateFormatter()
    f.locale = Locale(identifier: "vi_VN")
    f.dateFormat = "dd/MM/yyyy"
    return f
}()

func fmtDate(_ d: Date) -> String { viDate.string(from: d) }
