import 'package:flutter/widgets.dart';

/// What a widget shows.
enum WidgetKind {
  clock('Clock', 'TIME'),
  weather('Weather', 'DAILY'),
  countdown('Countdown', 'TIME'),
  counter('Tally', 'PERSONAL'),
  note('Note', 'PERSONAL'),
  habit('Habit', 'DAILY');

  const WidgetKind(this.label, this.category);
  final String label;
  final String category;
}

enum WidgetSize {
  small('Small', '2 × 2'),
  medium('Medium', '4 × 2'),
  large('Large', '4 × 4');

  const WidgetSize(this.label, this.grid);
  final String label;
  final String grid;
}

/// One widget the user is making.
class WidgetSpec {
  WidgetSpec({
    required this.id,
    required this.serial,
    required this.kind,
    required this.title,
    this.size = WidgetSize.small,
    this.plateIndex = 0,
    this.note = '',
    this.city = 'Hanoi',
    DateTime? target,
    this.count = 0,
    this.habitDays = const [true, true, false, true, true, false, false],
    this.onHomeScreen = false,
    this.sizeChosen = false,
    DateTime? edited,
  })  : target = target ?? DateTime.now().add(const Duration(days: 12)),
        edited = edited ?? DateTime.now();

  final String id;
  final int serial;
  WidgetKind kind;
  String title;
  WidgetSize size;
  int plateIndex;
  String note;
  String city;
  DateTime target;
  int count;
  List<bool> habitDays;
  bool onHomeScreen;
  bool sizeChosen;
  DateTime edited;

  /// Setup steps, in order: template, name, size, placed.
  List<bool> get steps => [true, title.trim().isNotEmpty, sizeChosen, onHomeScreen];
  int get stepsDone => steps.where((s) => s).length;
  double get setupProgress => stepsDone / steps.length;

  Map<String, dynamic> toJson() => {
        'id': id,
        'serial': serial,
        'kind': kind.name,
        'title': title,
        'size': size.name,
        'plateIndex': plateIndex,
        'note': note,
        'city': city,
        'target': target.toIso8601String(),
        'count': count,
        'habitDays': habitDays,
        'onHomeScreen': onHomeScreen,
        'sizeChosen': sizeChosen,
        'edited': edited.toIso8601String(),
      };

  static WidgetSpec fromJson(Map<String, dynamic> j) => WidgetSpec(
        id: j['id'] as String,
        serial: j['serial'] as int,
        kind: WidgetKind.values.byName(j['kind'] as String),
        title: j['title'] as String? ?? '',
        size: WidgetSize.values.byName(j['size'] as String),
        plateIndex: j['plateIndex'] as int? ?? 0,
        note: j['note'] as String? ?? '',
        city: j['city'] as String? ?? 'Hanoi',
        target: DateTime.tryParse(j['target'] as String? ?? ''),
        count: j['count'] as int? ?? 0,
        habitDays: (j['habitDays'] as List?)?.cast<bool>() ?? const [false, false, false, false, false, false, false],
        onHomeScreen: j['onHomeScreen'] as bool? ?? false,
        sizeChosen: j['sizeChosen'] as bool? ?? false,
        edited: DateTime.tryParse(j['edited'] as String? ?? ''),
      );

  WidgetSpec copy({required String id, required int serial}) => WidgetSpec(
        id: id,
        serial: serial,
        kind: kind,
        title: '$title copy',
        size: size,
        plateIndex: plateIndex,
        note: note,
        city: city,
        target: target,
        count: count,
        habitDays: List.of(habitDays),
        sizeChosen: sizeChosen,
      );
}

/// A starting point in the gallery.
class WidgetTemplate {
  const WidgetTemplate({
    required this.kind,
    required this.title,
    required this.aside,
    required this.plateIndex,
    this.size = WidgetSize.small,
    this.note = '',
  });

  final WidgetKind kind;
  final String title;
  final String aside;
  final int plateIndex;
  final WidgetSize size;
  final String note;
}

