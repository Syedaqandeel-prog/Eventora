import 'package:flutter/material.dart';

import 'app_assets.dart';

class EventTypeInfo {
  const EventTypeInfo(this.name, this.icon, this.image);

  final String name;
  final IconData icon;
  final String image;
}

const List<EventTypeInfo> eventTypes = [
  EventTypeInfo('Wedding', Icons.favorite_rounded, AppAssets.eventWedding),
  EventTypeInfo('Birthday', Icons.cake_rounded, AppAssets.eventBirthday),
  EventTypeInfo('Corporate', Icons.business_center_rounded, AppAssets.eventCorporate),
  EventTypeInfo('Conference', Icons.record_voice_over_rounded, AppAssets.eventConference),
  EventTypeInfo('Party', Icons.celebration_rounded, AppAssets.eventParty),
  EventTypeInfo('Other', Icons.event_rounded, AppAssets.eventOther),
];

EventTypeInfo eventTypeInfo(String name) {
  for (final t in eventTypes) {
    if (t.name == name) return t;
  }
  return eventTypes.last;
}
