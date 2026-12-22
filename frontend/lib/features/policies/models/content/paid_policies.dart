import 'package:restore/core/constants/app_icons.dart';

import '../policy_models.dart';

typedef _T = PolicyText;

/// Giá theo `backend/prisma/seed/reference.ts`; quản trị viên đổi giá trên hệ
/// thống thì cập nhật cả bảng ở đây.
const servicesPolicy = Policy(
  id: 'services',
  group: PolicyGroup.paid,
  icon: AppIcons.wallet,
  title: _T('Xu, bảng giá và hoàn xu', 'Points, prices and refunds'),
  summary: _T(
    'Nạp xu, giá từng dịch vụ và khi nào được hoàn.',
    'Topping up, service prices and when points are refunded.',
  ),
  lead: _T(
    'Xu dùng để mua dịch vụ của RoundStore. RoundStore không thu phí trên giao dịch giữa các thành viên, và không dùng xu để trả tiền cho người bán.',
    'Points pay for RoundStore services. RoundStore charges no fee on trades between members, and points cannot be used to pay a seller.',
  ),
  facts: [
    (_T('1 xu', '1 point'), _T('bằng 1 đồng', 'equals 1 VND')),
    (
      _T('365 ngày', '365 days'),
      _T('hạn dùng của mỗi lần nạp', 'validity of each top-up'),
    ),
    (
      _T('15 phút', '15 minutes'),
      _T('để thanh toán một đơn nạp', 'to pay for a top-up order'),
    ),
  ],
  sections: [
    PolicySection(_T('Nạp xu', 'Topping up'), [
      PolicyBullets([
        _T(
          'Nạp qua VNPAY với các gói 20.000, 50.000, 100.000, 200.000 và 500.000 xu.',
          'Top up through VNPAY with packs of 20,000, 50,000, 100,000, 200,000 and 500,000 points.',
        ),
        _T(
          'Mỗi tài khoản giữ tối đa 3 đơn nạp chờ thanh toán.',
          'Each account can have up to 3 unpaid top-up orders.',
        ),
        _T(
          'Xu không đổi lại thành tiền.',
          'Points cannot be exchanged for cash.',
        ),
      ]),
    ]),
    PolicySection(_T('Giá dịch vụ cho một tin', 'Service prices per listing'), [
      PolicyParagraph(
        _T(
          'Đơn vị là xu, tính cho toàn bộ thời hạn đã chọn, trước ưu đãi Business.',
          'Prices are in points for the whole period, before any Business discount.',
        ),
      ),
      PolicyTable(
        flex: [37, 20, 23, 20],
        numeric: true,
        header: [
          _T('Dịch vụ', 'Service'),
          _T('Xe cộ', 'Vehicles'),
          _T('Điện tử, điện lạnh', 'Electronics, cooling'),
          _T('Ngành khác', 'Other'),
        ],
        rows: [
          [
            _T('Đăng thêm khi hết lượt', 'Extra listing'),
            _T('20.000', '20,000'),
            _T('13.000', '13,000'),
            _T('9.000', '9,000'),
          ],
          [
            _T('Đẩy tin 1 ngày', 'Bump, 1 day'),
            _T('20.000', '20,000'),
            _T('13.000', '13,000'),
            _T('9.000', '9,000'),
          ],
          [
            _T('Đẩy tin 3 ngày', 'Bump, 3 days'),
            _T('55.000', '55,000'),
            _T('35.000', '35,000'),
            _T('24.000', '24,000'),
          ],
          [
            _T('Đẩy tin 7 ngày', 'Bump, 7 days'),
            _T('119.000', '119,000'),
            _T('78.000', '78,000'),
            _T('54.000', '54,000'),
          ],
          [
            _T('Bật Spotlight 24 giờ', 'Spotlight, 24 hours'),
            _T('50.000', '50,000'),
            _T('25.000', '25,000'),
            _T('20.000', '20,000'),
          ],
          [
            _T('Gia hạn Spotlight 1 ngày', 'Extend Spotlight, 1 day'),
            _T('45.000', '45,000'),
            _T('20.000', '20,000'),
            _T('15.000', '15,000'),
          ],
          [
            _T('Gia hạn Spotlight 3 ngày', 'Extend Spotlight, 3 days'),
            _T('125.000', '125,000'),
            _T('55.000', '55,000'),
            _T('40.000', '40,000'),
          ],
          [
            _T('Gia hạn Spotlight 7 ngày', 'Extend Spotlight, 7 days'),
            _T('259.000', '259,000'),
            _T('119.000', '119,000'),
            _T('90.000', '90,000'),
          ],
          [
            _T('Thêm 15 ngày hiển thị', '15 more display days'),
            _T('9.000', '9,000'),
            _T('7.000', '7,000'),
            _T('4.000', '4,000'),
          ],
          [
            _T('Thêm 30 ngày hiển thị', '30 more display days'),
            _T('15.000', '15,000'),
            _T('12.000', '12,000'),
            _T('6.000', '6,000'),
          ],
        ],
      ),
    ]),
    PolicySection(_T('Ưu đãi theo gói Business', 'Business plan discounts'), [
      PolicyTable(
        flex: [25, 25, 28, 22],
        numeric: true,
        header: [
          _T('Gói', 'Plan'),
          _T('30 ngày (xu)', '30 days (points)'),
          _T('365 ngày (xu)', '365 days (points)'),
          _T('Giảm phí', 'Discount'),
        ],
        rows: [
          [_T('Miễn phí', 'Free'), _T.same('0'), _T.same('0'), _T.same('0%')],
          [
            _T.same('Basic'),
            _T('49.000', '49,000'),
            _T('490.000', '490,000'),
            _T.same('5%'),
          ],
          [
            _T.same('Growing'),
            _T('99.000', '99,000'),
            _T('990.000', '990,000'),
            _T.same('7%'),
          ],
          [
            _T.same('Pro'),
            _T('179.000', '179,000'),
            _T('1.790.000', '1,790,000'),
            _T.same('10%'),
          ],
        ],
      ),
      PolicyParagraph(
        _T(
          'Mức giảm áp dụng cho các dịch vụ trong bảng giá trên. Giá sau giảm được làm tròn lên đến một xu.',
          'The discount applies to the services in the price table above. Discounted prices are rounded up to a whole point.',
        ),
      ),
    ]),
    PolicySection(_T('Khi nào được hoàn xu', 'When points are refunded'), [
      PolicyTable(
        flex: [14, 11],
        header: [_T('Trường hợp', 'Case'), _T('Hoàn xu', 'Refund')],
        rows: [
          [
            _T('Tin đăng bằng xu bị từ chối', 'A paid listing is rejected'),
            _T(
              'Hoàn toàn bộ xu đang giữ về ví',
              'All held points return to your wallet',
            ),
          ],
          [
            _T(
              'Tin đang Đẩy tin hoặc Spotlight bị gỡ vì vi phạm',
              'A listing with Bump or Spotlight is removed for a violation',
            ),
            _T(
              'Không hoàn. Thời gian quảng bá vẫn tính tiếp trong lúc tin bị gỡ',
              'No refund. Promotion time keeps running while the listing is removed',
            ),
          ],
          [
            _T(
              'Dừng Professional hoặc Business giữa kỳ',
              'Stopping Professional or Business mid-term',
            ),
            _T('Không hoàn', 'No refund'),
          ],
          [
            _T(
              'Muốn đổi xu còn lại thành tiền',
              'Exchanging leftover points for cash',
            ),
            _T('Không đổi được', 'Not available'),
          ],
        ],
      ),
      PolicyNote(
        _T(
          'Giá có thể thay đổi. Mức áp dụng là giá hiện trong ứng dụng lúc bạn thanh toán.',
          'Prices can change. You pay the price shown in the app at checkout.',
        ),
      ),
    ]),
  ],
  related: ['sellers', 'ranking', 'listings'],
);