const kTemplates = <WidgetTemplate>[
  WidgetTemplate(kind: WidgetKind.clock, title: 'Morning clock', aside: 'Big hours, a quiet date', plateIndex: 6),
  WidgetTemplate(kind: WidgetKind.weather, title: 'Window weather', aside: 'Today, in one line', plateIndex: 3, size: WidgetSize.medium),
  WidgetTemplate(kind: WidgetKind.countdown, title: 'Days until', aside: 'Counting down to one day', plateIndex: 1),
  WidgetTemplate(kind: WidgetKind.counter, title: 'Glass tally', aside: 'Tap to add one more', plateIndex: 2),
  WidgetTemplate(kind: WidgetKind.note, title: 'Note to self', aside: 'Your own words, in pen', plateIndex: 4, size: WidgetSize.medium, note: 'Water the basil before work.'),
  WidgetTemplate(kind: WidgetKind.habit, title: 'Morning walk', aside: 'Seven small boxes a week', plateIndex: 5, size: WidgetSize.medium),
  WidgetTemplate(kind: WidgetKind.clock, title: 'Desk clock', aside: 'Hours with the week', plateIndex: 0, size: WidgetSize.medium),
  WidgetTemplate(kind: WidgetKind.countdown, title: 'Trip board', aside: 'Bags packed in…', plateIndex: 3, size: WidgetSize.large),
  WidgetTemplate(kind: WidgetKind.note, title: 'Pinned list', aside: 'A larger page to write on', plateIndex: 1, size: WidgetSize.large, note: 'Bread, eggs, the good butter.'),
];

/// In-memory store for the studio. Exposed through [WidgetStoreScope].
class WidgetStore extends ChangeNotifier {
  WidgetStore() {
    _seed();
  }

  final List<WidgetSpec> _widgets = [];
  int _nextSerial = 1;
  String? _currentId;
  bool seenCover = false;

  // Settings
  int refreshMinutes = 15;
  bool showSeconds = false;
  bool mondayFirst = true;
  WidgetSize defaultSize = WidgetSize.small;

  List<WidgetSpec> get widgets => List.unmodifiable(_widgets);
  int get onScreenCount => _widgets.where((w) => w.onHomeScreen).length;
  Set<WidgetKind> get kindsUsed => _widgets.map((w) => w.kind).toSet();

  /// The widget being worked on now: the most recent with setup unfinished,
  /// or simply the last edited one.
  WidgetSpec? get current {
    if (_widgets.isEmpty) return null;
    final byId = _widgets.where((w) => w.id == _currentId);
    if (byId.isNotEmpty) return byId.first;
    final sorted = [..._widgets]..sort((a, b) => b.edited.compareTo(a.edited));
    return sorted.first;
  }

  WidgetSpec? byId(String id) {
    for (final w in _widgets) {
      if (w.id == id) return w;
    }
    return null;
  }

  void _seed() {
    final now = DateTime.now();
    _widgets.addAll([
      WidgetSpec(id: 'w1', serial: _nextSerial++, kind: WidgetKind.clock, title: 'Morning clock', plateIndex: 6, onHomeScreen: true, sizeChosen: true, edited: now.subtract(const Duration(days: 4))),
      WidgetSpec(id: 'w2', serial: _nextSerial++, kind: WidgetKind.weather, title: 'Window weather', size: WidgetSize.medium, plateIndex: 3, onHomeScreen: true, sizeChosen: true, edited: now.subtract(const Duration(days: 3))),
      WidgetSpec(id: 'w3', serial: _nextSerial++, kind: WidgetKind.counter, title: 'Glasses of water', plateIndex: 2, count: 5, onHomeScreen: true, sizeChosen: true, edited: now.subtract(const Duration(days: 2))),
      WidgetSpec(id: 'w4', serial: _nextSerial++, kind: WidgetKind.note, title: 'Note to self', size: WidgetSize.medium, plateIndex: 4, note: 'Call Mum on Sunday. Bring the good tea.', sizeChosen: true, edited: now.subtract(const Duration(days: 1))),
      WidgetSpec(id: 'w5', serial: _nextSerial++, kind: WidgetKind.countdown, title: 'Lunar New Year', plateIndex: 1, target: DateTime(now.year + (now.month > 2 ? 1 : 0), 2, 17), edited: now),
    ]);
    _currentId = 'w5';
  }

