import 'package:restore/core/constants/app_icons.dart';

import '../policy_models.dart';

typedef _T = PolicyText;

const _monthly1 = _T('1 lượt mỗi tháng', '1 a month');
const _monthly2 = _T('2 lượt mỗi tháng', '2 a month');
const _monthly5 = _T('5 lượt mỗi tháng', '5 a month');
const _monthly10 = _T('10 lượt mỗi tháng', '10 a month');
const _monthly15 = _T('15 lượt mỗi tháng', '15 a month');

const listingsPolicy = Policy(
  id: 'listings',
  group: PolicyGroup.trading,
  icon: AppIcons.listings,
  title: _T('Đăng bán và quản lý tin', 'Listing and managing items'),
  revisedDate: _T('23/12/2026', '23 Dec 2026'),
  summary: _T(
    'Điều kiện đăng, duyệt tin, lượt đăng và thời gian hiển thị.',
    'Listing rules, review, posting quota and display time.',
  ),
  lead: _T(
    'Mỗi tin đăng một sản phẩm hoặc một bộ bán chung. Tin được kiểm tra trước khi hiển thị. Quy định áp dụng như nhau cho tài khoản cá nhân và cửa hàng.',
    'Each listing covers one item, or one bundle sold together. Listings are checked before they go live. The rules apply equally to personal accounts and shops.',
  ),
  sections: [
    PolicySection(_T('Cần có gì để gửi tin duyệt', 'What a listing needs'), [
      PolicyBullets([
        _T(
          'Số điện thoại của tài khoản đã được xác minh.',
          'A verified phone number on your account.',
        ),
        _T(
          'Ít nhất 1 ảnh sản phẩm, tối đa 20 ảnh.',
          'At least 1 photo of the item, 20 at most.',
        ),
        _T('Tiêu đề từ 5 đến 70 ký tự.', 'A title of 5 to 70 characters.'),
        _T(
          'Danh mục, tình trạng và thông tin bắt buộc của danh mục đó. Một số danh mục như thú cưng không hỏi tình trạng.',
          'A category, the condition and the details that category requires. Some categories, such as pets, do not ask for a condition.',
        ),
        _T(
          'Giá bán và địa chỉ giao dịch. Chọn Cho tặng thì không cần nhập giá.',
          'A price and a meeting address. Giveaways need no price.',
        ),
        _T(
          'Mô tả không bắt buộc, nhưng nên ghi rõ để người mua dễ quyết định. Tin còn thiếu thông tin có thể lưu nháp.',
          'A description is optional, but a clear one helps buyers decide. You can save an unfinished listing as a draft.',
        ),
      ]),
    ]),
    PolicySection(_T('Khi đăng tin', 'When you list'), [
      PolicyBullets([
        _T(
          'Dùng ảnh thật và mô tả đúng tình trạng.',
          'Use real photos and describe the actual condition.',
        ),
        _T(
          'Giá niêm yết là giá bán thật. Không đăng giá ảo (0đ, 1đ) để câu lượt xem.',
          'The listed price is the real asking price. No placeholder prices (0 or 1 VND) to attract views.',
        ),
        _T(
          'Không đăng trùng cùng một sản phẩm ở nhiều tin.',
          'Do not post the same item in several listings.',
        ),
        _T(
          'Không đăng hàng không rõ nguồn gốc hoặc hàng cần giấy phép mà bạn không có.',
          'No untraceable goods, and nothing that needs a licence you do not hold.',
        ),
        _T(
          'Không ghi số điện thoại hoặc đường link trong tiêu đề và mô tả. Người mua nhắn cho bạn trong ứng dụng.',
          'Keep phone numbers and links out of the title and description. Buyers message you in the app.',
        ),
      ]),
    ]),
    PolicySection(_T('Duyệt tin', 'Listing review'), [
      PolicySteps([
        (
          _T('Nhắc trước khi gửi', 'A warning before you submit'),
          _T(
            'Bạn được nhắc sửa nếu nội dung có số điện thoại, đường link hoặc từ ngữ về hàng cấm.',
            'You are asked to edit if the text has a phone number, a link or words about prohibited goods.',
          ),
        ),
        (
          _T('Kiểm tra tự động', 'Automatic check'),
          _T(
            'AI xem ảnh, tiêu đề và mô tả. Tin có dấu hiệu hàng cấm rõ ràng bị từ chối, tin có thông tin liên hệ được yêu cầu sửa.',
            'AI looks at the photos, title and description. Listings that clearly show prohibited goods are rejected, and those with contact details are sent back for changes.',
          ),
        ),
        (
          _T('Duyệt tin', 'Approval'),
          _T(
            'Tin không có dấu hiệu bất thường được hệ thống tự duyệt. Tin có nội dung cần xem kỹ, giá thấp bất thường, ảnh không khớp, hoặc của tài khoản vừa bị từ chối hay gỡ tin trong 30 ngày qua thì do quản trị viên quyết định. Bạn nhận thông báo kèm lý do nếu tin bị từ chối hoặc cần sửa.',
            'Listings with nothing unusual are approved automatically. A moderator decides when the content needs a closer look, the price is unusually low, the photos do not match, or the account had a listing rejected or removed in the last 30 days. You are told why if a listing is rejected or needs changes.',
          ),
        ),
      ]),
    ]),
    PolicySection(_T('Lượt đăng miễn phí', 'Free posting quota'), [
      PolicyParagraph(
        _T(
          'Mỗi dòng là một nhóm hàng dùng chung số lượt trong kỳ, tính theo gói Miễn phí.',
          'Each row is a group of items that shares one quota per period, on the Free plan.',
        ),
      ),
      PolicyTable(
        flex: [3, 2],
        header: [_T('Nhóm hàng', 'Items'), _T('Lượt đăng', 'Listings')],
        rows: [
          [
            _T(
              'Ô tô, xe máy, xe tải và phương tiện khác',
              'Cars, motorbikes, trucks and other vehicles',
            ),
            _monthly1,
          ],
          [_T('Xe đạp', 'Bicycles'), _monthly5],
          [
            _T('Phụ tùng ô tô', 'Car parts'),
            _T('25 lượt mỗi tháng', '25 a month'),
          ],
          [
            _T('Phụ tùng xe máy và xe khác', 'Motorbike and other parts'),
            _T('12 lượt mỗi quý', '12 a quarter'),
          ],
          [
            _T(
              'Điện thoại, máy tính bảng, thiết bị đeo',
              'Phones, tablets, wearables',
            ),
            _monthly2,
          ],
          [
            _T(
              'Laptop, máy tính để bàn, phụ kiện và linh kiện',
              'Laptops, desktops, accessories and components',
            ),
            _monthly15,
          ],
          [
            _T(
              'Máy ảnh và máy quay, tivi và âm thanh, điện lạnh',
              'Cameras, TV and audio, cooling appliances',
            ),
            _monthly10,
          ],
          [_T('Thú cưng sống', 'Live pets'), _monthly2],
          [
            _T(
              'Nhạc cụ, đồ chuyên dụng và giống nuôi trồng',
              'Instruments, professional gear and breeding stock',
            ),
            _monthly5,
          ],
          [
            _T(
              'Nội thất và cây cảnh, đồng hồ, nước hoa và phụ kiện thời trang',
              'Furniture and plants, watches, perfume and fashion accessories',
            ),
            _monthly10,
          ],
          [
            _T(
              'Đồ văn phòng, thiết bị chơi game, đồ dùng và dịch vụ thú cưng',
              'Office supplies, gaming gear, pet supplies and services',
            ),
            _monthly15,
          ],
          [
            _T(
              'Sách, thể thao, sưu tầm, sở thích khác, quần áo, giày dép, túi xách, mẹ và bé',
              'Books, sports, collectibles, other hobbies, clothing, shoes, bags, mother and baby',
            ),
            _T('20 lượt mỗi tháng', '20 a month'),
          ],
        ],
      ),
      PolicyBullets([
        _T(
          'Hạn mức tháng cấp lại vào ngày 1. Hạn mức quý cấp lại ngày 1/1, 1/4, 1/7 và 1/10, theo giờ Việt Nam.',
          'Monthly quotas reset on the 1st. Quarterly quotas reset on 1 Jan, 1 Apr, 1 Jul and 1 Oct, Vietnam time.',
        ),
        _T(
          'Tin nháp, tin bị từ chối và tin đăng bằng xu không trừ lượt miễn phí.',
          'Drafts, rejected listings and listings paid with points do not use your quota.',
        ),
        _T(
          'Hết lượt, bạn có thể dùng xu để đăng thêm từng tin.',
          'Once you run out, you can pay points for each extra listing.',
        ),
      ]),
      PolicyTable(
        flex: [3, 3, 3, 3],
        numeric: true,
        header: [
          _T('Gói Business', 'Business plan'),
          _T('Lượt đăng', 'Quota'),
          _T('Tin nháp', 'Drafts'),
          _T('Hiển thị', 'Display'),
        ],
        rows: [
          [
            _T('Miễn phí', 'Free'),
            _T.same('×1'),
            _T.same('3'),
            _T('60 ngày', '60 days'),
          ],
          [
            _T.same('Basic'),
            _T('×1,5', '×1.5'),
            _T.same('10'),
            _T('60 ngày', '60 days'),
          ],
          [
            _T.same('Growing'),
            _T.same('×2'),
            _T.same('20'),
            _T('66 ngày', '66 days'),
          ],
          [
            _T.same('Pro'),
            _T.same('×3'),
            _T.same('30'),
            _T('72 ngày', '72 days'),
          ],
        ],
      ),
    ]),
    PolicySection(_T('Sau khi tin hiển thị', 'Once your listing is live'), [
      PolicyBullets([
        _T(
          'Tin hiển thị theo thời hạn đăng. Khi tin hết hạn hoặc bị ẩn, các đề nghị đang chờ của tin tự hết hiệu lực.',
          'Listings run for their display period. When a listing expires or is hidden, its pending offers expire.',
        ),
        _T(
          'Chấp nhận một đề nghị không đóng tin. Nếu còn hàng, bạn tiếp tục nhận đề nghị từ người khác.',
          'Accepting an offer does not close the listing. If you still have stock, you can keep taking offers.',
        ),
        _T(
          'Khi hết hàng hoặc đã bán ngoài RoundStore, hãy chủ động đánh dấu Đã bán.',
          'When you run out, or sold the item outside RoundStore, mark the listing as Sold.',
        ),
      ]),
    ]),
  ],
  related: ['prohibited', 'services', 'ranking'],
);

