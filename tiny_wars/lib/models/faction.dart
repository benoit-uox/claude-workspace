import 'package:flutter/material.dart';

/// A side in the battle. Each faction owns units and properties, and is
/// drawn with its own colour set from the tileset (the same building/unit
/// art repeats every 18 tiles, once per faction colour).
enum Faction {
  blue,
  red,
}

extension FactionData on Faction {
  String get label => this == Faction.blue ? 'Bleu' : 'Rouge';

  Color get color => this == Faction.blue
      ? const Color(0xFF3DA5E0)
      : const Color(0xFFE0533D);

  Faction get opponent => this == Faction.blue ? Faction.red : Faction.blue;
}