const sellersPolicy = Policy(
  id: 'sellers',
  group: PolicyGroup.paid,
  icon: AppIcons.store,
  title: _T(
    'Professional, Business và Đối tác',
    'Professional, Business and Partner',
  ),
  summary: _T(
    'Phí, quyền lợi và điều kiện giữ nhãn Đối tác.',
    'Fees, benefits and how to keep the Partner badge.',
  ),
  lead: _T(
    'Professional là hạng tài khoản người bán. Business là gói tăng lượt đăng và giảm phí dịch vụ. Hai loại tính phí riêng. Đối tác là người bán có đủ cả hai và hồ sơ đã được duyệt.',
    'Professional is a seller account level. Business is a plan that raises your posting quota and lowers service fees. They are paid for separately. Partners are sellers who have both and an approved application.',
  ),
  facts: [
    (
      _T('59.000 xu', '59,000 points'),
      _T('phí Professional mỗi 30 ngày', 'for 30 days of Professional'),
    ),
    (
      _T('14 ngày', '14 days'),
      _T('để khôi phục nhãn Đối tác', 'to restore the Partner badge'),
    ),
  ],
  sections: [
    PolicySection(_T('Tài khoản Professional', 'Professional accounts'), [
      PolicyBullets([
        _T(
          'Trả trước từ 1 đến 12 tháng, mỗi tháng tính 30 ngày. Có hiệu lực ngay, không cần duyệt hồ sơ.',
          'Prepay 1 to 12 months, counted as 30 days each. It starts right away with no application.',
        ),
        _T(
          'Có nhãn người bán chuyên nghiệp, ảnh bìa riêng, thống kê bán hàng và 3 bài Bảng tin mỗi ngày.',
          'You get the professional seller badge, a cover photo, sales insights and 3 Feed posts a day.',
        ),
        _T(
          'Gia hạn được cộng vào cuối kỳ đã trả. Hết hạn mà không gia hạn thì tài khoản trở về Cá nhân, gói Business vẫn giữ tới hạn riêng.',
          'Renewals are added to the end of the paid period. If it lapses, the account returns to Personal and any Business plan runs to its own end date.',
        ),
      ]),
    ]),
    PolicySection(_T('Gói Business', 'Business plans'), [
      PolicyParagraph(
        _T(
          'Giá mua gói tính bằng xu. Người bán Professional được giảm 7%, người bán đủ điều kiện Đối tác được giảm 10%. Hai mức giảm không cộng dồn.',
          'Plan prices are in points. Professional sellers get 7% off and eligible Partners get 10% off. The two discounts do not add up.',
        ),
      ),
      PolicyTable(
        flex: [31, 22, 25, 22],
        numeric: true,
        header: [
          _T('Gói và kỳ hạn', 'Plan and term'),
          _T('Cá nhân', 'Personal'),
          _T.same('Professional'),
          _T('Đối tác', 'Partner'),
        ],
        rows: [
          [
            _T('Basic, 30 ngày', 'Basic, 30 days'),
            _T('49.000', '49,000'),
            _T('45.570', '45,570'),
            _T('44.100', '44,100'),
          ],
          [
            _T('Basic, 365 ngày', 'Basic, 365 days'),
            _T('490.000', '490,000'),
            _T('455.700', '455,700'),
            _T('441.000', '441,000'),
          ],
          [
            _T('Growing, 30 ngày', 'Growing, 30 days'),
            _T('99.000', '99,000'),
            _T('92.070', '92,070'),
            _T('89.100', '89,100'),
          ],
          [
            _T('Growing, 365 ngày', 'Growing, 365 days'),
            _T('990.000', '990,000'),
            _T('920.700', '920,700'),
            _T('891.000', '891,000'),
          ],
          [
            _T('Pro, 30 ngày', 'Pro, 30 days'),
            _T('179.000', '179,000'),
            _T('166.470', '166,470'),
            _T('161.100', '161,100'),
          ],
          [
            _T('Pro, 365 ngày', 'Pro, 365 days'),
            _T('1.790.000', '1,790,000'),
            _T('1.664.700', '1,664,700'),
            _T('1.611.000', '1,611,000'),
          ],
        ],
      ),
      PolicyBullets([
        _T(
          'Gia hạn cùng gói cộng thời gian vào cuối kỳ. Nếu bật tự gia hạn, hệ thống dùng số dư ví khi đến hạn.',
          'Renewing the same plan adds time to the end of the term. With auto-renew on, your wallet balance is used when it is due.',
        ),
        _T(
          'Nâng gói có hiệu lực ngay và được khấu trừ giá trị còn lại của gói cũ. Muốn hạ gói, hãy chờ gói hiện tại hết hạn.',
          'Upgrades start right away and the unused value of the old plan is deducted. To move to a lower plan, wait for the current one to end.',
        ),
      ]),
    ]),
    PolicySection(_T('Nhãn Đối tác', 'The Partner badge'), [
      PolicyParagraph(
        _T(
          'RoundStore không thu phí Đối tác riêng. Người bán cần đủ ba điều kiện:',
          'There is no separate Partner fee. Sellers need all three of these:',
        ),
      ),
      PolicyBullets([
        _T('Professional còn hạn.', 'An active Professional account.'),
        _T(
          'Một gói Business trả phí còn hạn (Basic, Growing hoặc Pro).',
          'An active paid Business plan (Basic, Growing or Pro).',
        ),
        _T(
          'Hồ sơ đã được duyệt, gồm tên doanh nghiệp, mã số thuế và ảnh giấy phép kinh doanh.',
          'An approved application with the business name, tax code and photos of the business licence.',
        ),
      ]),
      PolicyParagraph(
        _T(
          'Đối tác cam kết bảo hành từ 3 tháng và đổi trả trong 7, 15 hoặc 30 ngày. Cam kết hiện trên mọi tin của họ, áp dụng cho hàng lỗi hoặc không đúng mô tả.',
          'Partners commit to a warranty of at least 3 months and returns within 7, 15 or 30 days. This shows on all their listings and covers items that are faulty or not as described.',
        ),
      ),
      PolicyNote(
        _T(
          'Khi Professional hoặc Business hết hạn, nhãn Đối tác tạm ẩn. Quá 14 ngày chưa khôi phục đủ điều kiện, người bán phải nộp lại hồ sơ.',
          'If Professional or Business lapses, the Partner badge is hidden. After 14 days without restoring both, the seller has to apply again.',
        ),
      ),
    ]),
  ],
  related: ['services', 'listings', 'ranking'],
);

