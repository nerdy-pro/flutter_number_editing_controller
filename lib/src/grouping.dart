/// Configuration for how digits are grouped in formatted numbers.
abstract class Grouping {}

/// Groups whole-number digits from right to left.
class WithGrouping extends Grouping {
  /// The number of digits in the rightmost group.
  final int groupSize;

  /// The repeating interval to the left of the rightmost group.
  final int secondaryGroupSize;

  /// The symbol used to separate groups (e.g. ',' or ' ').
  final String groupingSymbol;

  /// Repeats [groupSize] unless a [secondaryGroupSize] is supplied.
  WithGrouping(this.groupSize, this.groupingSymbol, {int? secondaryGroupSize})
      : secondaryGroupSize = secondaryGroupSize ?? groupSize;

  /// Whether a gap between digits has a separator with [digitsToRight] digits
  /// remaining. For `#,##,##0` the boundaries are at 3, 5, 7 and so on.
  bool isGroupBoundary(int digitsToRight) =>
      digitsToRight >= groupSize &&
      (digitsToRight - groupSize) % secondaryGroupSize == 0;

  @override
  String toString() {
    return 'WithGrouping{groupSize: $groupSize, '
        'secondaryGroupSize: $secondaryGroupSize, groupingSymbol: $groupingSymbol}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WithGrouping &&
          runtimeType == other.runtimeType &&
          groupSize == other.groupSize &&
          secondaryGroupSize == other.secondaryGroupSize &&
          groupingSymbol == other.groupingSymbol;

  @override
  int get hashCode =>
      Object.hash(groupSize, secondaryGroupSize, groupingSymbol);
}

/// No digit grouping applied.
class NoGrouping extends Grouping {
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NoGrouping && runtimeType == other.runtimeType;

  @override
  int get hashCode => 0;

  @override
  String toString() {
    return 'NoGrouping{}';
  }
}
