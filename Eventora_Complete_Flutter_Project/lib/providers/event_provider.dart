import 'package:flutter/foundation.dart';

import '../models/checklist_task.dart';
import '../models/event_model.dart';
import '../models/expense.dart';
import '../models/guest.dart';
import '../models/menu_item.dart';
import '../services/storage_service.dart';
import '../utils/ids.dart';

/// Holds all events and every mutation of them. Each change is persisted.
class EventProvider extends ChangeNotifier {
  EventProvider(this._storage) {
    _events = _storage.loadEvents();
  }

  final StorageService _storage;
  late List<EventModel> _events;

  static const defaultTasks = [
    'Book Venue',
    'Finalize Menu',
    'Send Invitations',
    'Decoration Setup',
    'Confirm Guests',
    'Hire Photographer',
  ];

  List<EventModel> get events => List.unmodifiable(_events);

  /// Events sorted by date (soonest first).
  List<EventModel> get sorted =>
      [..._events]..sort((a, b) => a.date.compareTo(b.date));

  /// Next event happening today or later; falls back to the latest past event.
  EventModel? get upcoming {
    if (_events.isEmpty) return null;
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final future = sorted.where((e) => !e.date.isBefore(start)).toList();
    return future.isNotEmpty ? future.first : sorted.last;
  }

  EventModel? byId(String id) {
    for (final e in _events) {
      if (e.id == id) return e;
    }
    return null;
  }

  Future<void> _commit() async {
    notifyListeners();
    await _storage.saveEvents(_events);
  }

  // ---- events ----
  Future<EventModel> addEvent({
    required String name,
    required String type,
    required DateTime date,
    required int guests,
    required String location,
    required double budget,
    String? imagePath,
  }) async {
    final event = EventModel(
      id: newId(),
      name: name.trim(),
      type: type,
      date: date,
      expectedGuests: guests,
      location: location.trim(),
      totalBudget: budget,
      customImagePath: imagePath,
      tasks: defaultTasks.map((t) => ChecklistTask(id: newId(), title: t)).toList(),
    );
    _events.add(event);
    await _commit();
    return event;
  }

  Future<void> updateEvent(
    String id, {
    String? name,
    String? type,
    DateTime? date,
    int? guests,
    String? location,
    double? budget,
    String? imagePath,
    bool clearImage = false,
    String? venueNotes,
    String? venueContact,
  }) async {
    final e = byId(id);
    if (e == null) return;
    if (name != null) e.name = name.trim();
    if (type != null) e.type = type;
    if (date != null) e.date = date;
    if (guests != null) e.expectedGuests = guests;
    if (location != null) e.location = location.trim();
    if (budget != null) e.totalBudget = budget;
    if (clearImage) e.customImagePath = null;
    if (imagePath != null) e.customImagePath = imagePath;
    if (venueNotes != null) e.venueNotes = venueNotes.trim();
    if (venueContact != null) e.venueContact = venueContact.trim();
    await _commit();
  }

  Future<void> deleteEvent(String id) async {
    _events.removeWhere((e) => e.id == id);
    await _commit();
  }

  // ---- expenses ----
  Future<void> addExpense(String eventId, String title, ExpenseCategory c, double amount) async {
    byId(eventId)?.expenses.add(Expense(id: newId(), title: title.trim(), category: c, amount: amount));
    await _commit();
  }

  Future<void> updateExpense(String eventId, String expenseId,
      {required String title, required ExpenseCategory category, required double amount}) async {
    final e = byId(eventId)?.expenses.where((x) => x.id == expenseId);
    if (e == null || e.isEmpty) return;
    final x = e.first;
    x.title = title.trim();
    x.category = category;
    x.amount = amount;
    await _commit();
  }

  Future<void> deleteExpense(String eventId, String expenseId) async {
    byId(eventId)?.expenses.removeWhere((x) => x.id == expenseId);
    await _commit();
  }

  // ---- guests ----
  Future<void> addGuest(String eventId, String name, String phone, Rsvp rsvp) async {
    byId(eventId)?.guests.add(Guest(id: newId(), name: name.trim(), phone: phone.trim(), rsvp: rsvp));
    await _commit();
  }

  Future<void> updateGuest(String eventId, String guestId,
      {required String name, required String phone, required Rsvp rsvp}) async {
    final g = byId(eventId)?.guests.where((x) => x.id == guestId);
    if (g == null || g.isEmpty) return;
    final x = g.first;
    x.name = name.trim();
    x.phone = phone.trim();
    x.rsvp = rsvp;
    await _commit();
  }

  Future<void> setRsvp(String eventId, String guestId, Rsvp rsvp) async {
    final g = byId(eventId)?.guests.where((x) => x.id == guestId);
    if (g == null || g.isEmpty) return;
    g.first.rsvp = rsvp;
    await _commit();
  }

  Future<void> deleteGuest(String eventId, String guestId) async {
    byId(eventId)?.guests.removeWhere((x) => x.id == guestId);
    await _commit();
  }

  // ---- checklist ----
  Future<void> addTask(String eventId, String title) async {
    byId(eventId)?.tasks.add(ChecklistTask(id: newId(), title: title.trim()));
    await _commit();
  }

  Future<void> toggleTask(String eventId, String taskId) async {
    final t = byId(eventId)?.tasks.where((x) => x.id == taskId);
    if (t == null || t.isEmpty) return;
    t.first.done = !t.first.done;
    await _commit();
  }

  Future<void> renameTask(String eventId, String taskId, String title) async {
    final t = byId(eventId)?.tasks.where((x) => x.id == taskId);
    if (t == null || t.isEmpty) return;
    t.first.title = title.trim();
    await _commit();
  }

  Future<void> deleteTask(String eventId, String taskId) async {
    byId(eventId)?.tasks.removeWhere((x) => x.id == taskId);
    await _commit();
  }

  // ---- menu ----
  Future<void> addMenuItem(String eventId, String name, MenuCourse course) async {
    byId(eventId)?.menu.add(MenuItem(id: newId(), name: name.trim(), course: course));
    await _commit();
  }

  Future<void> updateMenuItem(String eventId, String itemId,
      {required String name, required MenuCourse course}) async {
    final m = byId(eventId)?.menu.where((x) => x.id == itemId);
    if (m == null || m.isEmpty) return;
    m.first.name = name.trim();
    m.first.course = course;
    await _commit();
  }

  Future<void> deleteMenuItem(String eventId, String itemId) async {
    byId(eventId)?.menu.removeWhere((x) => x.id == itemId);
    await _commit();
  }

  /// Wipes every event (used on "Clear all data").
  Future<void> clearEvents() async {
    _events.clear();
    await _commit();
  }
}
