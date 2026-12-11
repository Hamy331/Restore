import 'package:equatable/equatable.dart';

import '../models/plan_package.dart';

enum PlansStatus { loading, ready, failure }

class PlansState extends Equatable {
  const PlansState({
    this.status = PlansStatus.loading,
    this.packages = const [],
    this.current,
    this.periodMonths = 1,
  });

  final PlansStatus status;

  /// Gói Business dùng để so sánh, ưu tiên thấp trước.
  final List<PlanPackage> packages;
  final CurrentPlan? current;

  final int periodMonths;

  PlansState copyWith({
    PlansStatus? status,
    List<PlanPackage>? packages,
    CurrentPlan? current,
    int? periodMonths,
  }) => PlansState(
    status: status ?? this.status,
    packages: packages ?? this.packages,
    current: current ?? this.current,
    periodMonths: periodMonths ?? this.periodMonths,
  );

  @override
  List<Object?> get props => [status, packages, current, periodMonths];
}
