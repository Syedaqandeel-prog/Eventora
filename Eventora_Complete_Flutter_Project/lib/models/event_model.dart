import 'checklist_task.dart';
import 'expense.dart';
import 'guest.dart';
import 'menu_item.dart';

class EventModel {
  EventModel({
    required this.id,
    required this.name,
    required this.type,
    required this.date,
    required this.expectedGuests,
    required this.location,
    required this.totalBudget,
    this.customImagePath,
    this.venueNotes = '',
    this.venueContact = '',
    List<Expense>? expenses,
    List<Guest>? guests,
    List<ChecklistTask>? tasks,
    List<MenuItem>? menu,
  })  : expenses = expenses ?? [],
        guests = guests ?? [],
        tasks = tasks ?? [],
        menu = menu ?? [];

  final String id;
  String name;
  String type;
  DateTime date;
  int expectedGuests;
  String location;
  double totalBudget;

  /// Absolute path of a user-picked cover image (null = use bundled asset by type).
  String? customImagePath;
  String venueNotes;
  String venueContact;

  final List<Expense> expenses;
  final List<Guest> guests;
  final List<ChecklistTask> tasks;
  final List<MenuItem> menu;

  // ---- derived values (always computed, so they can never go stale) ----
  double get spent => expenses.fold(0.0, (s, e) => s + e.amount);
  double get remaining => totalBudget - spent;
  double get spentRatio => totalBudget <= 0 ? 0 : (spent / totalBudget).clamp(0.0, 1.0);

  double spentFor(ExpenseCategory c) =>
      expenses.where((e) => e.category == c).fold(0.0, (s, e) => s + e.amount);

  int get confirmedGuests => guests.where((g) => g.rsvp == Rsvp.confirmed).length;
  int get doneTasks => tasks.where((t) => t.done).length;
  double get taskProgress => tasks.isEmpty ? 0 : doneTasks / tasks.length;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'date': date.toIso8601String(),
        'expectedGuests': expectedGuests,
        'location': location,
        'totalBudget': totalBudget,
        'customImagePath': customImagePath,
        'venueNotes': venueNotes,
        'venueContact': venueContact,
        'expenses': expenses.map((e) => e.toJson()).toList(),
        'guests': guests.map((e) => e.toJson()).toList(),
        'tasks': tasks.map((e) => e.toJson()).toList(),
        'menu': menu.map((e) => e.toJson()).toList(),
      };

  factory EventModel.fromJson(Map<String, dynamic> j) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) f) =>
        ((j[key] as List?) ?? const [])
            .map((e) => f(Map<String, dynamic>.from(e as Map)))
            .toList();

    return EventModel(
      id: j['id'] as String,
      name: j['name'] as String? ?? '',
      type: j['type'] as String? ?? 'Other',
      date: DateTime.tryParse(j['date'] as String? ?? '') ?? DateTime.now(),
      expectedGuests: (j['expectedGuests'] as num?)?.toInt() ?? 0,
      location: j['location'] as String? ?? '',
      totalBudget: (j['totalBudget'] as num?)?.toDouble() ?? 0,
      customImagePath: j['customImagePath'] as String?,
      venueNotes: j['venueNotes'] as String? ?? '',
      venueContact: j['venueContact'] as String? ?? '',
      expenses: list('expenses', Expense.fromJson),
      guests: list('guests', Guest.fromJson),
      tasks: list('tasks', ChecklistTask.fromJson),
      menu: list('menu', MenuItem.fromJson),
    );
  }
}
