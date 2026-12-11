import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:mindful/core/theme/glass_theme.dart';
import 'package:mindful/features/journal/domain/journal_entry.dart';
import 'package:mindful/features/journal/presentation/journal_prompt_suggestions.dart';
import 'package:mindful/features/mindful/domain/weekly_reflection.dart';
import 'package:mindful/features/mindful/presentation/weekly_reflection_sheet.dart';
import 'package:mindful/shared/services/ai_request_log.dart';
import 'package:mindful/shared/services/gemini_service.dart';

GeminiService _gemini(String reply, List<AiRequestRecord> records) {
  final model = GenerativeModel(
    model: 'm',
    apiKey: 'test',
    httpClient: MockClient(
      (_) async => http.Response(
        jsonEncode({
          'candidates': [
            {
              'content': {
                'role': 'model',
                'parts': [
                  {'text': reply},
                ],
              },
            },
          ],
        }),
        200,
      ),
    ),
  );
  return GeminiService.withModels(
    food: [model],
    advice: [model],
    onRecord: records.add,
  );
}

void main() {
  Widget app(Widget child, {List<Override> overrides = const []}) =>
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          theme: ThemeData(extensions: [GlassTheme.dark()]),
          home: Scaffold(body: child),
        ),
      );

  test('reflectOnWeek parses the reply and logs it', () async {
    final records = <AiRequestRecord>[];
    final reflection = await _gemini(
      '{"summary":"Calm week.","highlights":["Walks"],'
      '"suggestion":"Rest more.","question":"What helped?"}',
      records,
    ).reflectOnWeek('data');

    expect(reflection.summary, 'Calm week.');
    expect(reflection.highlights, ['Walks']);
    expect(records.single.kind, AiRequestKind.weeklyReflection);
  });

  testWidgets('the sheet shows every part of the reflection', (tester) async {
    await tester.pumpWidget(
      app(
        const WeeklyReflectionSheet(
          reflection: WeeklyReflection(
            summary: 'A steady, kind week.',
            highlights: ['Three morning walks', 'Called a friend'],
            suggestion: 'Try one screen-free evening.',
            question: 'What made Tuesday feel light?',
          ),
        ),
      ),
    );

    expect(find.text('Your week'), findsOneWidget);
    expect(find.text('Good moments'), findsOneWidget);
    expect(find.text('Called a friend'), findsOneWidget);
    expect(find.text('Try one screen-free evening.'), findsOneWidget);
    expect(find.text('What made Tuesday feel light?'), findsOneWidget);
  });

  testWidgets('prompts are fetched only on tap, then picked', (tester) async {
    final records = <AiRequestRecord>[];
    String? picked;
    await tester.pumpWidget(
      app(
        StatefulBuilder(
          builder: (context, setState) => JournalPromptSuggestions(
            type: JournalType.gratitude,
            selected: picked,
            onSelected: (prompt) => setState(() => picked = prompt),
          ),
        ),
        overrides: [
          geminiServiceProvider.overrideWithValue(
            _gemini(
              '{"prompts":["What made you smile?","Who helped you?",'
              '"What small thing went right?"]}',
              records,
            ),
          ),
        ],
      ),
    );

    expect(records, isEmpty);
    await tester.tap(find.text('Suggest a prompt'));
    await tester.pumpAndSettle();

    expect(records.single.kind, AiRequestKind.journalPrompts);
    expect(find.text('Who helped you?'), findsOneWidget);

    await tester.tap(find.text('Who helped you?'));
    await tester.pump();
    expect(picked, 'Who helped you?');
  });
}
