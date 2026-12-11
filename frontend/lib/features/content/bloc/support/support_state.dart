import 'package:restore/features/content/models/support_ticket.dart';

class SupportState {
  const SupportState({
    this.results,
    this.query = '',
    this.searching = false,
    this.failed = false,
  });
  final List<HelpArticle>? results;
  final String query;
  final bool searching, failed;
}
