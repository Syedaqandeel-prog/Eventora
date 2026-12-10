import 'dart:math';

final Random _rng = Random();

/// Simple unique id generator (timestamp + random suffix).
String newId() =>
    '${DateTime.now().microsecondsSinceEpoch}${_rng.nextInt(9000) + 1000}';
