import 'package:bookish/util/utility.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formats a 3-hour-old upload as 3h', () {
    final now = DateTime.fromMillisecondsSinceEpoch(1700000000000);
    final createdAt = now
        .subtract(const Duration(hours: 3))
        .millisecondsSinceEpoch
        .toString();

    expect(Utility.formatFeedUploadTime(createdAt, now: now), '3h');
  });

  test('formats a 5-minute-old upload as 5m', () {
    final now = DateTime.fromMillisecondsSinceEpoch(1700000000000);
    final createdAt = now
        .subtract(const Duration(minutes: 5))
        .millisecondsSinceEpoch
        .toString();

    expect(Utility.formatFeedUploadTime(createdAt, now: now), '5m');
  });

  test('formats a 2-day-old upload as 2d', () {
    final now = DateTime.fromMillisecondsSinceEpoch(1700000000000);
    final createdAt = now
        .subtract(const Duration(days: 2))
        .millisecondsSinceEpoch
        .toString();

    expect(Utility.formatFeedUploadTime(createdAt, now: now), '2d');
  });

  test('hides the label when createdAt is missing', () {
    expect(Utility.formatFeedUploadTime(null), isNull);
    expect(Utility.formatFeedUploadTime(''), isNull);
    expect(Utility.formatFeedUploadTime('null'), isNull);
  });
}
