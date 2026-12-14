import SwiftUI

struct Word: Identifiable, Hashable {
    let id: String
    let word: String
    let ipa: String
    let pos: String
    let meaning: String
    let example: String
    let exampleVi: String
    let topicID: String
}

struct Topic: Identifiable {
    let id: String
    let title: String
    let icon: String
    let color: Color
    let words: [Word]
}

private struct RawTopic {
    let id: String
    let title: String
    let icon: String
    let color: Color
    let text: String
}

enum Vocab {
    static let topics: [Topic] = raw.map { r in
        let words: [Word] = r.text
            .split(separator: "\n")
            .compactMap { line -> Word? in
                let f = line.split(separator: "|", omittingEmptySubsequences: false)
                    .map { $0.trimmingCharacters(in: .whitespaces) }
                guard f.count == 6 else { return nil }
                return Word(id: f[0].lowercased(), word: f[0], ipa: f[1], pos: f[2],
                            meaning: f[3], example: f[4], exampleVi: f[5], topicID: r.id)
            }
        return Topic(id: r.id, title: r.title, icon: r.icon, color: r.color, words: words)
    }

    static let all: [Word] = topics.flatMap(\.words)
    static let byID: [String: Word] = Dictionary(all.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
    static func topic(_ id: String) -> Topic? { topics.first { $0.id == id } }

    private static let raw: [RawTopic] = [
        RawTopic(id: "office", title: "Văn phòng", icon: "building.2.fill", color: .blue, text: #"""
colleague|/ˈkɑːliːɡ/|n|đồng nghiệp|My colleague will cover my shift tomorrow.|Đồng nghiệp sẽ làm thay ca của tôi ngày mai.
supervisor|/ˈsuːpərvaɪzər/|n|người quản lý trực tiếp|Please submit the form to your supervisor.|Vui lòng nộp mẫu đơn cho người quản lý của bạn.
deadline|/ˈdedlaɪn/|n|hạn chót|The deadline for the report is Friday.|Hạn chót nộp báo cáo là thứ Sáu.
assignment|/əˈsaɪnmənt/|n|nhiệm vụ được giao|She completed the assignment ahead of schedule.|Cô ấy hoàn thành nhiệm vụ sớm hơn kế hoạch.
submit|/səbˈmɪt/|v|nộp, đệ trình|All employees must submit their timesheets by noon.|Tất cả nhân viên phải nộp bảng chấm công trước buổi trưa.
memo|/ˈmemoʊ/|n|thông báo nội bộ|The manager sent a memo about the new policy.|Quản lý đã gửi thông báo nội bộ về chính sách mới.
photocopier|/ˈfoʊtoʊkɑːpiər/|n|máy photocopy|The photocopier on the third floor is out of order.|Máy photocopy ở tầng ba đang bị hỏng.
supplies|/səˈplaɪz/|n|đồ dùng, vật tư|Office supplies are kept in the storage room.|Đồ dùng văn phòng được cất trong phòng kho.
extension|/ɪkˈstenʃn/|n|số máy lẻ; sự gia hạn|You can reach me at extension 204.|Bạn có thể gọi tôi theo số máy lẻ 204.
department|/dɪˈpɑːrtmənt/|n|phòng, ban|He works in the accounting department.|Anh ấy làm ở phòng kế toán.
schedule|/ˈskedʒuːl/|n, v|lịch trình; lên lịch|The meeting is scheduled for 3 p.m.|Cuộc họp được lên lịch lúc 3 giờ chiều.
reschedule|/ˌriːˈskedʒuːl/|v|dời lịch|We need to reschedule the client visit.|Chúng ta cần dời lịch gặp khách hàng.
remind|/rɪˈmaɪnd/|v|nhắc nhở|Please remind me to call the supplier.|Hãy nhắc tôi gọi cho nhà cung cấp nhé.
responsible|/rɪˈspɑːnsəbl/|adj|chịu trách nhiệm|Ms. Park is responsible for training new staff.|Cô Park chịu trách nhiệm đào tạo nhân viên mới.
efficient|/ɪˈfɪʃnt/|adj|hiệu quả, năng suất|The new system is more efficient than the old one.|Hệ thống mới hiệu quả hơn hệ thống cũ.
workload|/ˈwɜːrkloʊd/|n|khối lượng công việc|Hiring an assistant will reduce your workload.|Thuê trợ lý sẽ giảm khối lượng công việc của bạn.
file|/faɪl/|v, n|sắp xếp hồ sơ; tập tin|Please file these documents alphabetically.|Vui lòng sắp xếp các tài liệu này theo thứ tự chữ cái.
update|/ˌʌpˈdeɪt/|v, n|cập nhật|I will update you on the project tomorrow.|Tôi sẽ cập nhật cho bạn về dự án vào ngày mai.
approve|/əˈpruːv/|v|phê duyệt|The director approved the budget.|Giám đốc đã phê duyệt ngân sách.
headquarters|/ˈhedkwɔːrtərz/|n|trụ sở chính|Our headquarters is located in Seoul.|Trụ sở chính của chúng tôi đặt tại Seoul.
"""#),
        RawTopic(id: "meeting", title: "Họp hành & Hội nghị", icon: "person.3.fill", color: .purple, text: #"""
agenda|/əˈdʒendə/|n|chương trình họp|The first item on the agenda is the budget.|Mục đầu tiên trong chương trình họp là ngân sách.
attend|/əˈtend/|v|tham dự|All managers are required to attend the meeting.|Tất cả quản lý bắt buộc phải dự cuộc họp.
conference|/ˈkɑːnfərəns/|n|hội nghị|The annual conference will be held in Hanoi.|Hội nghị thường niên sẽ được tổ chức ở Hà Nội.
presentation|/ˌpreznˈteɪʃn/|n|bài thuyết trình|Mr. Lee gave a presentation on sales results.|Ông Lee thuyết trình về kết quả bán hàng.
postpone|/poʊˈspoʊn/|v|hoãn lại|The meeting has been postponed until Monday.|Cuộc họp đã bị hoãn đến thứ Hai.
minutes|/ˈmɪnɪts/|n|biên bản cuộc họp|Could you take the minutes today?|Hôm nay bạn ghi biên bản cuộc họp được không?
discuss|/dɪˈskʌs/|v|thảo luận|We will discuss the new design this afternoon.|Chiều nay chúng ta sẽ thảo luận về thiết kế mới.
proposal|/prəˈpoʊzl/|n|bản đề xuất|The board accepted her proposal.|Ban giám đốc đã chấp nhận đề xuất của cô ấy.
participant|/pɑːrˈtɪsɪpənt/|n|người tham gia|Each participant will receive a name tag.|Mỗi người tham gia sẽ nhận một bảng tên.
venue|/ˈvenjuː/|n|địa điểm tổ chức|The venue can hold 200 guests.|Địa điểm này có thể chứa 200 khách.
handout|/ˈhændaʊt/|n|tài liệu phát tay|Handouts will be distributed at the door.|Tài liệu sẽ được phát ở cửa ra vào.
brief|/briːf/|adj, v|ngắn gọn; báo cáo tóm tắt|She briefed the team on the changes.|Cô ấy tóm tắt những thay đổi cho cả nhóm.
consensus|/kənˈsensəs/|n|sự đồng thuận|The team reached a consensus quickly.|Nhóm nhanh chóng đạt được sự đồng thuận.
convene|/kənˈviːn/|v|nhóm họp, triệu tập|The committee will convene next week.|Uỷ ban sẽ nhóm họp vào tuần tới.
feedback|/ˈfiːdbæk/|n|ý kiến phản hồi|Thank you for your helpful feedback.|Cảm ơn những góp ý hữu ích của bạn.
objective|/əbˈdʒektɪv/|n|mục tiêu|The main objective is to reduce costs.|Mục tiêu chính là giảm chi phí.
summarize|/ˈsʌməraɪz/|v|tóm tắt|Let me summarize the key points.|Để tôi tóm tắt các ý chính.
register|/ˈredʒɪstər/|v|đăng ký|Please register for the workshop online.|Vui lòng đăng ký buổi hội thảo trực tuyến.
workshop|/ˈwɜːrkʃɑːp/|n|buổi hội thảo thực hành|The workshop starts at 9 a.m.|Buổi hội thảo bắt đầu lúc 9 giờ sáng.
keynote speaker|/ˈkiːnoʊt ˈspiːkər/|n|diễn giả chính|The keynote speaker is a famous economist.|Diễn giả chính là một nhà kinh tế học nổi tiếng.
"""#),
        RawTopic(id: "hr", title: "Tuyển dụng & Nhân sự", icon: "person.crop.circle.badge.checkmark", color: .teal, text: #"""
applicant|/ˈæplɪkənt/|n|người nộp đơn, ứng viên|We received more than 100 applicants.|Chúng tôi nhận được hơn 100 người nộp đơn.
apply|/əˈplaɪ/|v|nộp đơn, ứng tuyển|She applied for the marketing position.|Cô ấy ứng tuyển vị trí marketing.
resume|/ˈrezəmeɪ/|n|sơ yếu lý lịch, CV|Please attach your resume to the email.|Vui lòng đính kèm CV của bạn vào email.
qualification|/ˌkwɑːlɪfɪˈkeɪʃn/|n|bằng cấp, trình độ|What qualifications are required for this job?|Công việc này yêu cầu bằng cấp gì?
experience|/ɪkˈspɪriəns/|n|kinh nghiệm|Applicants must have two years of experience.|Ứng viên phải có hai năm kinh nghiệm.
interview|/ˈɪntərvjuː/|n, v|buổi phỏng vấn; phỏng vấn|The interview is scheduled for Tuesday.|Buổi phỏng vấn được lên lịch vào thứ Ba.
hire|/ˈhaɪər/|v|thuê, tuyển|The company plans to hire ten new engineers.|Công ty dự định tuyển mười kỹ sư mới.
recruit|/rɪˈkruːt/|v|tuyển dụng|We are recruiting sales staff for the new store.|Chúng tôi đang tuyển nhân viên bán hàng cho cửa hàng mới.
candidate|/ˈkændɪdət/|n|ứng viên|The ideal candidate speaks English well.|Ứng viên lý tưởng nói tiếng Anh tốt.
promote|/prəˈmoʊt/|v|thăng chức; quảng bá|He was promoted to manager last year.|Anh ấy được thăng chức lên quản lý năm ngoái.
promotion|/prəˈmoʊʃn/|n|sự thăng chức; khuyến mãi|Congratulations on your promotion!|Chúc mừng bạn được thăng chức!
salary|/ˈsæləri/|n|tiền lương|The salary depends on experience.|Mức lương tuỳ theo kinh nghiệm.
benefits|/ˈbenɪfɪts/|n|phúc lợi|The job offers good benefits, including health insurance.|Công việc có phúc lợi tốt, bao gồm bảo hiểm y tế.
retire|/rɪˈtaɪər/|v|nghỉ hưu|Mr. Brown will retire at the end of the year.|Ông Brown sẽ nghỉ hưu vào cuối năm.
resign|/rɪˈzaɪn/|v|từ chức, nghỉ việc|She resigned to start her own business.|Cô ấy nghỉ việc để tự kinh doanh.
employee|/ɪmˈplɔɪiː/|n|nhân viên|Every employee has a staff ID card.|Mỗi nhân viên đều có thẻ nhân viên.
employer|/ɪmˈplɔɪər/|n|chủ, người sử dụng lao động|Your employer must pay for the training.|Chủ của bạn phải trả tiền cho khoá đào tạo.
training|/ˈtreɪnɪŋ/|n|sự đào tạo|New employees must complete a training session.|Nhân viên mới phải hoàn thành một buổi đào tạo.
evaluation|/ɪˌvæljuˈeɪʃn/|n|sự đánh giá|Performance evaluations are held every six months.|Việc đánh giá hiệu suất diễn ra mỗi sáu tháng.
position|/pəˈzɪʃn/|n|vị trí công việc|The position has already been filled.|Vị trí này đã có người.
"""#),
        RawTopic(id: "shopping", title: "Mua sắm & Đơn hàng", icon: "cart.fill", color: .orange, text: #"""
order|/ˈɔːrdər/|n, v|đơn hàng; đặt hàng|Your order will arrive in three days.|Đơn hàng của bạn sẽ đến trong ba ngày.
purchase|/ˈpɜːrtʃəs/|n, v|việc mua; mua|You can return the item within 30 days of purchase.|Bạn có thể trả hàng trong vòng 30 ngày kể từ khi mua.
receipt|/rɪˈsiːt/|n|biên lai|Please keep your receipt.|Vui lòng giữ biên lai của bạn.
refund|/ˈriːfʌnd/|n|tiền hoàn lại|Customers can get a full refund.|Khách hàng có thể được hoàn tiền đầy đủ.
exchange|/ɪksˈtʃeɪndʒ/|v, n|đổi (hàng)|I would like to exchange this shirt for a larger size.|Tôi muốn đổi chiếc áo này lấy cỡ lớn hơn.
discount|/ˈdɪskaʊnt/|n|sự giảm giá|Members get a 10 percent discount.|Thành viên được giảm giá 10 phần trăm.
warranty|/ˈwɔːrənti/|n|sự bảo hành|The laptop comes with a two-year warranty.|Máy tính xách tay được bảo hành hai năm.
in stock|/ɪn stɑːk/|phr|còn hàng|The item is currently in stock.|Mặt hàng này hiện còn hàng.
out of stock|/aʊt əv stɑːk/|phr|hết hàng|This model is out of stock.|Mẫu này đã hết hàng.
invoice|/ˈɪnvɔɪs/|n|hoá đơn thanh toán|We will send the invoice by email.|Chúng tôi sẽ gửi hoá đơn qua email.
delivery|/dɪˈlɪvəri/|n|sự giao hàng|Delivery is free for orders over $50.|Miễn phí giao hàng cho đơn trên 50 đô la.
defective|/dɪˈfektɪv/|adj|bị lỗi|The store replaced the defective item.|Cửa hàng đã thay món hàng bị lỗi.
merchandise|/ˈmɜːrtʃəndaɪz/|n|hàng hoá|All merchandise is 20 percent off this week.|Tất cả hàng hoá giảm 20 phần trăm trong tuần này.
customer|/ˈkʌstəmər/|n|khách hàng|The customer asked for a different color.|Khách hàng yêu cầu màu khác.
cashier|/kæˈʃɪr/|n|thu ngân|Please pay the cashier at the front.|Vui lòng thanh toán với thu ngân ở phía trước.
checkout|/ˈtʃekaʊt/|n|quầy thanh toán|There is a long line at the checkout.|Có một hàng dài ở quầy thanh toán.
catalog|/ˈkætəlɔːɡ/|n|danh mục sản phẩm|Our new catalog is available online.|Danh mục sản phẩm mới của chúng tôi có trên mạng.
affordable|/əˈfɔːrdəbl/|adj|giá phải chăng|The store sells affordable furniture.|Cửa hàng bán đồ nội thất giá phải chăng.
complaint|/kəmˈpleɪnt/|n|lời phàn nàn, khiếu nại|We received a complaint about late delivery.|Chúng tôi nhận được một khiếu nại về việc giao hàng trễ.
inquiry|/ɪnˈkwaɪəri/|n|câu hỏi, yêu cầu thông tin|Thank you for your inquiry about our products.|Cảm ơn bạn đã hỏi về sản phẩm của chúng tôi.
"""#),
        RawTopic(id: "travel", title: "Du lịch & Công tác", icon: "airplane", color: .cyan, text: #"""
itinerary|/aɪˈtɪnəreri/|n|lịch trình chuyến đi|I will email you the itinerary for the trip.|Tôi sẽ gửi email lịch trình chuyến đi cho bạn.
reservation|/ˌrezərˈveɪʃn/|n|sự đặt chỗ|I have a reservation under the name Kim.|Tôi đã đặt chỗ dưới tên Kim.
book|/bʊk/|v|đặt (vé, phòng)|Please book a hotel room near the airport.|Vui lòng đặt một phòng khách sạn gần sân bay.
departure|/dɪˈpɑːrtʃər/|n|sự khởi hành|The departure time has changed to 6 p.m.|Giờ khởi hành đã đổi thành 6 giờ chiều.
arrival|/əˈraɪvl/|n|sự đến nơi|Please call me upon arrival.|Vui lòng gọi cho tôi khi đến nơi.
delay|/dɪˈleɪ/|n, v|sự chậm trễ; trì hoãn|The flight was delayed by two hours.|Chuyến bay bị hoãn hai tiếng.
boarding pass|/ˈbɔːrdɪŋ pæs/|n|thẻ lên máy bay|Please show your boarding pass at the gate.|Vui lòng xuất trình thẻ lên máy bay ở cửa.
luggage|/ˈlʌɡɪdʒ/|n|hành lý|Each passenger may bring one piece of luggage.|Mỗi hành khách được mang một kiện hành lý.
passenger|/ˈpæsɪndʒər/|n|hành khách|Passengers should arrive two hours early.|Hành khách nên đến sớm hai tiếng.
accommodation|/əˌkɑːməˈdeɪʃn/|n|chỗ ở|The company will pay for your accommodation.|Công ty sẽ trả tiền chỗ ở cho bạn.
check in|/tʃek ɪn/|v|làm thủ tục (nhận phòng, lên máy bay)|You can check in after 2 p.m.|Bạn có thể nhận phòng sau 2 giờ chiều.
fare|/fer/|n|giá vé|Bus fares will increase next month.|Giá vé xe buýt sẽ tăng vào tháng tới.
destination|/ˌdestɪˈneɪʃn/|n|điểm đến|Da Nang is a popular destination.|Đà Nẵng là một điểm đến được yêu thích.
round-trip|/ˌraʊnd ˈtrɪp/|adj|khứ hồi|A round-trip ticket is cheaper.|Vé khứ hồi rẻ hơn.
business trip|/ˈbɪznəs trɪp/|n|chuyến công tác|She is on a business trip to Tokyo.|Cô ấy đang đi công tác ở Tokyo.
terminal|/ˈtɜːrmɪnl/|n|nhà ga (sân bay)|International flights leave from Terminal 2.|Các chuyến bay quốc tế khởi hành từ nhà ga số 2.
customs|/ˈkʌstəmz/|n|hải quan|It took an hour to go through customs.|Mất một tiếng để làm thủ tục hải quan.
souvenir|/ˌsuːvəˈnɪr/|n|quà lưu niệm|He bought souvenirs for his coworkers.|Anh ấy mua quà lưu niệm cho đồng nghiệp.
tour guide|/tʊr ɡaɪd/|n|hướng dẫn viên du lịch|The tour guide will meet you in the lobby.|Hướng dẫn viên sẽ gặp bạn ở sảnh.
reimburse|/ˌriːɪmˈbɜːrs/|v|hoàn trả (chi phí)|The company will reimburse your travel expenses.|Công ty sẽ hoàn trả chi phí đi lại cho bạn.
"""#),
        RawTopic(id: "dining", title: "Nhà hàng & Sự kiện", icon: "fork.knife", color: .red, text: #"""
appetizer|/ˈæpɪtaɪzər/|n|món khai vị|We ordered soup as an appetizer.|Chúng tôi gọi súp làm món khai vị.
cuisine|/kwɪˈziːn/|n|ẩm thực|The restaurant serves Italian cuisine.|Nhà hàng phục vụ ẩm thực Ý.
beverage|/ˈbevərɪdʒ/|n|đồ uống|Beverages are included in the price.|Giá đã bao gồm đồ uống.
caterer|/ˈkeɪtərər/|n|bên cung cấp đồ ăn cho tiệc|We hired a caterer for the company party.|Chúng tôi thuê bên cung cấp đồ ăn cho bữa tiệc công ty.
banquet|/ˈbæŋkwɪt/|n|tiệc lớn, yến tiệc|The awards banquet will be held on Friday.|Tiệc trao giải sẽ được tổ chức vào thứ Sáu.
reception|/rɪˈsepʃn/|n|tiệc chiêu đãi; quầy lễ tân|A reception will follow the ceremony.|Sau buổi lễ sẽ có tiệc chiêu đãi.
invitation|/ˌɪnvɪˈteɪʃn/|n|lời mời, thiệp mời|Thank you for the invitation.|Cảm ơn lời mời của bạn.
host|/hoʊst/|v, n|tổ chức; chủ tiệc|Our company will host the event this year.|Năm nay công ty chúng tôi sẽ tổ chức sự kiện.
celebrate|/ˈselɪbreɪt/|v|ăn mừng, kỷ niệm|We are celebrating our tenth year in business.|Chúng tôi đang kỷ niệm mười năm kinh doanh.
anniversary|/ˌænɪˈvɜːrsəri/|n|ngày kỷ niệm|The hotel is celebrating its 50th anniversary.|Khách sạn đang kỷ niệm 50 năm thành lập.
menu|/ˈmenjuː/|n|thực đơn|The lunch menu changes every week.|Thực đơn bữa trưa thay đổi mỗi tuần.
server|/ˈsɜːrvər/|n|người phục vụ bàn|The server brought us the wrong dish.|Người phục vụ mang nhầm món cho chúng tôi.
bill|/bɪl/|n|hoá đơn tính tiền|Could we have the bill, please?|Cho chúng tôi xin hoá đơn được không?
tip|/tɪp/|n|tiền boa; mẹo|We left a tip for the server.|Chúng tôi để lại tiền boa cho người phục vụ.
vegetarian|/ˌvedʒəˈteriən/|adj, n|ăn chay; người ăn chay|Vegetarian meals are available on request.|Có suất ăn chay nếu yêu cầu.
buffet|/bəˈfeɪ/|n|tiệc tự chọn|Breakfast is served as a buffet.|Bữa sáng được phục vụ theo kiểu tự chọn.
award|/əˈwɔːrd/|n, v|giải thưởng; trao giải|She won an award for her design.|Cô ấy giành giải thưởng cho thiết kế của mình.
ceremony|/ˈserəmoʊni/|n|buổi lễ|The opening ceremony starts at 10 a.m.|Lễ khai mạc bắt đầu lúc 10 giờ sáng.
attendee|/əˌtenˈdiː/|n|người tham dự|All attendees will receive a free gift.|Tất cả người tham dự sẽ nhận một món quà miễn phí.
RSVP|/ˌɑːr es viː ˈpiː/|v|xác nhận tham dự|Please RSVP by May 5.|Vui lòng xác nhận tham dự trước ngày 5 tháng 5.
"""#),
        RawTopic(id: "finance", title: "Tài chính & Ngân hàng", icon: "banknote.fill", color: .green, text: #"""
budget|/ˈbʌdʒɪt/|n|ngân sách|We must stay within the budget.|Chúng ta phải chi tiêu trong giới hạn ngân sách.
expense|/ɪkˈspens/|n|chi phí|Travel expenses will be paid by the company.|Chi phí đi lại sẽ do công ty chi trả.
revenue|/ˈrevənuː/|n|doanh thu|Revenue increased by 12 percent this year.|Doanh thu tăng 12 phần trăm trong năm nay.
profit|/ˈprɑːfɪt/|n|lợi nhuận|The company made a large profit last quarter.|Công ty có lợi nhuận lớn trong quý trước.
loss|/lɔːs/|n|sự thua lỗ|The store reported a loss for the year.|Cửa hàng báo lỗ trong năm.
account|/əˈkaʊnt/|n|tài khoản|I would like to open a savings account.|Tôi muốn mở một tài khoản tiết kiệm.
deposit|/dɪˈpɑːzɪt/|n, v|tiền gửi, tiền cọc; gửi tiền|A deposit of $100 is required.|Cần đặt cọc 100 đô la.
withdraw|/wɪðˈdrɔː/|v|rút (tiền)|You can withdraw cash at any ATM.|Bạn có thể rút tiền mặt ở bất kỳ cây ATM nào.
transaction|/trænˈzækʃn/|n|giao dịch|Each transaction is recorded online.|Mỗi giao dịch đều được ghi lại trên mạng.
loan|/loʊn/|n|khoản vay|The bank approved the loan quickly.|Ngân hàng phê duyệt khoản vay nhanh chóng.
interest rate|/ˈɪntrəst reɪt/|n|lãi suất|The interest rate is 5 percent a year.|Lãi suất là 5 phần trăm một năm.
payment|/ˈpeɪmənt/|n|khoản thanh toán|Payment is due at the end of the month.|Hạn thanh toán là cuối tháng.
balance|/ˈbæləns/|n|số dư|Please check your account balance.|Vui lòng kiểm tra số dư tài khoản.
investment|/ɪnˈvestmənt/|n|sự đầu tư|The new factory is a large investment.|Nhà máy mới là một khoản đầu tư lớn.
accountant|/əˈkaʊntənt/|n|kế toán viên|Our accountant prepares the tax forms.|Kế toán của chúng tôi chuẩn bị các tờ khai thuế.
audit|/ˈɔːdɪt/|n, v|kiểm toán|The annual audit will begin next week.|Đợt kiểm toán hằng năm sẽ bắt đầu vào tuần tới.
fiscal year|/ˈfɪskl jɪr/|n|năm tài chính|The fiscal year ends in March.|Năm tài chính kết thúc vào tháng Ba.
quarter|/ˈkwɔːrtər/|n|quý (3 tháng)|Sales rose in the second quarter.|Doanh số tăng trong quý hai.
estimate|/ˈestɪmət/|n|bản ước tính, báo giá|The contractor gave us a cost estimate.|Nhà thầu đã gửi chúng tôi bản ước tính chi phí.
overdue|/ˌoʊvərˈduː/|adj|quá hạn|This invoice is two weeks overdue.|Hoá đơn này đã quá hạn hai tuần.
"""#),
        RawTopic(id: "marketing", title: "Marketing & Bán hàng", icon: "megaphone.fill", color: .pink, text: #"""
advertisement|/ˌædvərˈtaɪzmənt/|n|quảng cáo|We placed an advertisement in the newspaper.|Chúng tôi đăng một quảng cáo trên báo.
campaign|/kæmˈpeɪn/|n|chiến dịch|The new campaign targets young customers.|Chiến dịch mới nhắm đến khách hàng trẻ.
launch|/lɔːntʃ/|v, n|ra mắt|The company will launch a new phone in May.|Công ty sẽ ra mắt điện thoại mới vào tháng Năm.
survey|/ˈsɜːrveɪ/|n|cuộc khảo sát|Please complete our customer survey.|Vui lòng hoàn thành khảo sát khách hàng của chúng tôi.
competitor|/kəmˈpetɪtər/|n|đối thủ cạnh tranh|Our prices are lower than our competitors.|Giá của chúng tôi thấp hơn các đối thủ.
market share|/ˈmɑːrkɪt ʃer/|n|thị phần|The firm wants to increase its market share.|Công ty muốn tăng thị phần.
target|/ˈtɑːrɡɪt/|v, n|nhắm tới; mục tiêu|We reached our sales target.|Chúng tôi đã đạt mục tiêu doanh số.
brand|/brænd/|n|thương hiệu|The brand is popular among teenagers.|Thương hiệu này được thanh thiếu niên yêu thích.
consumer|/kənˈsuːmər/|n|người tiêu dùng|Consumers want cheaper products.|Người tiêu dùng muốn sản phẩm rẻ hơn.
demand|/dɪˈmænd/|n|nhu cầu|Demand for electric cars is growing.|Nhu cầu về xe điện đang tăng.
client|/ˈklaɪənt/|n|khách hàng (dịch vụ)|I have a meeting with a client at noon.|Tôi có cuộc hẹn với khách hàng lúc trưa.
negotiate|/nɪˈɡoʊʃieɪt/|v|đàm phán|We negotiated a better price with the supplier.|Chúng tôi đàm phán được giá tốt hơn với nhà cung cấp.
representative|/ˌreprɪˈzentətɪv/|n|người đại diện, nhân viên|A sales representative will contact you soon.|Nhân viên kinh doanh sẽ sớm liên hệ với bạn.
sales figures|/seɪlz ˈfɪɡjərz/|n|số liệu bán hàng|The sales figures for May look good.|Số liệu bán hàng tháng Năm trông khả quan.
strategy|/ˈstrætədʒi/|n|chiến lược|We need a new marketing strategy.|Chúng ta cần một chiến lược marketing mới.
feature|/ˈfiːtʃər/|n, v|tính năng; giới thiệu nổi bật|The new model has several useful features.|Mẫu mới có vài tính năng hữu ích.
sample|/ˈsæmpl/|n|hàng mẫu|Free samples are available at the counter.|Có hàng mẫu miễn phí tại quầy.
trend|/trend/|n|xu hướng|Online shopping is a growing trend.|Mua sắm trực tuyến là một xu hướng đang phát triển.
exceed|/ɪkˈsiːd/|v|vượt quá|Sales exceeded our expectations.|Doanh số vượt mong đợi của chúng tôi.
expand|/ɪkˈspænd/|v|mở rộng|The company plans to expand into Asia.|Công ty dự định mở rộng sang châu Á.
"""#),
        RawTopic(id: "logistics", title: "Sản xuất & Kho vận", icon: "shippingbox.fill", color: .brown, text: #"""
shipment|/ˈʃɪpmənt/|n|lô hàng|The shipment arrived this morning.|Lô hàng đã đến sáng nay.
warehouse|/ˈwerhaʊs/|n|nhà kho|The boxes are stored in the warehouse.|Các thùng hàng được cất trong nhà kho.
inventory|/ˈɪnvəntɔːri/|n|hàng tồn kho; kiểm kê|We check our inventory every Friday.|Chúng tôi kiểm kê hàng tồn kho mỗi thứ Sáu.
supplier|/səˈplaɪər/|n|nhà cung cấp|We changed suppliers to cut costs.|Chúng tôi đổi nhà cung cấp để cắt giảm chi phí.
factory|/ˈfæktəri/|n|nhà máy|The factory produces 500 cars a day.|Nhà máy sản xuất 500 xe mỗi ngày.
assembly line|/əˈsembli laɪn/|n|dây chuyền lắp ráp|Workers on the assembly line wear gloves.|Công nhân trên dây chuyền lắp ráp đeo găng tay.
produce|/prəˈduːs/|v|sản xuất|The plant produces plastic parts.|Nhà máy sản xuất các linh kiện nhựa.
quality control|/ˈkwɑːləti kənˈtroʊl/|n|kiểm soát chất lượng|Every product goes through quality control.|Mọi sản phẩm đều qua khâu kiểm soát chất lượng.
equipment|/ɪˈkwɪpmənt/|n|thiết bị|The lab bought new equipment.|Phòng thí nghiệm đã mua thiết bị mới.
machinery|/məˈʃiːnəri/|n|máy móc|Heavy machinery must be checked daily.|Máy móc hạng nặng phải được kiểm tra hằng ngày.
package|/ˈpækɪdʒ/|n|kiện hàng, bưu kiện|A package was delivered to the front desk.|Một kiện hàng đã được giao tới quầy lễ tân.
ship|/ʃɪp/|v|gửi hàng, vận chuyển|We will ship your order tomorrow.|Chúng tôi sẽ gửi đơn hàng của bạn vào ngày mai.
track|/træk/|v|theo dõi|You can track your package online.|Bạn có thể theo dõi bưu kiện trên mạng.
freight|/freɪt/|n|hàng hoá vận chuyển; cước vận chuyển|The freight will be sent by sea.|Hàng hoá sẽ được gửi bằng đường biển.
distribute|/dɪˈstrɪbjuːt/|v|phân phối|The company distributes its products nationwide.|Công ty phân phối sản phẩm trên toàn quốc.
manufacturer|/ˌmænjuˈfæktʃərər/|n|nhà sản xuất|Contact the manufacturer for repairs.|Liên hệ nhà sản xuất để sửa chữa.
capacity|/kəˈpæsəti/|n|công suất; sức chứa|The factory is running at full capacity.|Nhà máy đang chạy hết công suất.
safety regulations|/ˈseɪfti ˌreɡjuˈleɪʃnz/|n|quy định an toàn|All staff must follow safety regulations.|Tất cả nhân viên phải tuân theo quy định an toàn.
inspect|/ɪnˈspekt/|v|kiểm tra, thanh tra|Officials will inspect the building on Monday.|Cán bộ sẽ kiểm tra toà nhà vào thứ Hai.
fragile|/ˈfrædʒl/|adj|dễ vỡ|Handle this box with care; it is fragile.|Hãy cầm thùng này cẩn thận, nó dễ vỡ.
"""#),
        RawTopic(id: "contract", title: "Hợp đồng & Quy định", icon: "doc.text.fill", color: .indigo, text: #"""
contract|/ˈkɑːntrækt/|n|hợp đồng|Please read the contract carefully before signing.|Vui lòng đọc kỹ hợp đồng trước khi ký.
agreement|/əˈɡriːmənt/|n|bản thoả thuận|Both companies signed the agreement.|Cả hai công ty đã ký bản thoả thuận.
terms|/tɜːrmz/|n|điều khoản|The terms of the contract are clear.|Các điều khoản của hợp đồng rất rõ ràng.
sign|/saɪn/|v|ký|Please sign at the bottom of the page.|Vui lòng ký ở cuối trang.
renew|/rɪˈnuː/|v|gia hạn|We decided to renew the contract for one more year.|Chúng tôi quyết định gia hạn hợp đồng thêm một năm.
expire|/ɪkˈspaɪər/|v|hết hạn|My passport expires next month.|Hộ chiếu của tôi hết hạn vào tháng tới.
clause|/klɔːz/|n|điều khoản (cụ thể)|This clause explains the payment schedule.|Điều khoản này giải thích lịch thanh toán.
policy|/ˈpɑːləsi/|n|chính sách|Our return policy allows refunds within 14 days.|Chính sách đổi trả cho phép hoàn tiền trong 14 ngày.
comply|/kəmˈplaɪ/|v|tuân thủ|All factories must comply with the new rules.|Tất cả nhà máy phải tuân thủ quy định mới.
regulation|/ˌreɡjuˈleɪʃn/|n|quy định|New regulations take effect in July.|Các quy định mới có hiệu lực từ tháng Bảy.
obligation|/ˌɑːblɪˈɡeɪʃn/|n|nghĩa vụ|You have no obligation to buy anything.|Bạn không có nghĩa vụ phải mua gì cả.
confidential|/ˌkɑːnfɪˈdenʃl/|adj|bảo mật, kín|This information is strictly confidential.|Thông tin này được bảo mật nghiêm ngặt.
tenant|/ˈtenənt/|n|người thuê nhà|The tenant pays rent on the first of each month.|Người thuê trả tiền nhà vào ngày đầu mỗi tháng.
lease|/liːs/|n, v|hợp đồng thuê; cho thuê|We signed a two-year lease for the office.|Chúng tôi ký hợp đồng thuê văn phòng hai năm.
landlord|/ˈlændlɔːrd/|n|chủ nhà (cho thuê)|The landlord fixed the broken window.|Chủ nhà đã sửa cửa sổ bị vỡ.
valid|/ˈvælɪd/|adj|có hiệu lực, hợp lệ|This coupon is valid until June 30.|Phiếu giảm giá này có hiệu lực đến ngày 30 tháng 6.
party|/ˈpɑːrti/|n|bên (trong hợp đồng); bữa tiệc|Both parties agreed to the changes.|Cả hai bên đều đồng ý với các thay đổi.
effective|/ɪˈfektɪv/|adj|có hiệu lực; hiệu quả|The new policy is effective immediately.|Chính sách mới có hiệu lực ngay lập tức.
signature|/ˈsɪɡnətʃər/|n|chữ ký|We need your signature on this form.|Chúng tôi cần chữ ký của bạn trên mẫu đơn này.
penalty|/ˈpenəlti/|n|tiền phạt, hình phạt|There is a penalty for late payment.|Thanh toán trễ sẽ bị phạt.
"""#),
        RawTopic(id: "tech", title: "Công nghệ & Thiết bị", icon: "desktopcomputer", color: .gray, text: #"""
install|/ɪnˈstɔːl/|v|cài đặt, lắp đặt|A technician will install the new printer.|Kỹ thuật viên sẽ lắp đặt máy in mới.
software|/ˈsɔːftwer/|n|phần mềm|The accounting software is easy to use.|Phần mềm kế toán dễ sử dụng.
device|/dɪˈvaɪs/|n|thiết bị|Please turn off all electronic devices.|Vui lòng tắt tất cả thiết bị điện tử.
malfunction|/ˌmælˈfʌŋkʃn/|n, v|sự trục trặc; trục trặc|The elevator malfunctioned this morning.|Thang máy bị trục trặc sáng nay.
technician|/tekˈnɪʃn/|n|kỹ thuật viên|Call a technician if the machine stops.|Hãy gọi kỹ thuật viên nếu máy ngừng chạy.
repair|/rɪˈper/|v, n|sửa chữa|The repair will take about two hours.|Việc sửa chữa sẽ mất khoảng hai tiếng.
upgrade|/ˌʌpˈɡreɪd/|v, n|nâng cấp|We will upgrade all computers next month.|Chúng tôi sẽ nâng cấp tất cả máy tính vào tháng tới.
password|/ˈpæswɜːrd/|n|mật khẩu|Change your password every three months.|Hãy đổi mật khẩu ba tháng một lần.
log in|/lɔːɡ ɪn/|v|đăng nhập|You need an employee ID to log in.|Bạn cần mã nhân viên để đăng nhập.
download|/ˌdaʊnˈloʊd/|v|tải xuống|You can download the form from our website.|Bạn có thể tải mẫu đơn từ trang web của chúng tôi.
attachment|/əˈtætʃmənt/|n|tệp đính kèm|Please see the attachment for details.|Vui lòng xem tệp đính kèm để biết chi tiết.
database|/ˈdeɪtəbeɪs/|n|cơ sở dữ liệu|Customer information is stored in a database.|Thông tin khách hàng được lưu trong cơ sở dữ liệu.
network|/ˈnetwɜːrk/|n|mạng (máy tính)|The network will be down for one hour.|Mạng sẽ ngừng hoạt động trong một giờ.
instructions|/ɪnˈstrʌkʃnz/|n|hướng dẫn|Follow the instructions on the screen.|Làm theo hướng dẫn trên màn hình.
manual|/ˈmænjuəl/|n|sách hướng dẫn sử dụng|Read the user manual before using the device.|Đọc sách hướng dẫn trước khi dùng thiết bị.
maintenance|/ˈmeɪntənəns/|n|sự bảo trì|The system is closed for maintenance tonight.|Hệ thống tạm ngừng để bảo trì tối nay.
operate|/ˈɑːpəreɪt/|v|vận hành|Only trained staff may operate this machine.|Chỉ nhân viên đã qua đào tạo mới được vận hành máy này.
compatible|/kəmˈpætəbl/|adj|tương thích|This charger is compatible with most phones.|Bộ sạc này tương thích với hầu hết điện thoại.
troubleshoot|/ˈtrʌblʃuːt/|v|khắc phục sự cố|The IT team will troubleshoot the problem.|Đội IT sẽ khắc phục sự cố.
backup|/ˈbækʌp/|n|bản sao lưu|Always make a backup of important files.|Luôn sao lưu các tập tin quan trọng.
"""#),
        RawTopic(id: "housing", title: "Nhà ở & Cơ sở vật chất", icon: "house.fill", color: .mint, text: #"""
renovation|/ˌrenəˈveɪʃn/|n|sự cải tạo, sửa sang|The lobby is closed for renovation.|Sảnh đang đóng cửa để cải tạo.
construction|/kənˈstrʌkʃn/|n|sự xây dựng|Construction of the new bridge will begin soon.|Việc xây cây cầu mới sẽ sớm bắt đầu.
property|/ˈprɑːpərti/|n|bất động sản, tài sản|The company owns several properties downtown.|Công ty sở hữu vài bất động sản ở trung tâm.
real estate agent|/ˈriːəl ɪˈsteɪt ˈeɪdʒənt/|n|nhân viên môi giới nhà đất|A real estate agent showed us the apartment.|Một nhân viên môi giới dẫn chúng tôi xem căn hộ.
utilities|/juːˈtɪlətiz/|n|các tiện ích (điện, nước, gas)|The rent includes utilities.|Tiền thuê đã bao gồm điện nước.
spacious|/ˈspeɪʃəs/|adj|rộng rãi|The new office is bright and spacious.|Văn phòng mới sáng sủa và rộng rãi.
furnished|/ˈfɜːrnɪʃt/|adj|có sẵn nội thất|We are looking for a furnished apartment.|Chúng tôi đang tìm căn hộ có sẵn nội thất.
resident|/ˈrezɪdənt/|n|cư dân|Residents may use the gym for free.|Cư dân được dùng phòng tập miễn phí.
facility|/fəˈsɪləti/|n|cơ sở, tiện nghi|The sports facility opens at 6 a.m.|Khu thể thao mở cửa lúc 6 giờ sáng.
parking lot|/ˈpɑːrkɪŋ lɑːt/|n|bãi đỗ xe|The parking lot is behind the building.|Bãi đỗ xe nằm phía sau toà nhà.
entrance|/ˈentrəns/|n|lối vào|Please use the side entrance.|Vui lòng đi lối vào bên hông.
elevator|/ˈelɪveɪtər/|n|thang máy|Take the elevator to the fifth floor.|Đi thang máy lên tầng năm.
stairs|/sterz/|n|cầu thang bộ|The man is walking down the stairs.|Người đàn ông đang đi xuống cầu thang.
plumber|/ˈplʌmər/|n|thợ sửa ống nước|We called a plumber to fix the leak.|Chúng tôi gọi thợ sửa ống nước để sửa chỗ rò rỉ.
relocate|/ˌriːˈloʊkeɪt/|v|di dời, chuyển đến nơi khác|The office will relocate to the city center.|Văn phòng sẽ chuyển về trung tâm thành phố.
neighborhood|/ˈneɪbərhʊd/|n|khu phố, khu vực lân cận|There are many cafes in this neighborhood.|Khu phố này có nhiều quán cà phê.
rent|/rent/|n, v|tiền thuê; thuê|The rent is due on the first of the month.|Tiền thuê phải trả vào đầu tháng.
move in|/muːv ɪn/|v|dọn vào ở|The new tenants will move in on Saturday.|Người thuê mới sẽ dọn vào vào thứ Bảy.
inspection|/ɪnˈspekʃn/|n|sự kiểm tra|The building passed the safety inspection.|Toà nhà đã vượt qua đợt kiểm tra an toàn.
landscaping|/ˈlændskeɪpɪŋ/|n|việc chăm sóc cảnh quan|The landscaping crew is cutting the grass.|Đội chăm sóc cảnh quan đang cắt cỏ.
"""#),
    ]
}
