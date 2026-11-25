/// Event types the app offers.
const List<String> eventTypes = ["Tournament", "Release", "Other"];

/// Product a tournament uses: each player gets [unitsPerPlayer] units.
class ReserveLine {
  final String productId;
  final int unitsPerPlayer;

  ReserveLine({required this.productId, required this.unitsPerPlayer});

  factory ReserveLine.fromJson(Map<String, dynamic> json) => ReserveLine(
    productId: json["productId"],
    unitsPerPlayer: json["unitsPerPlayer"],
  );

  Map<String, dynamic> toJson() => {
    "productId": productId,
    "unitsPerPlayer": unitsPerPlayer,
  };
}

/// Something happening in the store on a date: a tournament, a release…
class StoreEvent {
  final String id;
  final String title;

  /// Tournament, Release or Other.
  final String type;
  final String? categoryId;

  /// Date and start time. For all-day events only the date matters.
  final DateTime start;

  /// End time, on the same day as [start]. Null for all-day events.
  final DateTime? end;
  final bool allDay;

  /// Shows on the same weekday every week from [start].
  final bool repeatsWeekly;
  final String? notes;

  /// Set on release events created automatically from a product.
  final String? productId;

  /// Expected players, for tournaments.
  final int? players;

  /// Products the tournament uses, to keep them out of the available stock.
  final List<ReserveLine> reserve;

  StoreEvent({
    required this.id,
    required this.title,
    required this.type,
    this.categoryId,
    required this.start,
    this.end,
    this.allDay = false,
    this.repeatsWeekly = false,
    this.notes,
    this.productId,
    this.players,
    this.reserve = const [],
  });

  /// True if this event happens on [day] (time of day is ignored).
  bool occursOn(DateTime day) {
    final eventDay = DateTime(start.year, start.month, start.day);
    final target = DateTime(day.year, day.month, day.day);
    if (!repeatsWeekly) return eventDay == target;
    if (target.isBefore(eventDay)) return false;
    // Compare in UTC so daylight-saving changes don't shift the day count.
    final days = DateTime.utc(target.year, target.month, target.day)
        .difference(DateTime.utc(eventDay.year, eventDay.month, eventDay.day))
        .inDays;
    return days % 7 == 0;
  }

  /// This event moved to [day], keeping its times. Used for weekly events.
  StoreEvent onDay(DateTime day) {
    DateTime moved(DateTime time) =>
        DateTime(day.year, day.month, day.day, time.hour, time.minute);
    return StoreEvent(
      id: id,
      title: title,
      type: type,
      categoryId: categoryId,
      start: moved(start),
      end: end == null ? null : moved(end!),
      allDay: allDay,
      repeatsWeekly: repeatsWeekly,
      notes: notes,
      productId: productId,
      players: players,
      reserve: reserve,
    );
  }

  factory StoreEvent.fromJson(Map<String, dynamic> json) => StoreEvent(
    id: json["id"],
    title: json["title"],
    type: json["type"],
    categoryId: json["categoryId"],
    start: DateTime.parse(json["start"]),
    end: json["end"] == null ? null : DateTime.parse(json["end"]),
    allDay: json["allDay"] ?? false,
    repeatsWeekly: json["repeatsWeekly"] ?? false,
    notes: json["notes"],
    productId: json["productId"],
    players: json["players"],
    reserve: [
      for (final line in json["reserve"] ?? []) ReserveLine.fromJson(line),
    ],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "type": type,
    "categoryId": categoryId,
    "start": start.toIso8601String(),
    "end": end?.toIso8601String(),
    "allDay": allDay,
    "repeatsWeekly": repeatsWeekly,
    "notes": notes,
    "productId": productId,
    "players": players,
    "reserve": [for (final line in reserve) line.toJson()],
  };

  @override
  bool operator ==(Object other) => other is StoreEvent && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