const prohibitedPolicy = Policy(
  id: 'prohibited',
  group: PolicyGroup.trading,
  icon: AppIcons.block,
  title: _T('Hàng không được bán', 'Prohibited items'),
  revisedDate: _T('23/12/2026', '23 Dec 2026'),
  summary: _T(
    'Danh mục hàng cấm và cách xử lý tin vi phạm.',
    'What cannot be sold and how such listings are handled.',
  ),
  lead: _T(
    'Danh mục này áp dụng cho mọi tin đăng, của tài khoản cá nhân lẫn cửa hàng. Tin có hàng trong danh mục bị từ chối hoặc gỡ.',
    'This list applies to every listing, from personal accounts and shops alike. Listings with these items are rejected or removed.',
  ),
  sections: [
    PolicySection(_T('Danh mục không được bán', 'What you cannot sell'), [
      PolicyTable(
        flex: [2, 3],
        header: [_T('Nhóm hàng', 'Category'), _T('Bao gồm', 'Includes')],
        rows: [
          [
            _T('Chất cấm', 'Drugs'),
            _T(
              'Ma túy, chất kích thích, bóng cười',
              'Drugs, stimulants, laughing gas',
            ),
          ],
          [
            _T('Rượu bia', 'Alcohol'),
            _T(
              'Rượu, bia và đồ uống có cồn, cồn công nghiệp',
              'Wine, beer, spirits and industrial alcohol',
            ),
          ],
          [
            _T('Thuốc lá', 'Tobacco'),
            _T(
              'Thuốc lá, xì gà, thuốc lá điện tử',
              'Cigarettes, cigars, vapes',
            ),
          ],
          [
            _T('Vũ khí và chất nổ', 'Weapons and explosives'),
            _T(
              'Súng, đạn, dao găm, thuốc nổ, pháo',
              'Guns, ammunition, daggers, explosives, fireworks',
            ),
          ],
          [
            _T('Hàng giả, hàng nhái', 'Counterfeits'),
            _T(
              'Hàng giả thương hiệu, kể cả khi ghi rõ là “replica” hay “fake”',
              'Fake branded goods, even when labelled “replica” or “fake”',
            ),
          ],
          [
            _T('Động vật hoang dã', 'Wild animals'),
            _T(
              'Cá thể hoang dã, bộ phận và sản phẩm từ chúng',
              'Wild animals, their parts and products made from them',
            ),
          ],
          [
            _T('Thuốc kê đơn', 'Prescription medicine'),
            _T(
              'Thuốc chỉ được bán khi có đơn của bác sĩ, thuốc mê, thuốc kích dục',
              'Medicine that needs a prescription, anaesthetics, aphrodisiacs',
            ),
          ],
          [
            _T('Giấy tờ và tài chính', 'Documents and finance'),
            _T(
              'Giấy tờ tùy thân, thẻ và tài khoản ngân hàng',
              'Identity documents, bank cards and bank accounts',
            ),
          ],
          [
            _T('Cờ bạc và nội dung người lớn', 'Gambling and adult content'),
            _T(
              'Vật phẩm đánh bạc, cá độ, lô đề, nội dung khiêu dâm',
              'Gambling items, betting, lotteries, pornographic content',
            ),
          ],
        ],
      ),
    ]),
    PolicySection(_T('Hàng vẫn được bán', 'What you can still sell'), [
      PolicyBullets([
        _T(
          'Tủ rượu, ly, cốc, bình ngâm và vỏ chai rỗng.',
          'Wine cabinets, glasses, infusion jars and empty bottles.',
        ),
        _T(
          'Hàng cũ của thương hiệu, nếu là hàng thật và mô tả đúng tình trạng.',
          'Used branded goods, if they are genuine and described accurately.',
        ),
      ]),
    ]),
    PolicySection(_T('Tin được kiểm tra thế nào', 'How listings are checked'), [
      PolicySteps([
        (
          _T('Cảnh báo trước khi gửi', 'A warning before you submit'),
          _T(
            'Nếu tiêu đề hoặc mô tả có từ ngữ về hàng cấm, bạn được nhắc sửa lại.',
            'If the title or description has words about prohibited goods, you are asked to edit it.',
          ),
        ),
        (
          _T('Kiểm tra ảnh và nội dung', 'Photo and text check'),
          _T(
            'AI xem ảnh, tiêu đề và mô tả. Tin chỉ bị từ chối tự động vì hàng cấm khi cả bộ lọc từ ngữ và AI cùng thấy dấu hiệu.',
            'AI looks at the photos, title and description. A listing is only rejected automatically for prohibited goods when both the word filter and the AI see signs of them.',
          ),
        ),
        (
          _T('Duyệt tin', 'Approval'),
          _T(
            'Tin không có dấu hiệu bất thường được hệ thống tự duyệt. Các trường hợp còn lại do quản trị viên quyết định.',
            'Listings with nothing unusual are approved automatically. A moderator decides on everything else.',
          ),
        ),
      ]),
    ]),
    PolicySection(_T('Nếu tin của bạn bị từ chối', 'If your listing is rejected'), [
      PolicyBullets([
        _T(
          'Thông báo ghi rõ lý do. Nếu nhầm, hãy sửa tin cho rõ và gửi lại để quản trị viên xem.',
          'The notification says why. If it was a mistake, make the listing clearer and resubmit it for a moderator to review.',
        ),
        _T(
          'Xu đang giữ cho tin bị từ chối được hoàn về ví.',
          'Points held for a rejected listing go back to your wallet.',
        ),
        _T(
          'Mua bán hàng cấm có thể khiến tài khoản bị khóa vĩnh viễn.',
          'Trading prohibited goods can get your account banned permanently.',
        ),
      ]),
    ]),
  ],
  related: ['reports', 'listings', 'services'],
);

