// Represents an amount of Israeli money using integer agorot.
// One shekel equals 100 agorot.

class Money {
  Money._(this.agorot);

  /// Maximum absolute amount supported by the financial engine.
  static const int maxAgorot = 99999999999999;

  final int agorot;

  factory Money.fromAgorot(int agorot) {
    if (agorot < -maxAgorot || agorot > maxAgorot) {
      throw RangeError.range(agorot, -maxAgorot, maxAgorot, 'agorot');
    }

    return Money._(agorot);
  }

  factory Money.fromShekels(int shekels) {
    const maxWholeShekels = maxAgorot ~/ 100;

    if (shekels < -maxWholeShekels || shekels > maxWholeShekels) {
      throw RangeError.range(
        shekels,
        -maxWholeShekels,
        maxWholeShekels,
        'shekels',
      );
    }

    return Money.fromAgorot(shekels * 100);
  }

  /// Converts a decimal amount into exact agorot.
  ///
  /// Accepts 125, 125.5, 125.50, and -125.50.
  /// Rejects invalid amounts and more than two decimal places.
  static Money parse(String input) {
    final value = input.trim();

    if (!RegExp(r'^-?[0-9]+(\.[0-9]{1,2})?$').hasMatch(value)) {
      throw const FormatException('Invalid money amount');
    }

    final negative = value.startsWith('-');
    final unsigned = negative ? value.substring(1) : value;
    final parts = unsigned.split('.');

    final shekels = int.parse(parts[0]);
    final fractional = parts.length == 2
        ? int.parse(parts[1].padRight(2, '0'))
        : 0;

    // Validate before multiplication.
    const maxWholeShekels = maxAgorot ~/ 100;

    if (shekels > maxWholeShekels) {
      throw RangeError('Money amount exceeds the supported limit');
    }

    final totalAgorot = shekels * 100 + fractional;
    return Money.fromAgorot(negative ? -totalAgorot : totalAgorot);
  }

  Money operator +(Money other) {
    return Money.fromAgorot(agorot + other.agorot);
  }

  Money operator -(Money other) {
    return Money.fromAgorot(agorot - other.agorot);
  }

  Money operator -() {
    return Money.fromAgorot(-agorot);
  }

  bool operator <(Money other) => agorot < other.agorot;

  bool operator >(Money other) => agorot > other.agorot;

  @override
  bool operator ==(Object other) {
    return other is Money && other.agorot == agorot;
  }

  @override
  int get hashCode => agorot.hashCode;

  /// Returns the amount without a currency symbol or separators.
  /// Example: -1250.50
  String toDecimalString() {
    final absolute = agorot.abs();
    final whole = absolute ~/ 100;
    final fraction = (absolute % 100).toString().padLeft(2, '0');
    final sign = agorot < 0 ? '-' : '';

    return '$sign$whole.$fraction';
  }

  /// Useful helpers for account balances and transactions.
  bool get isZero => agorot == 0;

  bool get isPositive => agorot > 0;

  bool get isNegative => agorot < 0;

  Money get absolute => Money.fromAgorot(agorot.abs());

  bool operator <=(Money other) => agorot <= other.agorot;

  bool operator >=(Money other) => agorot >= other.agorot;

  @override
  String toString() {
    final absolute = agorot.abs();
    final whole = absolute ~/ 100;
    final fraction = (absolute % 100).toString().padLeft(2, '0');
    final sign = agorot < 0 ? '-' : '';

    final formattedWhole = whole.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );

    return '$sign₪$formattedWhole.$fraction';
  }
}
