import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:kosehat_mobile/eco_actions/api.dart';
import 'package:kosehat_mobile/eco_actions/models.dart';
import 'package:kosehat_mobile/eco_actions/preview_repository.dart';

class DeniedRequest extends CookieRequest {
  @override
  Future init() async {}
  @override
  Future<dynamic> get(String url) async => {
    'ok': false,
    'message': 'Data autentikasi tidak diberikan.',
  };
}

class MalformedRequest extends CookieRequest {
  @override
  Future init() async {}
  @override
  Future<dynamic> get(String url) async =>
      throw const FormatException('invalid JSON');
}

void main() {
  test(
    'preview follows the explicit debug-only flag',
    () => expect(
      ecoPreviewEnabled,
      kDebugMode && const bool.fromEnvironment('ECO_PREVIEW'),
    ),
  );
  test('a fresh preview starts empty with zero points', () async {
    final repo = PreviewEcoRepository();
    final today = DateTime.now();
    expect(await repo.allHistory(), isEmpty);
    expect(await repo.history(today), isEmpty);
    final summary = await repo.summary(today);
    expect(summary.points, 0);
    expect(summary.activeDays, 0);
    expect(summary.daily.map((day) => day.points), everyElement(0));
  });
  test(
    'preview create, weekly summary, duplicate, edit and delete stay in memory',
    () async {
      final repo = PreviewEcoRepository();
      final date = DateUtilsOnly.date(DateTime.now());
      CheckInInput input({bool bottle = true}) => CheckInInput(
        date: date,
        bottle: bottle,
        electricity: true,
        shopping: false,
        bag: null,
        waste: {'organic', 'residual'},
      );
      final saved = await repo.save(input());
      expect(saved.totalPoints, 30);
      expect(saved.points.waste, 10);
      expect(
        (await repo.history(date)).any((entry) => entry.id == saved.id),
        true,
      );
      expect((await repo.allHistory()).first.id, saved.id);
      final sum = await repo.summary(date);
      expect(sum.daily.length, 7);
      expect(
        sum.daily
            .firstWhere((day) => isoDate(day.date) == isoDate(date))
            .points,
        30,
      );
      await expectLater(
        repo.save(input()),
        throwsA(
          isA<EcoApiException>()
              .having((e) => e.code, 'code', 'duplicate_check_in')
              .having((e) => e.existingId, 'id', saved.id),
        ),
      );
      final changed = await repo.save(input(bottle: false), id: saved.id);
      expect(changed.id, saved.id);
      expect(changed.totalPoints, 20);
      expect(
        (await repo.summary(date)).daily
            .firstWhere((day) => isoDate(day.date) == isoDate(date))
            .points,
        20,
      );
      await repo.delete(saved.id);
      expect(
        (await repo.summary(date)).daily
            .firstWhere((day) => isoDate(day.date) == isoDate(date))
            .points,
        0,
      );
      expect(
        (await repo.history(date)).any((entry) => entry.id == saved.id),
        false,
      );
      await expectLater(repo.detail(saved.id), throwsA(isA<EcoApiException>()));
    },
  );
  test(
    'authentication errors stay errors and never switch to preview',
    () async {
      final repo = CookieEcoRepository(DeniedRequest());
      await expectLater(
        repo.summary(DateTime.now()),
        throwsA(
          isA<EcoApiException>().having(
            (e) => e.message,
            'message',
            contains('Sesi berakhir'),
          ),
        ),
      );
    },
  );
  test('malformed JSON is distinguished from network error', () async {
    final repo = CookieEcoRepository(MalformedRequest());
    await expectLater(
      repo.summary(DateTime.now()),
      throwsA(
        isA<EcoApiException>().having(
          (e) => e.message,
          'message',
          contains('JSON'),
        ),
      ),
    );
  });
  test('different past dates and previous week are distinct; empty waste scores zero', () async {
    final repo = PreviewEcoRepository();
    final today = DateUtilsOnly.date(DateTime.now());
    final days = [
      mondayOf(today).subtract(const Duration(days: 22)),
      mondayOf(today).subtract(const Duration(days: 21)),
      mondayOf(today).subtract(const Duration(days: 15)),
    ];
    for (final day in days) {
      final input = CheckInInput(
        date: day,
        bottle: false,
        electricity: false,
        shopping: false,
        bag: null,
        waste: {},
      );
      expect(input.validate(), isNull);
      expect(input.toJson()['date'], isoDate(day));
      expect(input.toJson()['waste_categories'], isEmpty);
      final item = await repo.save(input);
      expect(item.totalPoints, 0);
      expect(item.points.waste, 0);
    }
    final last = CheckInInput(
      date: days.last,
      bottle: false,
      electricity: false,
      shopping: false,
      bag: null,
      waste: {},
    );
    await expectLater(
      repo.save(last),
      throwsA(
        isA<EcoApiException>().having(
          (e) => e.code,
          'code',
          'duplicate_check_in',
        ),
      ),
    );
    expect(
      (await repo.history(days.last))
          .any((entry) => isoDate(entry.date) == isoDate(days.last)),
      isTrue,
    );
  });
}