  WidgetSpec createFrom(WidgetTemplate t) {
    final w = WidgetSpec(
      id: 'w${DateTime.now().microsecondsSinceEpoch}',
      serial: _nextSerial++,
      kind: t.kind,
      title: t.title,
      size: t.size,
      plateIndex: t.plateIndex,
      note: t.note,
    );
    _widgets.add(w);
    _currentId = w.id;
    notifyListeners();
    return w;
  }

  WidgetSpec createBlank() => createFrom(WidgetTemplate(
        kind: WidgetKind.clock,
        title: '',
        aside: '',
        plateIndex: _nextSerial % HatchPlateCount.value,
        size: defaultSize,
      ));

  void update(WidgetSpec w, void Function(WidgetSpec w) change) {
    change(w);
    w.edited = DateTime.now();
    _currentId = w.id;
    notifyListeners();
  }

  /// Tally increments — usable straight from the home-screen preview.
  void bump(WidgetSpec w, int delta) {
    w.count = (w.count + delta).clamp(0, 9999);
    notifyListeners();
  }

  void toggleHabitDay(WidgetSpec w, int day) {
    final d = List.of(w.habitDays);
    d[day] = !d[day];
    w.habitDays = d;
    notifyListeners();
  }

  WidgetSpec duplicate(WidgetSpec w) {
    final c = w.copy(id: 'w${DateTime.now().microsecondsSinceEpoch}', serial: _nextSerial++);
    _widgets.add(c);
    _currentId = c.id;
    notifyListeners();
    return c;
  }

  void remove(WidgetSpec w) {
    _widgets.remove(w);
    if (_currentId == w.id) _currentId = null;
    notifyListeners();
  }

  Map<String, dynamic> toJson() => {
        'v': 1,
        'widgets': [for (final w in _widgets) w.toJson()],
        'nextSerial': _nextSerial,
        'currentId': _currentId,
        'seenCover': seenCover,
        'refreshMinutes': refreshMinutes,
        'showSeconds': showSeconds,
        'mondayFirst': mondayFirst,
        'defaultSize': defaultSize.name,
      };

  /// Replaces the in-memory state with a saved one. Bad data is ignored.
  void restore(Map<String, dynamic> j) {
    try {
      final list = [for (final w in (j['widgets'] as List)) WidgetSpec.fromJson((w as Map).cast<String, dynamic>())];
      _widgets
        ..clear()
        ..addAll(list);
      _nextSerial = j['nextSerial'] as int? ?? list.length + 1;
      _currentId = j['currentId'] as String?;
      seenCover = j['seenCover'] as bool? ?? true;
      refreshMinutes = j['refreshMinutes'] as int? ?? 15;
      showSeconds = j['showSeconds'] as bool? ?? false;
      mondayFirst = j['mondayFirst'] as bool? ?? true;
      defaultSize = WidgetSize.values.asNameMap()[j['defaultSize']] ?? WidgetSize.small;
      notifyListeners();
    } catch (_) {
      // Keep the seeded studio if the saved data cannot be read.
    }
  }

  void markCoverSeen() {
    seenCover = true;
    notifyListeners();
  }

  void cycleRefresh() {
    const options = [5, 15, 30, 60];
    refreshMinutes = options[(options.indexOf(refreshMinutes) + 1) % options.length];
    notifyListeners();
  }

  void cycleDefaultSize() {
    defaultSize = WidgetSize.values[(defaultSize.index + 1) % WidgetSize.values.length];
    notifyListeners();
  }

  void setShowSeconds(bool v) {
    showSeconds = v;
    notifyListeners();
  }

  void setMondayFirst(bool v) {
    mondayFirst = v;
    notifyListeners();
  }

  void resetStudio() {
    _widgets.clear();
    _currentId = null;
    _nextSerial = 1;
    notifyListeners();
  }
}

abstract final class HatchPlateCount {
  static const value = 7;
}

class WidgetStoreScope extends InheritedNotifier<WidgetStore> {
  const WidgetStoreScope({super.key, required WidgetStore store, required super.child})
      : super(notifier: store);

  static WidgetStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WidgetStoreScope>()!.notifier!;
}
