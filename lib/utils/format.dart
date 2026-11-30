import 'package:intl/intl.dart';

final _tl = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 2);
final _tlShort = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 0);

String tl(double v) => _tl.format(v);
String tlShort(double v) => _tlShort.format(v);

/// "12 Ara" gibi. main() içinde initializeDateFormatting('tr') çağrılmış olmalı.
String shortDate(DateTime d) => DateFormat('d MMM', 'tr').format(d);
String longDate(DateTime d) => DateFormat('d MMMM y', 'tr').format(d);

String inDaysText(int days) => switch (days) {
      0 => 'bugün',
      1 => 'yarın',
      _ when days < 0 => '${-days} gün önce',
      _ => '$days gün sonra',
    };
