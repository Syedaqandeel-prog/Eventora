import 'package:eventora/models/checklist_task.dart';
import 'package:eventora/models/event_model.dart';
import 'package:eventora/models/expense.dart';
import 'package:eventora/models/guest.dart';
import 'package:flutter_test/flutter_test.dart';

EventModel _event() => EventModel(
      id: 'e1',
      name: "Sarah's Wedding",
      type: 'Wedding',
      date: DateTime(2026, 12, 25),
      expectedGuests: 200,
      location: 'Royal Banquet Hall',
      totalBudget: 500000,
    );

void main() {
  test('budget totals update from expenses', () {
    final e = _event();
    e.expenses.addAll([
      Expense(id: '1', title: 'Hall', category: ExpenseCategory.venue, amount: 120000),
      Expense(id: '2', title: 'Catering', category: ExpenseCategory.food, amount: 100000),
      Expense(id: '3', title: 'Flowers', category: ExpenseCategory.decoration, amount: 40000),
    ]);
    expect(e.spent, 260000);
    expect(e.remaining, 240000);
    expect(e.spentFor(ExpenseCategory.venue), 120000);
    expect(e.spentRatio, closeTo(0.52, 0.0001));
  });

  test('guest and checklist counters', () {
    final e = _event();
    e.guests.addAll([
      Guest(id: 'g1', name: 'Ayesha Khan', phone: '+92 300 1234567', rsvp: Rsvp.confirmed),
      Guest(id: 'g2', name: 'Ali Raza', phone: '+92 301 7654321'),
    ]);
    e.tasks.addAll([
      ChecklistTask(id: 't1', title: 'Book Venue', done: true),
      ChecklistTask(id: 't2', title: 'Finalize Menu'),
    ]);
    expect(e.confirmedGuests, 1);
    expect(e.doneTasks, 1);
    expect(e.taskProgress, 0.5);
  });

  test('JSON round trip keeps data', () {
    final e = _event();
    e.expenses.add(Expense(id: '1', title: 'Hall', category: ExpenseCategory.venue, amount: 5000));
    final copy = EventModel.fromJson(e.toJson());
    expect(copy.name, e.name);
    expect(copy.spent, 5000);
    expect(copy.date, e.date);
  });
}
