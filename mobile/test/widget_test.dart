import 'package:flutter_test/flutter_test.dart';
import 'package:your_archive/data/models.dart';

void main() {
  test('booked range end date is not included', () {
    final r = BookedRange.parse('[2026-11-30,2026-12-02)')!;
    expect(r.covers(DateTime(2026, 11, 30)), isTrue);
    expect(r.covers(DateTime(2026, 12, 1)), isTrue);
    expect(r.covers(DateTime(2026, 12, 2)), isFalse);
    expect(r.covers(DateTime(2026, 11, 29)), isFalse);
  });

  test('bad range text is ignored', () {
    expect(BookedRange.parse(null), isNull);
    expect(BookedRange.parse('empty'), isNull);
  });
}
