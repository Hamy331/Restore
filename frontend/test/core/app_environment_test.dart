import 'package:flutter_test/flutter_test.dart';
import 'package:restore/core/config/dev_plan_override.dart';
import 'package:restore/features/auth/repositories/auth_repository.dart';

void main() {
  test('app uses API authentication', () {
    expect(AuthRepository(), isA<ApiAuthRepository>());
  });

  test('plan simulation is disabled by default', () {
    expect(DevPlanOverride.enabled, isFalse);
  });
}
