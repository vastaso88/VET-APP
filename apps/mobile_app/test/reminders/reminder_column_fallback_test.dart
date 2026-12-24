import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vet_app_mobile/features/reminders/data/reminders_repository.dart';

const _row = <String, Object?>{'id': 'r', 'title': 'Controllo'};
const _category = <String, Object?>{'category': 'visit'};
const _anchor = <String, Object?>{'interval_anchor_day': 31};

PostgrestException _missing(String code) =>
    PostgrestException(message: 'column does not exist', code: code);

void main() {
  test('a database without the anchor column still saves the reminder, without it', () async {
    final sent = <Map<String, Object?>>[];
    await upsertWithColumnFallback((values) async {
      sent.add(values);
      if (values.containsKey('interval_anchor_day')) throw _missing('PGRST204');
    }, row: _row, categoryColumns: _category, anchorColumns: _anchor);

    expect(sent, hasLength(2));
    expect(sent.last.containsKey('interval_anchor_day'), isFalse);
    expect(sent.last['category'], 'visit'); // the category is kept
  });

  test('a database without any optional column saves the bare row', () async {
    final sent = <Map<String, Object?>>[];
    await upsertWithColumnFallback((values) async {
      sent.add(values);
      if (values.length > _row.length) throw _missing('42703');
    }, row: _row, categoryColumns: _category, anchorColumns: _anchor);

    expect(sent.last, _row);
  });

  test('another refusal is not retried and goes up', () async {
    var calls = 0;
    await expectLater(
      upsertWithColumnFallback((values) async {
        calls++;
        throw const PostgrestException(message: 'denied', code: '42501');
      }, row: _row, categoryColumns: _category, anchorColumns: _anchor),
      throwsA(isA<PostgrestException>()),
    );
    expect(calls, 1);
  });

  test('a reminder without optional columns sends one plain write', () async {
    var calls = 0;
    await upsertWithColumnFallback((values) async => calls++,
        row: _row, categoryColumns: const {}, anchorColumns: const {});
    expect(calls, 1);
  });

  test('only the missing column the database names is left out', () async {
    for (final missing in ['all_day', 'interval_anchor_day', 'category']) {
      final sent = <Map<String, Object?>>[];
      await upsertWithColumnFallback((values) async {
        sent.add(values);
        if (values.containsKey(missing)) {
          throw PostgrestException(
              message: "Could not find the '$missing' column of 'reminders' in the schema cache",
              code: 'PGRST204');
        }
      },
          row: _row,
          categoryColumns: _category,
          anchorColumns: _anchor,
          allDayColumns: const {'all_day': true});

      expect(sent, hasLength(2), reason: missing);
      expect(sent.last,
          {..._row, ..._category, ..._anchor, 'all_day': true}..remove(missing));
    }
  });
}
