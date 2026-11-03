import 'package:intl/intl.dart';

String formatMoney(num value) =>
    '${NumberFormat('#,##0.##').format(value)} ج.م';

String formatCount(num value) => NumberFormat('#,##0').format(value);

String formatDateTime(DateTime value) =>
    DateFormat('d/M/yyyy  h:mm a').format(value.toLocal());

String formatShortDate(DateTime value) => DateFormat('d/M').format(value);
