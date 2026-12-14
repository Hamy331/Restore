import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:restore/core/theme/theme.dart';
import 'package:restore/features/chat/widgets/chat_composer.dart';
import 'package:restore/l10n/app_localizations.dart';

/// PNG 1x1 trong suốt
final _png = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, //
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

class _Host extends StatefulWidget {
  const _Host({required this.initial});
  final List<ChatDraftAttachment> initial;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late final List<ChatDraftAttachment> items = [...widget.initial];
  final controller = TextEditingController();
  final focus = FocusNode();

  @override
  void dispose() {
    controller.dispose();
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Align(
      alignment: Alignment.bottomCenter,
      child: ChatComposer(
        controller: controller,
        focusNode: focus,
        enabled: true,
        uploading: false,
        attachments: List.unmodifiable(items),
        onAttach: (_) {},
        onSend: () {},
        onClearQuote: () {},
        onRemoveAttachment: (item) => setState(() => items.remove(item)),
      ),
    ),
  );
}

Future<void> _pump(WidgetTester tester, List<ChatDraftAttachment> items) =>
    tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: _Host(initial: items),
      ),
    );

void main() {
  testWidgets('picked image shows a thumbnail and × removes it', (
    tester,
  ) async {
    final photo = ChatDraftAttachment(
      file: XFile.fromData(_png, name: 'photo.png', mimeType: 'image/png'),
      clientId: 'a',
    );
    await _pump(tester, [photo]);
    await tester.pump();

    expect(find.byKey(const ValueKey('chat-attachment-image')), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('photo.png'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('chat-attachment-remove')));
    await tester.pump();

    expect(find.byType(Image), findsNothing);
    expect(find.byKey(const ValueKey('chat-attachment-strip')), findsNothing);
  });

  testWidgets('several picks show one tile each; video shows a play tile', (
    tester,
  ) async {
    await _pump(tester, [
      ChatDraftAttachment(
        file: XFile.fromData(_png, name: '1.png', mimeType: 'image/png'),
        clientId: 'a',
      ),
      ChatDraftAttachment(
        file: XFile.fromData(_png, name: '2.png', mimeType: 'image/png'),
        clientId: 'b',
      ),
      ChatDraftAttachment(
        file: XFile.fromData(
          Uint8List(2048),
          name: 'clip.mp4',
          path: 'clip.mp4',
          mimeType: 'video/mp4',
        ),
        clientId: 'c',
      ),
    ]);
    await tester.pump();

    expect(
      find.byKey(const ValueKey('chat-attachment-image')),
      findsNWidgets(2),
    );
    expect(find.byIcon(Icons.play_circle_fill), findsOneWidget);
    expect(find.text('2 KB'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('chat-attachment-remove')),
      findsNWidgets(3),
    );

    await tester.tap(
      find.byKey(const ValueKey('chat-attachment-remove')).first,
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('chat-attachment-image')), findsOneWidget);
  });
}
