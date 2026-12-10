import 'dart:io';

import 'package:flutter/material.dart';

import '../constants/app_assets.dart';
import '../constants/event_types.dart';
import '../models/event_model.dart';

/// Displays an event's cover: user-picked file if it still exists,
/// otherwise the bundled image for the event type.
class EventImage extends StatelessWidget {
  const EventImage({super.key, required this.event, this.fit = BoxFit.cover});

  final EventModel event;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final path = event.customImagePath;
    if (path != null && File(path).existsSync()) {
      return Image.file(
        File(path),
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => _asset(),
      );
    }
    return _asset();
  }

  Widget _asset() => Image.asset(
        eventTypeInfo(event.type).image,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => Image.asset(AppAssets.eventOther, fit: fit),
      );
}
