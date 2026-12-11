import 'package:restore/features/content/repositories/report_repository.dart';

class ReportState {
  const ReportState({
    this.reasons = const [],
    this.loading = true,
    this.failed = false,
  });
  final List<ListingReportReason> reasons;
  final bool loading, failed;
}
