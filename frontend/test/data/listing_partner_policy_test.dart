import 'package:flutter_test/flutter_test.dart';
import 'package:restore/data/models/listing_model.dart';

void main() {
  test('partner listings carry the active seller policy', () {
    final partner = ListingModel.fromJson({
      'id': 'l1',
      'title': 'Ghế gỗ',
      'description': '',
      'price': '100000',
      'isPartner': true,
      'partnerPolicy': {'warrantyMonths': 3, 'returnDays': 7},
    });
    expect([partner.isPartner, partner.partnerPolicy?.returnDays], [true, 7]);

    final personal = ListingModel.fromJson({
      'id': 'l2',
      'title': 'Ghế gỗ',
      'description': '',
      'price': '100000',
      'isPartner': false,
    });
    expect(
      [personal.isPartner, personal.partnerPolicy?.returnDays],
      [false, null],
    );
  });
}
