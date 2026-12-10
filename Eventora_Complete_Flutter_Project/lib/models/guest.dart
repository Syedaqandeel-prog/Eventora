import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

enum Rsvp { confirmed, pending, declined }

extension RsvpX on Rsvp {
  String get label => switch (this) {
        Rsvp.confirmed => 'Confirmed',
        Rsvp.pending => 'Pending',
        Rsvp.declined => 'Declined',
      };

  Color get color => switch (this) {
        Rsvp.confirmed => AppColors.success,
        Rsvp.pending => AppColors.warning,
        Rsvp.declined => AppColors.danger,
      };
}

class Guest {
  Guest({
    required this.id,
    required this.name,
    required this.phone,
    this.rsvp = Rsvp.pending,
  });

  final String id;
  String name;
  String phone;
  Rsvp rsvp;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'rsvp': rsvp.name,
      };

  factory Guest.fromJson(Map<String, dynamic> j) => Guest(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        phone: j['phone'] as String? ?? '',
        rsvp: Rsvp.values.firstWhere(
          (r) => r.name == j['rsvp'],
          orElse: () => Rsvp.pending,
        ),
      );
}