const offersPolicy = Policy(
  id: 'offers',
  group: PolicyGroup.trading,
  icon: AppIcons.offer,
  revised: false,
  title: _T('Trả giá', 'Making offers'),
  summary: _T(
    'Gửi, thu hồi, chấp nhận đề nghị và thời hạn phản hồi.',
    'Sending, withdrawing and accepting offers, and response times.',
  ),
  lead: _T(
    'Người mua đề nghị một mức giá, người bán chấp nhận hoặc từ chối. Chấp nhận là ghi nhận thỏa thuận về giá và mở quyền đánh giá cho cả hai.',
    'The buyer offers a price and the seller accepts or rejects it. Accepting records the price agreement and opens reviews for both sides.',
  ),
  facts: [
    (
      _T('1 đề nghị', '1 offer'),
      _T('đang chờ của bạn trên mỗi tin', 'pending from you per listing'),
    ),
    (
      _T('5 đề nghị', '5 offers'),
      _T('tối đa mỗi tin trong 24 giờ', 'at most per listing in 24 hours'),
    ),
    (
      _T('72 giờ', '72 hours'),
      _T('để người bán phản hồi', 'for the seller to respond'),
    ),
  ],
  sections: [
    PolicySection(_T('Dành cho người mua', 'For buyers'), [
      PolicyBullets([
        _T(
          'Gửi đề nghị từ trang chi tiết sản phẩm hoặc trong chat. Đề nghị hiện trong chat dưới dạng thẻ sản phẩm kèm mức giá.',
          'Make an offer from the item page or in chat. It shows in the chat as an item card with your price.',
        ),
        _T(
          'Muốn đổi giá khi đề nghị đang chờ, hãy thu hồi rồi gửi đề nghị mới.',
          'To change the price of a pending offer, withdraw it and send a new one.',
        ),
        _T(
          'Giá đề nghị phải lớn hơn 0 và không cao hơn giá niêm yết.',
          'Offers must be above zero and no higher than the listed price.',
        ),
        _T(
          'Sau khi bị từ chối hoặc thu hồi, bạn có thể gửi đề nghị mới.',
          'After a rejection or withdrawal you may send a new offer.',
        ),
      ]),
    ]),
    PolicySection(_T('Dành cho người bán', 'For sellers'), [
      PolicyBullets([
        _T(
          'Chấp nhận: RoundStore ghi nhận thỏa thuận và mở quyền đánh giá.',
          'Accept: RoundStore records the agreement and opens reviews.',
        ),
        _T(
          'Từ chối: người mua được thông báo và có thể tiếp tục thương lượng.',
          'Reject: the buyer is told and can keep negotiating.',
        ),
        _T(
          'Bạn không thể trả giá tin của chính mình.',
          'You cannot make an offer on your own listing.',
        ),
      ]),
    ]),
    PolicySection(_T('Trạng thái đề nghị', 'Offer status'), [
      PolicyTable(
        flex: [9, 16],
        header: [_T('Trạng thái', 'Status'), _T('Ý nghĩa', 'Meaning')],
        rows: [
          [
            _T('Đang chờ', 'Pending'),
            _T('Chờ người bán phản hồi', 'Waiting for the seller'),
          ],
          [
            _T('Đã chấp nhận', 'Accepted'),
            _T(
              'Đã ghi nhận thỏa thuận, mở quyền đánh giá',
              'Agreement recorded, reviews open',
            ),
          ],
          [
            _T('Đã từ chối', 'Rejected'),
            _T('Người bán đã từ chối', 'The seller declined'),
          ],
          [
            _T('Đã thu hồi', 'Withdrawn'),
            _T('Người mua đã thu hồi', 'The buyer withdrew it'),
          ],
          [
            _T('Hết hiệu lực', 'Expired'),
            _T(
              'Tin không còn khả dụng hoặc người bán không phản hồi trong 72 giờ',
              'The listing is unavailable, or the seller did not respond within 72 hours',
            ),
          ],
        ],
      ),
    ]),
    PolicySection(_T('Sau khi thống nhất giá', 'After you agree on a price'), [
      PolicyBullets([
        _T(
          'Giá đã thống nhất được lưu riêng với giá niêm yết. Sửa giá tin sau đó không làm đổi thỏa thuận.',
          'The agreed price is stored apart from the listed price. Editing the listing later does not change the agreement.',
        ),
        _T(
          'Cố tình trả giá quá thấp để làm phiền người bán có thể bị tạm khóa tính năng trả giá.',
          'Pestering a seller with lowball offers can get offers disabled for you.',
        ),
      ]),
      PolicyNote(
        _T(
          'Đề nghị được chấp nhận là cam kết về giá giữa hai bên. Nếu không thể tiếp tục, hãy báo đối phương trong chat. Trải nghiệm này có thể được phản ánh trong đánh giá.',
          'An accepted offer is a price commitment between both sides. If you cannot go ahead, tell the other person in chat. They may mention it in their review.',
        ),
      ),
    ]),
  ],
  related: ['reviews', 'safety', 'prohibited'],
);
