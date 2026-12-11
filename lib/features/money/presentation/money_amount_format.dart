import 'package:intl/intl.dart';

/// The number pattern every money amount is shown in: whole units, grouped
/// in the app locale ("4.000.000" / "4,000,000"). Amounts are entered as
/// whole numbers (the keypad has no decimal key), so ",00" was only noise.
const moneyAmountPattern = '#,##0';

/// [amount] in [moneyAmountPattern], in the current app locale.
String formatMoneyAmount(double amount) =>
    NumberFormat(moneyAmountPattern).format(amount);
