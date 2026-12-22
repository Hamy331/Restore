import 'package:restore/core/constants/app_icons.dart';

import '../policy_models.dart';

typedef _T = PolicyText;

const safetyPolicy = Policy(
  id: 'safety',
  group: PolicyGroup.community,
  icon: AppIcons.shield,
  revised: false,
  title: _T('Mua bán an toàn', 'Trading safely'),
  summary: _T(
    'Gặp mặt, thanh toán và dấu hiệu lừa đảo cần tránh.',
    'Meeting up, paying and the warning signs of a scam.',
  ),
  lead: _T(
    'Hai bên tự thỏa thuận gặp mặt, giao hàng và thanh toán. Những cách dưới đây giúp bạn giảm rủi ro.',
    'Both sides arrange the meet-up, delivery and payment themselves. These steps help you lower the risk.',
  ),
  sections: [
    PolicySection(_T('Khi gặp và thanh toán', 'Meeting and paying'), [
      PolicyBullets([
        _T(
          'Gặp ở nơi công cộng, đông người, ban ngày. Kiểm tra hàng trước khi trả tiền.',
          'Meet in a busy public place in daylight. Check the item before you pay.',
        ),
        _T(
          'Hạn chế chuyển cọc cho người chưa gặp. Khi chuyển khoản, đối chiếu đúng tên chủ tài khoản.',
          'Avoid paying deposits to people you have not met. When transferring, check the account holder\'s name.',
        ),
        _T(
          'Giữ trao đổi trong chat RoundStore. Đây là căn cứ khi bạn cần báo cáo.',
          'Keep the conversation in RoundStore chat. It is your evidence if you need to report someone.',
        ),
      ]),
    ]),
    PolicySection(_T('Dấu hiệu lừa đảo', 'Signs of a scam'), [
      PolicyBullets([
        _T(
          'Giá rẻ bất thường, lời mời chuyển sang ứng dụng khác ngay, hoặc thúc ép thanh toán gấp.',
          'Prices that are too good, pressure to move to another app, or urgent payment demands.',
        ),
        _T(
          'Người tự nhận là RoundStore để hỏi thông tin. RoundStore không bao giờ hỏi mã OTP, mật khẩu hay gửi link thanh toán qua chat.',
          'Someone claiming to be RoundStore and asking for details. RoundStore never asks for OTP codes or passwords, and never sends payment links in chat.',
        ),
      ]),
      PolicyNote(
        _T(
          'Thấy dấu hiệu lừa đảo: dừng giao dịch, chặn và báo cáo người dùng đó.',
          'If something looks like a scam: stop, block and report the user.',
        ),
        warning: true,
      ),
    ]),
  ],
  related: ['reports', 'offers', 'prohibited'],
);

