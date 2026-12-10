import 'package:flutter/material.dart';

import '../screens/budget_screen.dart';
import '../screens/checklist_screen.dart';
import '../screens/event_details_screen.dart';
import '../screens/guests_screen.dart';
import '../screens/menu_plan_screen.dart';
import '../screens/venue_screen.dart';

enum EventSection { budget, venue, menu, guests, checklist }

void openEvent(BuildContext context, String eventId) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => EventDetailsScreen(eventId: eventId)));
}

void openSection(BuildContext context, String eventId, EventSection s) {
  final Widget page = switch (s) {
    EventSection.budget => BudgetScreen(eventId: eventId),
    EventSection.venue => VenueScreen(eventId: eventId),
    EventSection.menu => MenuPlanScreen(eventId: eventId),
    EventSection.guests => GuestsScreen(eventId: eventId),
    EventSection.checklist => ChecklistScreen(eventId: eventId),
  };
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
}
