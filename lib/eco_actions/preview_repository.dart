import 'package:flutter/foundation.dart';

import 'api.dart';
import 'models.dart';

/// Explicitly enabled for debug builds only; never used as an API fallback.
const bool ecoPreviewEnabled =
    kDebugMode && bool.fromEnvironment('ECO_PREVIEW', defaultValue: false);

// Shared only inside this debug-only preview flow; never persists to disk.
final PreviewEcoRepository sharedPreviewEcoRepository = PreviewEcoRepository();

class PreviewEcoRepository implements EcoRepository {
  final List<EcoActionCheckIn> _entries = [];
  int _nextId = 1;
  EcoActionCheckIn _entry(int id, CheckInInput input) {
    final bottle = input.bottle == true ? 10 : 0;
    final electricity = input.electricity == true ? 10 : 0;
    final bag = input.shopping == true && input.bag == true ? 10 : 0;
    final waste = input.waste.isNotEmpty ? 10 : 0;
    return EcoActionCheckIn(
      id: id,
      date: DateUtilsOnly.date(input.date),
      bottle: input.bottle!,
      electricity: input.electricity!,
      shopping: input.shopping!,
      bag: input.shopping == true ? input.bag : null,
      waste: input.waste.toList(),
      totalPoints: bottle + electricity + bag + waste,
      points: PointsBreakdown(
        bottle: bottle,
        electricity: electricity,
        bag: bag,
        waste: waste,
      ),
    );
  }

  @override
  Future<List<EcoActionCheckIn>> history(DateTime week) async {
    final start = mondayOf(week);
    final end = start.add(const Duration(days: 7));
    return _entries
        .where((e) => !e.date.isBefore(start) && e.date.isBefore(end))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Future<List<EcoActionCheckIn>> allHistory() async =>
      List<EcoActionCheckIn>.from(_entries)
        ..sort((a, b) => b.date.compareTo(a.date));

  @override
  Future<EcoActionCheckIn> detail(int id) async {
    for (final entry in _entries) {
      if (entry.id == id) return entry;
    }
    throw EcoApiException('Check-in tidak ditemukan.');
  }

  @override
  Future<WeeklySummary> summary(DateTime week) async {
    final start = mondayOf(week);
    final entries = await history(week);
    final daily = List.generate(7, (i) {
      final date = start.add(Duration(days: i));
      final matching = entries.where(
        (entry) => isoDate(entry.date) == isoDate(date),
      );
      return DailyPoints(
        date,
        matching.isEmpty ? 0 : matching.first.totalPoints,
      );
    });
    final total = daily.fold<int>(0, (sum, day) => sum + day.points);
    return WeeklySummary(
      start: start,
      end: start.add(const Duration(days: 6)),
      points: total,
      target: 180,
      activeDays: entries.length,
      targetReached: total >= 180,
      daily: daily,
    );
  }

  @override
  Future<EcoActionCheckIn> save(CheckInInput input, {int? id}) async {
    final error = input.validate();
    if (error != null) throw EcoApiException(error);
    for (final entry in _entries) {
      if (isoDate(entry.date) == isoDate(input.date) && entry.id != id) {
        throw EcoApiException(
          'Check-in pada tanggal ini sudah ada.',
          code: 'duplicate_check_in',
          existingId: entry.id,
        );
      }
    }
    if (id != null && !_entries.any((entry) => entry.id == id)) {
      throw EcoApiException('Check-in tidak ditemukan.');
    }
    final entry = _entry(id ?? _nextId++, input);
    _entries.removeWhere((item) => item.id == entry.id);
    _entries.add(entry);
    return entry;
  }

  @override
  Future<void> delete(int id) async {
    if (!_entries.any((entry) => entry.id == id)) {
      throw EcoApiException('Check-in tidak ditemukan.');
    }
    _entries.removeWhere((entry) => entry.id == id);
  }
}