const reviewsPolicy = Policy(
  id: 'reviews',
  group: PolicyGroup.community,
  icon: AppIcons.star,
  revised: false,
  title: _T('Đánh giá hai chiều', 'Two-way reviews'),
  summary: _T(
    'Ai được đánh giá, trong bao lâu và khi nào hiện ra.',
    'Who can review, for how long and when reviews appear.',
  ),
  lead: _T(
    'Ngay khi người bán chấp nhận đề nghị, cả hai có thể đánh giá nhau từ nút Đánh giá trong chat, mục Đánh giá của tôi hoặc thông báo nhắc đánh giá.',
    'As soon as the seller accepts an offer, both sides can review each other from the Review button in chat, My reviews, or the reminder notification.',
  ),
  facts: [
    (_T('30 ngày', '30 days'), _T('để bắt đầu đánh giá', 'to start a review')),
    (
      _T('7 ngày', '7 days'),
      _T('chờ bên còn lại đánh giá', 'to wait for the other side'),
    ),
    (
      _T('1 lần', 'Once'),
      _T('đánh giá cho mỗi tin', 'per listing for each person'),
    ),
  ],
  sections: [
    PolicySection(_T('Tiêu chí đánh giá', 'What you rate'), [
      PolicyParagraph(
        _T(
          'Mỗi đánh giá gồm 1–5 sao, các tiêu chí chọn nhanh và nhận xét.',
          'Each review has 1–5 stars, quick tags and a comment.',
        ),
      ),
      PolicyTable(
        flex: [1, 1],
        header: [
          _T('Người mua đánh giá người bán', 'Buyers rate sellers on'),
          _T('Người bán đánh giá người mua', 'Sellers rate buyers on'),
        ],
        rows: [
          [
            _T('Giao tiếp tốt', 'Good communication'),
            _T('Giao tiếp tốt', 'Good communication'),
          ],
          [_T('Đúng giờ', 'Punctual'), _T('Đúng giờ', 'Punctual')],
          [
            _T('Giữ đúng thỏa thuận', 'Kept the deal'),
            _T('Giữ đúng thỏa thuận', 'Kept the deal'),
          ],
          [
            _T('Sản phẩm đúng mô tả', 'Item as described'),
            _T('Thanh toán đúng cam kết', 'Paid as agreed'),
          ],
          [
            _T('Thái độ nhiệt tình', 'Helpful attitude'),
            _T('Thái độ lịch sự', 'Polite'),
          ],
        ],
      ),
    ]),
    PolicySection(_T('Thời hạn và công khai', 'Deadlines and publishing'), [
      PolicyTable(
        flex: [1, 1],
        header: [_T('Quy định', 'Rule'), _T('Thời hạn', 'Timing')],
        rows: [
          [
            _T('Bắt đầu đánh giá', 'Start a review'),
            _T(
              'Trong 30 ngày kể từ khi chấp nhận đề nghị',
              'Within 30 days of the accepted offer',
            ),
          ],
          [
            _T('Chờ bên còn lại', 'Wait for the other side'),
            _T(
              '7 ngày kể từ đánh giá đầu tiên',
              '7 days from the first review',
            ),
          ],
          [
            _T('Cả hai đã đánh giá', 'Both reviewed'),
            _T('Công khai ngay', 'Published at once'),
          ],
          [
            _T('Chỉ một bên đánh giá', 'Only one reviewed'),
            _T('Công khai sau đủ 7 ngày', 'Published after 7 days'),
          ],
          [
            _T('Không ai đánh giá trong 30 ngày', 'Nobody reviewed in 30 days'),
            _T('Đóng quyền đánh giá', 'Reviews close'),
          ],
        ],
      ),
      PolicyParagraph(
        _T(
          'Nếu đánh giá đầu tiên được gửi vào ngày thứ 30, bên còn lại vẫn có đủ 7 ngày để đánh giá.',
          'If the first review lands on day 30, the other side still gets the full 7 days.',
        ),
      ),
      PolicySubheading(_T('Ví dụ', 'Example')),
      PolicySteps([
        (
          _T('Ngày 1', 'Day 1'),
          _T(
            'Người mua đánh giá người bán 2 sao. Chưa công khai.',
            'The buyer gives the seller 2 stars. Not published yet.',
          ),
        ),
        (
          _T('Ngày 3', 'Day 3'),
          _T(
            'Người bán đánh giá người mua 5 sao. Cả hai được công khai.',
            'The seller gives the buyer 5 stars. Both are published.',
          ),
        ),
        (
          _T('Hoặc ngày 8', 'Or day 8'),
          _T(
            'Nếu người bán chưa đánh giá, đánh giá 2 sao được công khai.',
            'If the seller never reviewed, the 2-star review is published.',
          ),
        ),
      ]),
    ]),
    PolicySection(_T('Quy tắc', 'Rules'), [
      PolicyBullets([
        _T(
          'Trong thời gian chờ, bên kia chỉ biết bạn đã đánh giá và thời hạn còn lại. Số sao, tiêu chí và nhận xét được giữ kín.',
          'While waiting, the other side only sees that you reviewed and how long is left. Stars, tags and comment stay hidden.',
        ),
        _T(
          'Bạn có thể sửa đánh giá trước khi công khai. Sau khi công khai, đánh giá không sửa được và lượt đánh giá của thỏa thuận đóng lại.',
          'You can edit your review until it is published. After that it is locked and the agreement\'s reviews close.',
        ),
        _T(
          'Mỗi người chỉ đánh giá một lần cho cùng cặp giao dịch trên một tin, dù đã gửi nhiều đề nghị.',
          'Each person reviews once per pair of members per listing, however many offers were sent.',
        ),
        _T(
          'Người nhận được phản hồi công khai một lần cho mỗi đánh giá.',
          'The person reviewed can post one public reply to each review.',
        ),
        _T(
          'Điểm trung bình chỉ tính các đánh giá đã công khai và chưa bị gỡ.',
          'Average ratings count only published reviews that have not been removed.',
        ),
        _T(
          'Đánh giá lặp lại giữa cùng hai tài khoản trong thời gian ngắn có thể được xem xét trước khi tính vào điểm.',
          'Repeated reviews between the same two accounts in a short time may be checked before they count.',
        ),
        _T(
          'Đánh giá cũ trước khi áp dụng luồng mới vẫn được giữ trên hồ sơ.',
          'Reviews written before the new flow stay on profiles.',
        ),
      ]),
    ]),
    PolicySection(_T('Trường hợp đặc biệt', 'Special cases'), [
      PolicyTable(
        flex: [1, 1],
        header: [_T('Trường hợp', 'Case'), _T('Quyền đánh giá', 'Can review?')],
        rows: [
          [
            _T('Chỉ nhắn tin hỏi sản phẩm', 'Only chatted about the item'),
            _T('Chưa có', 'No'),
          ],
          [
            _T('Đề nghị đang chờ hoặc bị từ chối', 'Offer pending or rejected'),
            _T('Chưa có', 'No'),
          ],
          [
            _T('Đã chấp nhận nhưng không gặp mặt', 'Accepted but never met'),
            _T('Có', 'Yes'),
          ],
          [
            _T(
              'Đã chấp nhận nhưng mua bán thất bại',
              'Accepted but the sale fell through',
            ),
            _T('Có', 'Yes'),
          ],
          [
            _T('Một bên chặn người còn lại', 'One side blocked the other'),
            _T('Giữ quyền đã phát sinh', 'Existing right is kept'),
          ],
          [
            _T('Một bên xóa hoặc ẩn hội thoại', 'One side deleted the chat'),
            _T('Vẫn còn trong Đánh giá của tôi', 'Still listed in My reviews'),
          ],
          [
            _T(
              'Hai người giao dịch sản phẩm khác',
              'Same two people, another item',
            ),
            _T('Có lượt đánh giá mới', 'A new review is allowed'),
          ],
        ],
      ),
    ]),
  ],
  related: ['offers', 'conduct', 'reports'],
);

