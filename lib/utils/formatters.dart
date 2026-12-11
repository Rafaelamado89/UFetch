import 'package:intl/intl.dart';

/// Formatação de datas consoante o idioma da interface.
class Formatters {
  const Formatters._();

  /// Ex.: "11 dez. 2026, 03:40" / "Dec 11, 2026, 03:40"
  static String dateTime(DateTime? date, String languageCode) {
    if (date == null) return '—';
    try {
      return DateFormat.yMMMd(languageCode).add_Hm().format(date);
    } catch (_) {
      return DateFormat('dd/MM/yyyy HH:mm').format(date);
    }
  }

  /// Ex.: "há 5 min" / "5 min ago"; datas antigas mostram a data completa.
  static String relative(DateTime? date, String languageCode) {
    if (date == null) return '—';
    final pt = languageCode == 'pt';
    final diff = DateTime.now().difference(date);
    if (diff.isNegative || diff.inMinutes < 1) return pt ? 'agora mesmo' : 'just now';
    if (diff.inMinutes < 60) return pt ? 'há ${diff.inMinutes} min' : '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return pt ? 'há ${diff.inHours} h' : '${diff.inHours} h ago';
    if (diff.inDays < 7) {
      final d = diff.inDays;
      return pt ? 'há $d dia${d == 1 ? '' : 's'}' : '$d day${d == 1 ? '' : 's'} ago';
    }
    return dateTime(date, languageCode);
  }
}
