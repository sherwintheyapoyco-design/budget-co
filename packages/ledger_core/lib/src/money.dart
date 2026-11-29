/// An amount of Philippine pesos, kept as whole centavos.
///
/// ₱1,250.50 is stored as 125050. Whole numbers never drift the way decimals
/// do, so balances always add up exactly.
///
/// Amounts are limited to ±₱999,999,999,999.99 so they stay exact on the web
/// too, where numbers are 64-bit floating point.
class Money implements Comparable<Money> {
  /// The amount in centavos. Throws if it is outside the supported range.
  Money(this.centavos) {
    if (centavos.abs() > maxCentavos) {
      throw ArgumentError.value(centavos, 'centavos', 'is outside ±₱999,999,999,999.99');
    }
  }

  const Money._(this.centavos);

  /// ₱0.00
  static const Money zero = Money._(0);

  /// The largest amount Budget Co. accepts, in centavos.
  static const int maxCentavos = 99999999999999;

  /// The amount in centavos (1 peso = 100 centavos).
  final int centavos;

  /// Pesos and centavos, for example `Money.pesos(1250, 50)` is ₱1,250.50.
  factory Money.pesos(int pesos, [int centavos = 0]) {
    if (centavos < 0 || centavos > 99) {
      throw ArgumentError.value(centavos, 'centavos', 'must be 0 to 99');
    }
    final sign = pesos < 0 ? -1 : 1;
    return Money(pesos * 100 + sign * centavos);
  }

  /// Reads what a person typed: "1,250.50", "₱1250.5", "-300", "PHP 20".
  ///
  /// Returns null when it is not a clear amount, including more than two
  /// decimal places: Budget Co. never rounds money silently.
  static Money? tryParse(String input) {
    var s = input.trim().replaceAll(RegExp(r'\s+'), '');
    if (s.isEmpty) return null;
    var negative = false;
    if (s.startsWith('-') || s.startsWith('−')) {
      negative = true;
      s = s.substring(1);
    }
    s = s.replaceFirst(RegExp(r'^(₱|PHP|Php|php|P)'), '');
    if (!negative && (s.startsWith('-') || s.startsWith('−'))) {
      negative = true;
      s = s.substring(1);
    }
    // Commas only as thousands separators: 1,250 or 12,345,678.90
    if (s.contains(',')) {
      if (!RegExp(r'^\d{1,3}(,\d{3})+(\.\d*)?$').hasMatch(s)) return null;
      s = s.replaceAll(',', '');
    }
    final m = RegExp(r'^(\d*)(?:\.(\d{0,2}))?$').firstMatch(s);
    if (m == null) return null;
    final whole = m.group(1)!;
    final frac = m.group(2) ?? '';
    if (whole.isEmpty && frac.isEmpty) return null;
    if (whole.length > 12) return null;
    final c = int.parse(whole.isEmpty ? '0' : whole) * 100 + int.parse(frac.padRight(2, '0'));
    if (c > maxCentavos) return null;
    return Money(negative ? -c : c);
  }

  bool get isZero => centavos == 0;
  bool get isNegative => centavos < 0;
  bool get isPositive => centavos > 0;

  Money operator +(Money other) => Money(centavos + other.centavos);
  Money operator -(Money other) => Money(centavos - other.centavos);
  Money operator -() => Money(-centavos);
  bool operator <(Money other) => centavos < other.centavos;
  bool operator <=(Money other) => centavos <= other.centavos;
  bool operator >(Money other) => centavos > other.centavos;
  bool operator >=(Money other) => centavos >= other.centavos;

  Money abs() => Money(centavos.abs());

  /// Adds up a list of amounts.
  static Money sum(Iterable<Money> amounts) =>
      amounts.fold(Money.zero, (total, m) => total + m);

  /// "₱1,250.50", "−₱300.00" (a real minus sign), or "1,250.50" without the symbol.
  String format({bool symbol = true, bool plus = false}) {
    final a = centavos.abs();
    final pesos = (a ~/ 100).toString();
    final cents = (a % 100).toString().padLeft(2, '0');
    final grouped = StringBuffer();
    for (var i = 0; i < pesos.length; i++) {
      if (i > 0 && (pesos.length - i) % 3 == 0) grouped.write(',');
      grouped.write(pesos[i]);
    }
    final sign = centavos < 0 ? '−' : (plus && centavos > 0 ? '+' : '');
    return '$sign${symbol ? '₱' : ''}$grouped.$cents';
  }

  @override
  int compareTo(Money other) => centavos.compareTo(other.centavos);

  @override
  bool operator ==(Object other) => other is Money && other.centavos == centavos;

  @override
  int get hashCode => centavos.hashCode;

  @override
  String toString() => format();
}