const conductPolicy = Policy(
  id: 'conduct',
  group: PolicyGroup.community,
  icon: AppIcons.chat,
  title: _T('Quy tắc cộng đồng', 'Community rules'),
  summary: _T(
    'Áp dụng cho tin đăng, chat, đánh giá và Bảng tin.',
    'For listings, chat, reviews and the Feed.',
  ),
  lead: _T(
    'Áp dụng cho tin đăng, chat, đánh giá, phản hồi và bài viết, bình luận trên Bảng tin.',
    'These apply to listings, chat, reviews, replies, and posts and comments on the Feed.',
  ),
  sections: [
    PolicySection(_T('Không được phép', 'Not allowed'), [
      PolicyBullets([
        _T(
          'Xúc phạm, phân biệt đối xử, đe dọa hoặc quấy rối.',
          'Insults, discrimination, threats or harassment.',
        ),
        _T(
          'Công khai thông tin cá nhân của người khác: số điện thoại, địa chỉ, giấy tờ tùy thân, số tài khoản, hình ảnh.',
          'Sharing someone else\'s personal details: phone number, address, ID documents, bank account or photos.',
        ),
        _T(
          'Nội dung không liên quan đến giao dịch như quảng cáo hoặc liên kết ra ngoài.',
          'Content unrelated to the trade, such as ads or outside links.',
        ),
      ]),
    ]),
    PolicySection(_T('Đánh giá trung thực', 'Honest reviews'), [
      PolicyParagraph(
        _T(
          'Đánh giá phải dựa trên trải nghiệm thực tế. Nhận xét tiêu cực nhưng trung thực vẫn được giữ lại.',
          'Reviews must reflect what actually happened. Honest negative feedback stays up.',
        ),
      ),
      PolicyBullets([
        _T(
          'Không đánh giá giả, tự đánh giá bằng tài khoản phụ hoặc thông đồng tăng sao.',
          'No fake reviews, reviewing yourself from a second account, or trading stars.',
        ),
        _T(
          'Không đổi quà, giảm giá hay tiền để lấy đánh giá tốt.',
          'No gifts, discounts or money in exchange for good reviews.',
        ),
        _T(
          'Không đe dọa để buộc người khác đánh giá hoặc sửa đánh giá.',
          'No pressuring someone to leave or change a review.',
        ),
      ]),
    ]),
    PolicySection(_T('Bài viết trên Bảng tin', 'Posts on the Feed'), [
      PolicyTable(
        flex: [1, 1],
        header: [
          _T('Tài khoản', 'Account'),
          _T('Số bài mỗi ngày', 'Posts per day'),
        ],
        rows: [
          [_T('Cá nhân', 'Personal'), _T('1 bài', '1 post')],
          [
            _T('Professional và Đối tác', 'Professional and Partner'),
            _T('3 bài', '3 posts'),
          ],
        ],
      ),
      PolicyParagraph(
        _T(
          'Số bài tính theo ngày, giờ Việt Nam, tách riêng với lượt đăng tin bán hàng.',
          'The limit resets daily, Vietnam time, and is separate from your listing quota.',
        ),
      ),
    ]),
  ],
  related: ['reports', 'reviews', 'listings'],
);

