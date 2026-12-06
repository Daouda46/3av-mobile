import 'package:url_launcher/url_launcher.dart';

/// Renvoie le numéro situé avant le premier « / », tel quel
/// (ex. "0747281329/0545693340" → "0747281329").
/// Renvoie `null` si le champ est vide.
String? firstPhoneNumber(String? raw) {
  if (raw == null) return null;
  final first = raw.split('/').first.trim();
  return first.isEmpty ? null : first;
}

/// Lance l'appel vers le premier numéro de [raw].
Future<void> callPhone(String? raw) async {
  final number = firstPhoneNumber(raw);
  if (number == null) return;
  final uri = Uri(scheme: 'tel', path: number);
  if (await canLaunchUrl(uri)) await launchUrl(uri);
}
