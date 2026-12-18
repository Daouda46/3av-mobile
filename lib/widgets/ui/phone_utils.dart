import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_feedback.dart';

/// Ouvre [uri] ; renvoie `false` si aucune application ne peut le traiter.
Future<bool> _open(Uri uri, {LaunchMode mode = LaunchMode.platformDefault}) async {
  try {
    return await launchUrl(uri, mode: mode);
  } catch (_) {
    return false;
  }
}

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
  if (number == null) {
    AppFeedback.info('Aucun numéro de téléphone renseigné.');
    return;
  }
  final uri = Uri(scheme: 'tel', path: number);
  if (!await _open(uri)) {
    AppFeedback.error('Impossible de lancer l\'appel.');
  }
}

/// Numéro au format international attendu par WhatsApp (chiffres seuls).
///
/// - "+33 6 12 34 56 78" ou "0033612345678" → déjà international.
/// - "2250747281329" → déjà avec l'indicatif ivoirien.
/// - "0747281329" (10 chiffres, Côte d'Ivoire) → "2250747281329"
///   (en Côte d'Ivoire le 0 fait partie du numéro et reste après +225).
String? whatsAppNumber(String? raw) {
  final first = firstPhoneNumber(raw);
  if (first == null) return null;

  final international = first.startsWith('+') || first.startsWith('00');
  var digits = first.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return null;

  if (international) {
    if (digits.startsWith('00')) digits = digits.substring(2);
    return digits;
  }
  if (digits.startsWith('225') && digits.length == 13) return digits;
  if (digits.length == 10) return '225$digits';
  return digits;
}

/// Ouvre la conversation WhatsApp avec le premier numéro de [raw].
Future<void> openWhatsApp(String? raw) async {
  final number = whatsAppNumber(raw);
  if (number == null) {
    AppFeedback.info('Aucun numéro de téléphone renseigné.');
    return;
  }
  final uri = Uri.parse('https://wa.me/$number');
  if (!await _open(uri, mode: LaunchMode.externalApplication)) {
    AppFeedback.error('Impossible d\'ouvrir WhatsApp.');
  }
}

/// Ouvre l'application e-mail avec [raw] comme destinataire
/// (premier e-mail si plusieurs sont séparés par « / », « ; » ou « , »).
/// Si aucune application e-mail ne répond, l'adresse est copiée.
Future<void> sendEmail(String? raw) async {
  final email = (raw ?? '').split(RegExp(r'[/;,\s]')).first.trim();
  if (email.isEmpty || !email.contains('@')) {
    AppFeedback.info("Ce membre n'a pas d'adresse e-mail renseignée.");
    return;
  }
  final uri = Uri(scheme: 'mailto', path: email);
  // Application externe d'abord (Gmail, Outlook…), puis mode par défaut.
  if (await _open(uri, mode: LaunchMode.externalApplication)) return;
  if (await _open(uri)) return;

  await Clipboard.setData(ClipboardData(text: email));
  AppFeedback.info(
    "Aucune application e-mail n'est configurée sur ce téléphone. "
    "L'adresse $email a été copiée.",
    title: 'E-mail',
  );
}
