import SwiftUI

struct GQuestion: Identifiable, Hashable {
    let id: String
    let text: String
    let options: [String]
    let answer: Int
    let explain: String
}

struct TheorySection: Identifiable {
    let id = UUID()
    let title: String
    let body: String
}

struct Lesson: Identifiable {
    let id: String
    let title: String
    let icon: String
    let color: Color
    let intro: String
    let sections: [TheorySection]
    let tip: String
    let questions: [GQuestion]
}

private struct QRaw {
    let t: String
    let o: [String]
    let a: Int
    let e: String
    init(_ t: String, _ o: [String], _ a: Int, _ e: String) {
        self.t = t; self.o = o; self.a = a; self.e = e
    }
}

private func makeLesson(_ id: String, _ title: String, _ icon: String, _ color: Color,
                        intro: String, sections: [TheorySection], tip: String, qs: [QRaw]) -> Lesson {
    let questions: [GQuestion] = qs.enumerated().map { i, q in
        GQuestion(id: "\(id)-\(i)", text: q.t, options: q.o, answer: q.a, explain: q.e)
    }
    return Lesson(id: id, title: title, icon: icon, color: color, intro: intro,
                  sections: sections, tip: tip, questions: questions)
}

enum Grammar {
    static let allQuestions: [GQuestion] = lessons.flatMap(\.questions)
    static let questionByID: [String: GQuestion] = Dictionary(allQuestions.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
    static func lesson(of questionID: String) -> Lesson? {
        lessons.first { questionID.hasPrefix($0.id + "-") }
    }

    static let lessons: [Lesson] = [
        lesson1, lesson2, lesson3, lesson4, lesson5,
        lesson6, lesson7, lesson8, lesson9, lesson10,
    ]

    // MARK: 1. Từ loại
    private static let lesson1 = makeLesson(
        "wordform", "Từ loại", "textformat.abc", .blue,
        intro: "Dạng bài hay gặp nhất ở Part 5: bốn đáp án là cùng một gốc từ, chỉ khác đuôi. Chỉ cần biết chỗ trống cần loại từ gì là chọn được, thường không cần dịch cả câu.",
        sections: [
            TheorySection(title: "Nhận biết qua đuôi từ", body: """
• **Danh từ (n):** -tion, -sion, -ment, -ness, -ity, -ance, -ence, -er/-or (người)
  ví dụ: decision, payment, ability, assistance, manager
• **Tính từ (adj):** -ive, -ful, -able/-ible, -ous, -al, -ic, -less
  ví dụ: effective, helpful, available, various, annual
• **Trạng từ (adv):** thường là tính từ + **-ly**
  ví dụ: quickly, carefully, recently
• **Động từ (v):** -ize, -ify, -en, -ate
  ví dụ: organize, notify, widen, create
"""),
            TheorySection(title: "Nhận biết qua vị trí", body: """
• Sau **a / an / the / my / his / this…** → cần **danh từ** (hoặc tính từ + danh từ)
• Trước danh từ → cần **tính từ**: a **successful** campaign
• Sau **be / become / seem / remain** → thường cần **tính từ**: The plan is **effective**.
• Bổ nghĩa cho động từ, tính từ hoặc cả câu → cần **trạng từ**: increase **rapidly**
• Sau giới từ (in, of, for…) → cần **danh từ** hoặc **V-ing**
"""),
        ],
        tip: "Gặp 4 đáp án cùng gốc từ: nhìn ngay từ đứng trước và sau chỗ trống. Trước là \"the\" → danh từ; sau là danh từ → tính từ; câu đã đủ thành phần → trạng từ.",
        qs: [
            QRaw("The _____ of the new branch will take place next month.", ["open", "opening", "opened", "opens"], 1,
                 "Sau \"The\" cần một danh từ. \"opening\" (lễ khai trương) là danh từ. Dịch: Lễ khai trương chi nhánh mới sẽ diễn ra vào tháng tới."),
            QRaw("Ms. Kim is a very _____ manager.", ["effect", "effectively", "effective", "effectiveness"], 2,
                 "Trước danh từ \"manager\" cần một tính từ, nên chọn \"effective\" (giỏi, hiệu quả)."),
            QRaw("Please read the safety instructions _____.", ["care", "careful", "carefully", "caring"], 2,
                 "Câu đã đủ (read the instructions), chỗ trống bổ nghĩa cho động từ \"read\" nên cần trạng từ \"carefully\"."),
            QRaw("The company has achieved _____ growth this year.", ["significant", "significantly", "signify", "significance"], 0,
                 "Trước danh từ \"growth\" cần tính từ, nên chọn \"significant\" (đáng kể)."),
            QRaw("Our sales increased _____ last quarter.", ["dramatic", "dramatically", "drama", "dramatize"], 1,
                 "Bổ nghĩa cho động từ \"increased\" cần trạng từ \"dramatically\" (một cách mạnh mẽ)."),
            QRaw("We appreciate your _____ in this matter.", ["cooperate", "cooperative", "cooperation", "cooperatively"], 2,
                 "Sau tính từ sở hữu \"your\" cần danh từ, nên chọn \"cooperation\" (sự hợp tác)."),
        ])

    // MARK: 2. Hiện tại đơn & tiếp diễn
    private static let lesson2 = makeLesson(
        "present", "Hiện tại đơn & tiếp diễn", "clock.fill", .orange,
        intro: "Hai thì cơ bản nhất. Ở Part 5, bạn chỉ cần tìm từ chỉ thời gian trong câu là biết dùng thì nào.",
        sections: [
            TheorySection(title: "Hiện tại đơn", body: """
• **Cấu trúc:** S + V(s/es). Chủ ngữ số ít (he, she, it, the company, the team…) thì thêm **-s/-es**.
• **Dùng cho:** thói quen, lịch trình cố định, sự thật.
• **Dấu hiệu:** every day/week, usually, always, often, sometimes, never
  ví dụ: The store **opens** at 9 a.m. every day.
"""),
            TheorySection(title: "Hiện tại tiếp diễn", body: """
• **Cấu trúc:** S + am/is/are + V-ing
• **Dùng cho:** việc đang diễn ra lúc nói hoặc trong giai đoạn này.
• **Dấu hiệu:** now, right now, at the moment, currently, these days
  ví dụ: The company **is currently hiring** new staff.
"""),
        ],
        tip: "\"currently\" và \"at the moment\" gần như luôn đi với thì tiếp diễn. \"every…\" và \"usually\" đi với hiện tại đơn.",
        qs: [
            QRaw("The store _____ at 9 a.m. every day.", ["open", "opens", "is opening", "opened"], 1,
                 "\"every day\" là thói quen hoặc lịch cố định, dùng hiện tại đơn. Chủ ngữ \"The store\" số ít nên chọn \"opens\"."),
            QRaw("Mr. Tanaka is _____ a conference call at the moment.", ["have", "has", "having", "had"], 2,
                 "\"is ___ at the moment\" là hiện tại tiếp diễn: is + V-ing, nên chọn \"having\"."),
            QRaw("Our team usually _____ on Monday mornings.", ["meet", "meets", "is meeting", "meeting"], 1,
                 "\"usually\" đi với hiện tại đơn. \"Our team\" là chủ ngữ số ít nên chọn \"meets\"."),
            QRaw("Currently, the company _____ new sales staff.", ["recruits", "recruit", "is recruiting", "recruited"], 2,
                 "\"Currently\" là dấu hiệu của hiện tại tiếp diễn, nên chọn \"is recruiting\"."),
            QRaw("The shuttle bus to the airport _____ every 30 minutes.", ["leave", "leaves", "is leaving", "left"], 1,
                 "Lịch chạy cố định (every 30 minutes) dùng hiện tại đơn, chủ ngữ số ít nên chọn \"leaves\"."),
            QRaw("Please be quiet. The director _____ a speech now.", ["gives", "give", "is giving", "gave"], 2,
                 "\"now\" là việc đang diễn ra, dùng hiện tại tiếp diễn \"is giving\"."),
        ])

    // MARK: 3. Quá khứ đơn & hiện tại hoàn thành
    private static let lesson3 = makeLesson(
        "past", "Quá khứ đơn & hiện tại hoàn thành", "clock.arrow.circlepath", .purple,
        intro: "Hai thì này rất dễ nhầm. Mẹo: có mốc thời gian đã kết thúc thì dùng quá khứ đơn; kéo dài đến bây giờ thì dùng hiện tại hoàn thành.",
        sections: [
            TheorySection(title: "Quá khứ đơn", body: """
• **Cấu trúc:** S + V-ed / V2 (cột 2 bảng động từ bất quy tắc)
• **Dấu hiệu:** yesterday, last week/month/year, … ago, in 2020
  ví dụ: We **signed** the contract last week.
"""),
            TheorySection(title: "Hiện tại hoàn thành", body: """
• **Cấu trúc:** S + have/has + V3 (V-ed)
• **Dùng cho:** việc bắt đầu trong quá khứ, kéo dài hoặc còn ảnh hưởng đến hiện tại.
• **Dấu hiệu:** since, for, already, yet, just, recently, so far, over the past…
  ví dụ: She **has worked** here since 2019.
"""),
        ],
        tip: "\"since + mốc thời gian\" và \"for + khoảng thời gian\" là dấu hiệu chắc chắn của hiện tại hoàn thành. Thấy \"ago\" hay \"last\" thì chọn quá khứ đơn.",
        qs: [
            QRaw("We _____ the contract last week.", ["sign", "signed", "have signed", "signing"], 1,
                 "\"last week\" là thời gian đã kết thúc, dùng quá khứ đơn \"signed\"."),
            QRaw("Ms. Lopez _____ for this company since 2019.", ["works", "worked", "has worked", "working"], 2,
                 "\"since 2019\" là việc kéo dài đến bây giờ, dùng hiện tại hoàn thành \"has worked\"."),
            QRaw("The shipment _____ yet.", ["didn't arrive", "hasn't arrived", "doesn't arrive", "isn't arrive"], 1,
                 "\"yet\" ở câu phủ định là dấu hiệu hiện tại hoàn thành, nên chọn \"hasn't arrived\"."),
            QRaw("Two years ago, the firm _____ an office in Da Nang.", ["opens", "has opened", "opened", "opening"], 2,
                 "\"Two years ago\" dùng quá khứ đơn \"opened\"."),
            QRaw("I have _____ finished the report, so you can read it now.", ["yet", "just", "ago", "last"], 1,
                 "Cấu trúc \"have just + V3\" nghĩa là vừa mới làm xong."),
            QRaw("Sales _____ by 15 percent over the past three months.", ["rise", "have risen", "rising", "rises"], 1,
                 "\"over the past three months\" là khoảng thời gian kéo dài đến hiện tại, dùng \"have risen\"."),
        ])

    // MARK: 4. Tương lai
    private static let lesson4 = makeLesson(
        "future", "Thì tương lai", "calendar", .teal,
        intro: "Tương lai dùng will hoặc be going to. Bẫy hay gặp: sau when, before, after, as soon as, if thì không dùng will.",
        sections: [
            TheorySection(title: "Cách nói tương lai", body: """
• **will + V:** quyết định, dự đoán, kế hoạch chung
  ví dụ: The new manager **will start** next Monday.
• **be going to + V:** dự định đã có từ trước
• **Dấu hiệu:** tomorrow, next week/month, soon, in the future
"""),
            TheorySection(title: "Bẫy mệnh đề thời gian", body: """
• Sau **when, before, after, as soon as, until, if** → dùng **hiện tại đơn**, KHÔNG dùng will
  ví dụ: Please call me as soon as the package **arrives**.
• **Tương lai hoàn thành:** by + mốc tương lai → **will have + V3**
  ví dụ: By next year, we **will have opened** 50 stores.
"""),
        ],
        tip: "Nếu chỗ trống nằm ngay sau \"when / as soon as / before / if\", loại ngay các đáp án có \"will\".",
        qs: [
            QRaw("The new manager _____ work next Monday.", ["start", "started", "will start", "has started"], 2,
                 "\"next Monday\" là tương lai, dùng \"will start\"."),
            QRaw("Please call me as soon as the package _____.", ["arrive", "arrives", "will arrive", "arrived"], 1,
                 "Sau \"as soon as\" dùng hiện tại đơn thay cho tương lai. Chủ ngữ số ít nên chọn \"arrives\"."),
            QRaw("We _____ the contest winners tomorrow.", ["announce", "announced", "will announce", "announcing"], 2,
                 "\"tomorrow\" là tương lai, dùng \"will announce\"."),
            QRaw("Before you _____ the office, please turn off the lights.", ["leave", "will leave", "left", "leaving"], 0,
                 "Sau \"Before\" dùng hiện tại đơn, nên chọn \"leave\"."),
            QRaw("The workshop _____ held in Room 203 next week.", ["was", "will be", "has been", "is being"], 1,
                 "\"next week\" là tương lai. Câu bị động ở tương lai là \"will be + V3\"."),
            QRaw("By the end of this year, we _____ 50 new stores.", ["open", "opened", "will have opened", "have opened"], 2,
                 "\"By + mốc tương lai\" dùng tương lai hoàn thành \"will have opened\"."),
        ])

    // MARK: 5. Bị động
    private static let lesson5 = makeLesson(
        "passive", "Câu bị động", "arrow.left.arrow.right", .pink,
        intro: "Câu bị động dùng khi chủ ngữ là thứ chịu tác động (báo cáo được viết, hàng được gửi). Ở Part 5, câu bị động xuất hiện rất thường xuyên.",
        sections: [
            TheorySection(title: "Cấu trúc", body: """
• **be + V3 (V-ed)**, chia động từ \"be\" theo thì:
  – is/are + V3 (hiện tại)
  – was/were + V3 (quá khứ)
  – will be + V3 (tương lai)
  – has/have been + V3 (hiện tại hoàn thành)
• Thường có **by + người làm** (có thể bỏ).
"""),
            TheorySection(title: "Cách chọn chủ động hay bị động", body: """
• Sau chỗ trống **có tân ngữ** (danh từ) → thường là **chủ động**
  ví dụ: Mr. Kim **prepares** the report.
• Sau chỗ trống **không có tân ngữ**, hoặc có **by** → thường là **bị động**
  ví dụ: The report **was prepared** by Mr. Kim.
"""),
        ],
        tip: "Tự hỏi: chủ ngữ tự làm hành động, hay bị làm? Đồ vật như report, order, room, product thì gần như luôn bị động.",
        qs: [
            QRaw("The report _____ by Mr. Hale yesterday.", ["wrote", "was written", "writes", "is writing"], 1,
                 "Bản báo cáo được viết, có \"by\" và \"yesterday\", nên dùng bị động quá khứ \"was written\"."),
            QRaw("The meeting room _____ every evening.", ["cleans", "is cleaned", "cleaning", "clean"], 1,
                 "Căn phòng được dọn, không có tân ngữ, việc lặp lại mỗi ngày, nên dùng bị động hiện tại \"is cleaned\"."),
            QRaw("The new product will _____ next month.", ["launch", "launched", "be launched", "launching"], 2,
                 "Sản phẩm được ra mắt. Bị động tương lai: will + be + V3."),
            QRaw("Your order has _____ already.", ["ship", "shipped", "been shipped", "shipping"], 2,
                 "Đơn hàng được gửi. Bị động hiện tại hoàn thành: has + been + V3."),
            QRaw("The employees _____ about the change last Friday.", ["informed", "were informed", "inform", "are informing"], 1,
                 "Nhân viên được thông báo, không có tân ngữ sau chỗ trống, nên dùng \"were informed\"."),
            QRaw("Mr. Kim _____ the budget report every month.", ["prepares", "is prepared", "prepared by", "be prepared"], 0,
                 "Sau chỗ trống có tân ngữ \"the budget report\", ông Kim tự làm, nên dùng chủ động \"prepares\"."),
        ])

    // MARK: 6. Đại từ
    private static let lesson6 = makeLesson(
        "pronoun", "Đại từ", "person.fill.questionmark", .indigo,
        intro: "Bốn đáp án kiểu he / him / his / himself: xem vị trí chỗ trống là chọn được ngay.",
        sections: [
            TheorySection(title: "Bảng đại từ", body: """
• **Chủ ngữ:** I, you, he, she, it, we, they
• **Tân ngữ** (sau động từ, giới từ): me, you, him, her, it, us, them
• **Tính từ sở hữu** (+ danh từ): my, your, his, her, its, our, their
• **Đại từ sở hữu** (đứng một mình): mine, yours, his, hers, ours, theirs
• **Phản thân:** myself, yourself, himself, herself, ourselves, themselves
"""),
            TheorySection(title: "Cách chọn", body: """
• Trước danh từ → tính từ sở hữu: **her** assistant
• Sau động từ hoặc giới từ → tân ngữ: send it to **me**
• Đứng thay cho \"của ai đó\" → đại từ sở hữu: It is **hers**.
• **by + oneself** (tự mình), hoặc nhấn mạnh ở cuối câu → phản thân: He did it **himself**.
"""),
        ],
        tip: "Chỗ trống đứng ngay trước một danh từ thì gần như chắc chắn là my / his / her / their…",
        qs: [
            QRaw("Ms. Chen asked _____ assistant to book a flight.", ["she", "her", "hers", "herself"], 1,
                 "Trước danh từ \"assistant\" cần tính từ sở hữu \"her\"."),
            QRaw("The manager wrote the report _____.", ["him", "his", "himself", "he"], 2,
                 "Nhấn mạnh tự mình làm, đặt cuối câu, dùng đại từ phản thân \"himself\"."),
            QRaw("Please send the documents to Mr. Ito and _____.", ["I", "me", "my", "mine"], 1,
                 "Sau giới từ \"to\" cần tân ngữ \"me\"."),
            QRaw("This laptop is not mine. It is _____.", ["her", "hers", "she", "herself"], 1,
                 "Đứng một mình mang nghĩa \"của cô ấy\", dùng đại từ sở hữu \"hers\"."),
            QRaw("The employees will receive _____ bonuses next week.", ["they", "them", "their", "theirs"], 2,
                 "Trước danh từ \"bonuses\" cần tính từ sở hữu \"their\"."),
            QRaw("Participants can register for the event by _____.", ["they", "their", "themselves", "them"], 2,
                 "\"by + đại từ phản thân\" nghĩa là tự mình, nên chọn \"themselves\"."),
        ])

    // MARK: 7. Giới từ
    private static let lesson7 = makeLesson(
        "preposition", "Giới từ", "mappin.and.ellipse", .green,
        intro: "Giới từ chỉ thời gian và nơi chốn xuất hiện ở cả Part 5 và Part 6. Học thuộc vài quy tắc là làm được phần lớn các câu.",
        sections: [
            TheorySection(title: "in / on / at (thời gian)", body: """
• **at** + giờ: at 10 o'clock, at noon
• **on** + thứ, ngày: on Monday, on May 5
• **in** + tháng, năm, mùa, buổi: in July, in 2025, in the morning
"""),
            TheorySection(title: "Các cặp hay nhầm", body: """
• **by** (hạn chót, trước lúc) và **until** (kéo dài đến lúc)
  ví dụ: Submit it **by** Friday. / The store is open **until** 9 p.m.
• **during** + danh từ (trong suốt) và **for** + khoảng thời gian
  ví dụ: **during** the meeting / **for** two hours
• **between** (giữa 2 thứ) và **among** (giữa nhiều thứ)
"""),
        ],
        tip: "Hạn chót (submit, complete, return… trước một mốc) → chọn \"by\". Trạng thái kéo dài (open, stay, wait… đến một mốc) → chọn \"until\".",
        qs: [
            QRaw("The meeting will start _____ 10 o'clock.", ["in", "on", "at", "by"], 2,
                 "Trước giờ cụ thể dùng \"at\"."),
            QRaw("The store is closed _____ Sundays.", ["in", "on", "at", "during"], 1,
                 "Trước thứ trong tuần dùng \"on\"."),
            QRaw("Please submit the report _____ Friday.", ["by", "until", "in", "at"], 0,
                 "Hạn chót nộp báo cáo, dùng \"by\" (trước hoặc muộn nhất là thứ Sáu)."),
            QRaw("The office will be closed _____ the holiday.", ["while", "during", "for", "between"], 1,
                 "\"during + danh từ\" nghĩa là trong suốt kỳ nghỉ. \"while\" phải đi với mệnh đề, \"for\" đi với khoảng thời gian."),
            QRaw("Our company was founded _____ 1998.", ["on", "at", "in", "by"], 2,
                 "Trước năm dùng \"in\"."),
            QRaw("A shuttle runs _____ the hotel and the airport.", ["among", "between", "through", "from"], 1,
                 "Cấu trúc \"between A and B\" (giữa A và B)."),
        ])

    // MARK: 8. Mệnh đề quan hệ
    private static let lesson8 = makeLesson(
        "relative", "Mệnh đề quan hệ", "link", .cyan,
        intro: "who, which, that, whose, where dùng để nối thêm thông tin cho một danh từ. Nhìn danh từ đứng trước chỗ trống để chọn.",
        sections: [
            TheorySection(title: "Chọn đại từ quan hệ", body: """
• **who** → thay cho người (làm chủ ngữ)
• **which** → thay cho vật
• **that** → người hoặc vật (không dùng sau dấu phẩy)
• **whose + danh từ** → \"của người/vật đó\"
• **where** → nơi chốn (= in/at which)
"""),
            TheorySection(title: "Ví dụ", body: """
• The woman **who** is standing by the door is our director.
• The printer **which** we bought last month is broken.
• We need someone **whose** experience includes sales.
• This is the hotel **where** the conference will be held.
"""),
        ],
        tip: "Sau chỗ trống là một danh từ không có mạo từ (experience, office, car…) → nghĩ ngay đến \"whose\".",
        qs: [
            QRaw("The woman _____ is standing by the door is our new director.", ["which", "who", "whose", "where"], 1,
                 "Thay cho người (the woman) và làm chủ ngữ của \"is standing\", nên chọn \"who\"."),
            QRaw("The printer _____ we bought last month is already broken.", ["who", "whose", "which", "where"], 2,
                 "Thay cho vật (the printer), nên chọn \"which\"."),
            QRaw("We need someone _____ experience includes sales.", ["who", "whose", "which", "that"], 1,
                 "\"whose + danh từ\" (kinh nghiệm của người đó), nên chọn \"whose\"."),
            QRaw("This is the hotel _____ the conference will be held.", ["which", "where", "who", "whose"], 1,
                 "Chỉ nơi chốn (tại khách sạn đó), nên chọn \"where\"."),
            QRaw("Applicants _____ wish to apply should email Ms. Park.", ["which", "whose", "who", "whom"], 2,
                 "Thay cho người (applicants) và làm chủ ngữ của \"wish\", nên chọn \"who\"."),
            QRaw("The report, _____ was due yesterday, is still not finished.", ["that", "which", "who", "what"], 1,
                 "Sau dấu phẩy không dùng \"that\". Thay cho vật nên chọn \"which\"."),
        ])

    // MARK: 9. So sánh
    private static let lesson9 = makeLesson(
        "compare", "So sánh", "chart.bar.fill", .red,
        intro: "Thấy \"than\" là so sánh hơn, thấy \"the … of / in\" là so sánh nhất, thấy \"as … as\" là so sánh bằng.",
        sections: [
            TheorySection(title: "Cấu trúc", body: """
• **So sánh hơn:**
  – Tính từ ngắn: **-er + than** (cheaper than)
  – Tính từ dài: **more + adj + than** (more expensive than)
• **So sánh nhất:**
  – Tính từ ngắn: **the + -est** (the cheapest)
  – Tính từ dài: **the most + adj** (the most popular)
• **So sánh bằng:** **as + adj/adv (nguyên mẫu) + as** (as soon as possible)
"""),
            TheorySection(title: "Bất quy tắc cần nhớ", body: """
• good / well → better → the best
• bad → worse → the worst
• much / many → more → the most
• Nhấn mạnh so sánh hơn: **much / far / even** + -er (much cheaper)
"""),
        ],
        tip: "Đếm số âm tiết: 1 âm tiết (và 2 âm tiết tận cùng -y) thì thêm -er/-est; dài hơn thì dùng more/most.",
        qs: [
            QRaw("This model is _____ than the old one.", ["cheap", "cheaper", "cheapest", "more cheap"], 1,
                 "Có \"than\" là so sánh hơn. \"cheap\" là tính từ ngắn nên chọn \"cheaper\"."),
            QRaw("It was the _____ successful campaign in our history.", ["more", "most", "much", "many"], 1,
                 "\"the … in our history\" là so sánh nhất của tính từ dài, nên chọn \"the most successful\"."),
            QRaw("The new office is much _____ than the old one.", ["spacious", "more spacious", "most spacious", "spaciously"], 1,
                 "Có \"than\", \"spacious\" là tính từ dài nên dùng \"more spacious\". \"much\" dùng để nhấn mạnh."),
            QRaw("Please reply as _____ as possible.", ["soon", "sooner", "soonest", "more soon"], 0,
                 "So sánh bằng \"as … as\" dùng dạng nguyên mẫu, nên chọn \"soon\"."),
            QRaw("Our prices are _____ than those of our competitors.", ["low", "lower", "lowest", "lowly"], 1,
                 "Có \"than\" nên dùng so sánh hơn \"lower\"."),
            QRaw("Of all the candidates, Mr. Diaz has the _____ experience.", ["much", "more", "most", "many"], 2,
                 "\"Of all…, the ___\" là so sánh nhất, nên chọn \"the most\"."),
        ])

    // MARK: 10. Liên từ
    private static let lesson10 = makeLesson(
        "conjunction", "Liên từ & từ nối", "arrow.triangle.branch", .brown,
        intro: "Dạng bài kiểm tra bạn có phân biệt được liên từ (đi với mệnh đề) và giới từ (đi với danh từ) hay không.",
        sections: [
            TheorySection(title: "Liên từ và giới từ", body: """
• **Đi với mệnh đề** (có chủ ngữ + động từ): because, although, even though, while, when, if
• **Đi với danh từ / V-ing:** because of, due to, despite, in spite of, during
  ví dụ: **Although** it rained, … / **Despite** the rain, …
"""),
            TheorySection(title: "Cặp liên từ và trạng từ nối", body: """
• **both A and B**, **either A or B**, **neither A nor B**, **not only A but also B**
• **However** (tuy nhiên), **Therefore** (vì vậy), **In addition** (ngoài ra), thường đứng đầu câu và có dấu phẩy theo sau
"""),
        ],
        tip: "Nhìn phía sau chỗ trống: là một mệnh đề đầy đủ thì chọn liên từ (although, because); chỉ là cụm danh từ thì chọn giới từ (despite, because of).",
        qs: [
            QRaw("The flight was delayed _____ bad weather.", ["because", "because of", "although", "so"], 1,
                 "Sau chỗ trống là cụm danh từ \"bad weather\", nên dùng giới từ \"because of\"."),
            QRaw("_____ it was raining, the event was held outdoors.", ["Despite", "Although", "Because of", "However"], 1,
                 "Sau chỗ trống là mệnh đề (it was raining) và hai vế trái nghĩa nhau, nên chọn \"Although\"."),
            QRaw("_____ the high price, the product sold well.", ["Although", "Even though", "Despite", "Because"], 2,
                 "Sau chỗ trống là cụm danh từ (the high price) và mang nghĩa nhượng bộ, nên chọn \"Despite\"."),
            QRaw("You can pay _____ by cash or by credit card.", ["both", "either", "neither", "and"], 1,
                 "Cặp \"either … or\" (hoặc … hoặc)."),
            QRaw("Sales were low this year. _____, the company decided to cut costs.", ["However", "Therefore", "Although", "Despite"], 1,
                 "Vế sau là kết quả của vế trước, nên chọn \"Therefore\" (vì vậy)."),
            QRaw("The new software is both fast _____ easy to use.", ["or", "nor", "and", "but"], 2,
                 "Cặp \"both … and\"."),
        ])
}