const reportsPolicy = Policy(
  id: 'reports',
  group: PolicyGroup.community,
  icon: AppIcons.report,
  title: _T(
    'Báo cáo, xử lý vi phạm và khiếu nại',
    'Reports, enforcement and appeals',
  ),
  summary: _T(
    'Cách báo cáo, các mức xử lý và quyền khiếu nại.',
    'How to report, what happens next and how to appeal.',
  ),
  lead: _T(
    'Bạn có thể báo cáo tin đăng, người dùng, đánh giá và bài viết trên Bảng tin. Quản trị viên xem xét rồi quyết định giữ hoặc gỡ.',
    'You can report listings, users, reviews and Feed posts. Moderators review each report and decide whether to keep or remove the content.',
  ),
  facts: [
    (
      _T('3 ngày', '3 days'),
      _T('làm việc để xem xét báo cáo', 'working days to review a report'),
    ),
    (
      _T('14 ngày', '14 days'),
      _T('để khiếu nại một quyết định', 'to appeal a decision'),
    ),
  ],
  sections: [
    PolicySection(_T('Khi có báo cáo', 'When something is reported'), [
      PolicyBullets([
        _T(
          'Nội dung lộ thông tin cá nhân hoặc vi phạm nghiêm trọng có thể bị tạm ẩn ngay trong lúc chờ xem xét.',
          'Content that exposes personal details or is seriously harmful can be hidden right away while it is reviewed.',
        ),
        _T(
          'Người viết được thông báo khi đánh giá bị gỡ. Số lượt đánh giá và điểm trung bình được tính lại.',
          'The author is told when a review is removed. The review count and average rating are recalculated.',
        ),
        _T(
          'RoundStore không gỡ đánh giá chỉ vì nó tiêu cực.',
          'RoundStore does not remove a review just because it is negative.',
        ),
        _T(
          'Cố ý báo cáo sai sự thật nhiều lần để hạ uy tín người khác cũng là vi phạm.',
          'Repeatedly filing false reports to damage someone\'s reputation is itself a violation.',
        ),
      ]),
    ]),
    PolicySection(_T('Các mức xử lý', 'Enforcement levels'), [
      PolicyTable(
        flex: [2, 3],
        header: [_T('Biện pháp', 'Action'), _T('Áp dụng khi', 'Used when')],
        rows: [
          [
            _T('Nhắc nhở', 'Warning'),
            _T('Vi phạm nhẹ lần đầu', 'A first, minor violation'),
          ],
          [
            _T('Gỡ nội dung', 'Removal'),
            _T(
              'Tin đăng, đánh giá hoặc phản hồi vi phạm',
              'A listing, review or reply breaks the rules',
            ),
          ],
          [
            _T('Hạn chế tính năng', 'Feature limits'),
            _T(
              'Tạm khóa trả giá, đánh giá hoặc đăng tin khi lạm dụng',
              'Offers, reviews or posting paused after abuse',
            ),
          ],
          [
            _T('Khóa tạm thời', 'Temporary suspension'),
            _T(
              'Tái phạm, hoặc nghi lừa đảo đang được xác minh',
              'Repeat violations, or suspected fraud under review',
            ),
          ],
          [
            _T('Khóa vĩnh viễn', 'Permanent ban'),
            _T(
              'Lừa đảo, đánh giá giả có tổ chức, mua bán hàng cấm',
              'Fraud, organised fake reviews, prohibited goods',
            ),
          ],
        ],
      ),
      PolicyNote(
        _T(
          'Tài khoản bị khóa vì đánh giá giả sẽ bị gỡ toàn bộ đánh giá liên quan, kể cả đánh giá đã viết cho người khác. Các trường hợp khóa khác vẫn giữ đánh giá đã công khai.',
          'Accounts banned for fake reviews lose every related review, including those they wrote for others. In other bans, published reviews stay.',
        ),
        warning: true,
      ),
    ]),
    PolicySection(_T('Khiếu nại', 'Appeals'), [
      PolicyParagraph(
        _T(
          'Bạn được khiếu nại mỗi quyết định một lần qua Trung tâm trợ giúp, trong 14 ngày.',
          'You can appeal each decision once through the Help centre, within 14 days.',
        ),
      ),
    ]),
  ],
  related: ['conduct', 'prohibited', 'safety'],
);
