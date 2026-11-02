import 'package:intl/intl.dart';

String formatMoney(num value) =>
    '${NumberFormat('#,##0.##').format(value)} ج.م';

String formatCount(num value) => NumberFormat('#,##0').format(value);
