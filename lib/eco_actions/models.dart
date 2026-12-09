String isoDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
DateTime mondayOf(DateTime date) {
  final day = DateTime(date.year, date.month, date.day);
  return day.subtract(Duration(days: day.weekday - 1));
}

class PointsBreakdown {
  final int bottle, electricity, bag, waste;
  const PointsBreakdown({
    required this.bottle,
    required this.electricity,
    required this.bag,
    required this.waste,
  });
  factory PointsBreakdown.fromJson(Map<String, dynamic> json) =>
      PointsBreakdown(
        bottle: json['reusable_bottle'] as int,
        electricity: json['save_electricity'] as int,
        bag: json['reusable_bag'] as int,
        waste: json['waste_sorting'] as int,
      );
}

class EcoActionCheckIn {
  final int id, totalPoints;
  final DateTime date;
  final bool bottle, electricity, shopping;
  final bool? bag;
  final List<String> waste;
  final PointsBreakdown points;
  const EcoActionCheckIn({
    required this.id,
    required this.date,
    required this.bottle,
    required this.electricity,
    required this.shopping,
    required this.bag,
    required this.waste,
    required this.totalPoints,
    required this.points,
  });
  factory EcoActionCheckIn.fromJson(Map<String, dynamic> json) =>
      EcoActionCheckIn(
        id: json['id'] as int,
        date: DateTime.parse(json['date'] as String),
        bottle: json['reusable_bottle'] as bool,
        electricity: json['save_electricity'] as bool,
        shopping: json['went_shopping'] as bool,
        bag: json['reusable_bag'] as bool?,
        waste: List<String>.from(json['waste_categories'] as List),
        totalPoints: json['total_points'] as int,
        points: PointsBreakdown.fromJson(
          Map<String, dynamic>.from(json['points_breakdown'] as Map),
        ),
      );
}

class DailyPoints {
  final DateTime date;
  final int points;
  const DailyPoints(this.date, this.points);
  factory DailyPoints.fromJson(Map<String, dynamic> json) => DailyPoints(
    DateTime.parse(json['date'] as String),
    json['points'] as int,
  );
}

class WeeklySummary {
  final DateTime start, end;
  final int points, target, activeDays;
  final bool targetReached;
  final List<DailyPoints> daily;
  const WeeklySummary({
    required this.start,
    required this.end,
    required this.points,
    required this.target,
    required this.activeDays,
    required this.targetReached,
    required this.daily,
  });
  factory WeeklySummary.fromJson(Map<String, dynamic> json) => WeeklySummary(
    start: DateTime.parse(json['week_start'] as String),
    end: DateTime.parse(json['week_end'] as String),
    points: json['total_points'] as int,
    target: json['weekly_target'] as int,
    activeDays: json['check_in_count'] as int,
    targetReached: json['target_reached'] as bool,
    daily: (json['daily_points'] as List)
        .map((e) => DailyPoints.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
  );
}

class CheckInInput {
  final DateTime date;
  final bool? bottle, electricity, shopping, bag;
  final Set<String> waste;
  const CheckInInput({
    required this.date,
    required this.bottle,
    required this.electricity,
    required this.shopping,
    required this.bag,
    required this.waste,
  });
  String? validate() {
    if (DateUtilsOnly.date(date).isAfter(DateUtilsOnly.date(DateTime.now()))) {
      return 'Tanggal mendatang tidak diperbolehkan.';
    }
    if (bottle == null ||
        electricity == null ||
        shopping == null ||
        (shopping == true && bag == null)) {
      return 'Jawab semua pertanyaan terlebih dahulu.';
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
    'date': isoDate(date),
    'reusable_bottle': bottle,
    'save_electricity': electricity,
    'went_shopping': shopping,
    'reusable_bag': shopping == true ? bag : null,
    'waste_categories': waste.toList(),
  };
}

class DateUtilsOnly {
  static DateTime date(DateTime d) => DateTime(d.year, d.month, d.day);
}
