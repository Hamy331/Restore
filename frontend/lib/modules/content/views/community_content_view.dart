import 'package:flutter/material.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';
import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../l10n/app_localizations.dart';

export 'report_listing_sheet.dart' show reportListing;

String _apiMessage(Object e, AppLocalizations l) =>
    e is DioException && e.response?.data is Map
    ? '${e.response!.data['error']}'
    : l.supportServerUnreachable;

class CommunityContentView extends StatefulWidget {
  const CommunityContentView({super.key});
  @override
  State<CommunityContentView> createState() => _CommunityContentViewState();
}

class _CommunityContentViewState extends State<CommunityContentView> {
  late Future<List<dynamic>> _items = _load();
  final _question = TextEditingController();
  List<dynamic> _answers = [];
  String _error = '';
  bool _searching = false;
  Future<List<dynamic>> _load() async {
    final response = await ApiClient().dio.get<Map<String, dynamic>>(
      '/content/tickets',
    );
    final data = response.data!['data'];
    return List.from(data);
  }

  void _refresh() => setState(() => _items = _load());
  AppLocalizations get _l => AppLocalizations.of(context)!;
  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  Future<void> _ticket([Map? row]) async {
    final subject = TextEditingController(), content = TextEditingController();
    String error = '';
    bool busy = false;
    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialog) => StatefulBuilder(
          builder: (context, update) => AlertDialog(
            title: Text(row == null ? _l.supportNewRequest : row['subject']),
            content: SizedBox(
              width: 550,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (row != null)
                      for (final message in row['messages'] as List)
                        ListTile(
                          title: Text(
                            message['isAdmin'] == true
                                ? _l.supportAdmin
                                : _l.supportYou,
                          ),
                          subtitle: Text(message['content']),
                        ),
                    if (row == null)
                      TextField(
                        controller: subject,
                        enabled: !busy,
                        decoration: InputDecoration(
                          labelText: _l.supportSubjectLabel,
                        ),
                      ),
                    if (row == null || row['status'] == 'OPEN')
                      TextField(
                        controller: content,
                        enabled: !busy,
                        maxLines: 4,
                        decoration: InputDecoration(
                          labelText: _l.supportContentLabel,
                        ),
                      ),
                    if (error.isNotEmpty) Text(error),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: busy ? null : () => Navigator.pop(dialog),
                child: Text(_l.close),
              ),
              if (row == null || row['status'] == 'OPEN')
                FilledButton(
                  onPressed: busy
                      ? null
                      : () async {
                          update(() => busy = true);
                          try {
                            await ApiClient().dio.post<void>(
                              row == null
                                  ? '/content/tickets'
                                  : '/content/tickets/${row['id']}/reply',
                              data: {
                                if (row == null) 'subject': subject.text,
                                'content': content.text,
                              },
                            );
                            if (dialog.mounted) Navigator.pop(dialog);
                            if (mounted) _refresh();
                          } catch (e) {
                            if (dialog.mounted) {
                              update(() => error = _apiMessage(e, _l));
                            }
                          } finally {
                            if (dialog.mounted) update(() => busy = false);
                          }
                        },
                  child: Text(_l.supportSend),
                ),
            ],
          ),
        ),
      );
    } finally {
      subject.dispose();
      content.dispose();
    }
  }

  Future<void> _search() async {
    if (_searching) return;
    setState(() {
      _searching = true;
      _error = '';
    });
    try {
      final data = (await ApiClient().dio.get<Map<String, dynamic>>(
        '/content/knowledge/search',
        queryParameters: {'q': _question.text},
      )).data!['data'];
      if (mounted) setState(() => _answers = List.from(data['documents']));
    } catch (e) {
      if (mounted) setState(() => _error = _apiMessage(e, _l));
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_l.supportTitle)),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ...[
          TextField(
            controller: _question,
            decoration: InputDecoration(
              labelText: _l.supportSearchLabel,
              suffixIcon: IconButton(
                onPressed: _searching ? null : _search,
                icon: const Icon(Icons.search),
              ),
            ),
            onSubmitted: (_) => _search(),
          ),
          if (_searching) const LinearProgressIndicator(),
          if (_error.isNotEmpty) Text(_error),
          for (final answer in _answers)
            ExpansionTile(
              title: Text(answer['title']),
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SelectableText(answer['content']),
                ),
              ],
            ),
          FilledButton(
            onPressed: () => _ticket(),
            child: Text(_l.supportSendRequest),
          ),
          const Divider(),
        ],
        FutureBuilder<List<dynamic>>(
          future: _items,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return TextButton(
                onPressed: _refresh,
                child: Text(_l.supportLoadFailed),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: AppLoadingIndicator());
            }
            return Column(
              children: [
                if (snapshot.data!.isEmpty)
                  ListTile(title: Text(_l.supportEmpty)),
                for (final row in snapshot.data!)
                  Card(
                    child: ListTile(
                      title: Text(row['subject']),
                      subtitle: Text(row['status']),
                      onTap: () => _ticket(row as Map),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    ),
  );
}