/// Mô tả thứ tự xếp tin của `backend/src/features/listings/repositories/feed.repository.ts`
const rankingPolicy = Policy(
  id: 'ranking',
  group: PolicyGroup.paid,
  icon: AppIcons.boost,
  title: _T('Thứ tự hiển thị và Spotlight', 'Ranking and Spotlight'),
  summary: _T(
    'Vì sao một tin đứng trước, vị trí nào có trả phí.',
    'Why a listing appears first, and which spots are paid.',
  ),
  lead: _T(
    'Thứ tự tin phụ thuộc vào trang bạn đang xem, cách sắp xếp bạn chọn và dịch vụ người bán đã mua cho tin đó.',
    'The order depends on the page you are viewing, the sort you choose and the services the seller bought for the listing.',
  ),
  sections: [
    PolicySection(_T('Tin được xếp thế nào', 'How listings are ordered'), [
      PolicyTable(
        flex: [2, 3],
        header: [
          _T('Nơi hiển thị', 'Where'),
          _T('Thứ tự ưu tiên', 'Order of priority'),
        ],
        rows: [
          [
            _T('Dành cho bạn', 'For you'),
            _T(
              'Chuyên mục bạn hay lưu tin, tin Spotlight, rồi thời gian đăng hoặc đẩy gần nhất',
              'Categories you often save from, Spotlight listings, then the latest post or bump time',
            ),
          ],
          [_T('Mới nhất', 'Newest'), _T('Thời gian đăng', 'Time posted')],
          [
            _T('Gần bạn', 'Near you'),
            _T(
              'Khoảng cách, tin Spotlight, rồi thời gian đăng hoặc đẩy gần nhất',
              'Distance, Spotlight listings, then the latest post or bump time',
            ),
          ],
          [
            _T('Tìm kiếm', 'Search'),
            _T(
              'Độ khớp của tiêu đề và danh mục với từ khóa, tin Spotlight, rồi thời gian đăng hoặc đẩy gần nhất',
              'How well the title and category match, Spotlight listings, then the latest post or bump time',
            ),
          ],
        ],
      ),
      PolicyParagraph(
        _T(
          'Trong kết quả tìm kiếm, bạn có thể đổi sang xếp theo mới nhất, gần nhất hoặc giá.',
          'In search results you can switch to newest, nearest or price.',
        ),
      ),
    ]),
    PolicySection(_T('Dịch vụ trả phí', 'Paid placement'), [
      PolicyBullets([
        _T(
          'Spotlight đưa tin vào khu vực Spotlight và lên trước các tin thường trong danh sách.',
          'Spotlight puts a listing in the Spotlight area and ahead of regular listings.',
        ),
        _T(
          'Đẩy tin làm mới thời gian của tin, nên tin đứng ngang với tin vừa đăng.',
          'A bump refreshes the listing\'s time, so it ranks like one just posted.',
        ),
        _T(
          'Mọi hạng người bán đều có thể mua hai dịch vụ này cho tin đủ điều kiện.',
          'Sellers of any level can buy both for eligible listings.',
        ),
      ]),
    ]),
  ],
  related: ['services', 'listings', 'privacy'],
);
