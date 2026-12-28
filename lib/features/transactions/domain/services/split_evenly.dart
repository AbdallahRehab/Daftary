import '../../../../core/money/money.dart';

/// [total] in [parts] shares that add up to it exactly (024). What does not
/// divide goes to the first shares, one smallest unit each.
List<Money> splitEvenly(Money total, int parts) {
  if (parts < 1) throw ArgumentError.value(parts, 'parts');
  final share = total.minorUnits ~/ parts;
  final extra = total.minorUnits % parts;
  return [
    for (var i = 0; i < parts; i++)
      Money.fromMinorUnits(share + (i < extra ? 1 : 0), total.currency),
  ];
}
