import '../../../core/money/numeral_parser.dart';

/// Links that open the phone app or WhatsApp for a person's saved number
/// (024). Nothing is sent: the user sees the call or the message first.

/// `null` when [phoneNumber] has no digits to dial.
Uri? callUri(String? phoneNumber) {
  final dialable = _dialable(phoneNumber);
  return dialable.isEmpty ? null : Uri(scheme: 'tel', path: dialable);
}

/// A WhatsApp chat with [message] already typed. WhatsApp needs the country
/// code, so this is `null` for a number whose country cannot be told.
Uri? whatsAppUri(String? phoneNumber, {required String message}) {
  final number = _international(_dialable(phoneNumber));
  return number == null
      ? null
      : Uri.https('wa.me', '/$number', {'text': message});
}

String _dialable(String? phoneNumber) {
  final western = NumeralParser.toWesternDigits((phoneNumber ?? '').trim());
  final digits = western.replaceAll(RegExp('[^0-9]'), '');
  return western.startsWith('+') && digits.isNotEmpty ? '+$digits' : digits;
}

String? _international(String dialable) {
  if (dialable.startsWith('+')) return dialable.substring(1);
  if (dialable.startsWith('00')) return dialable.substring(2);
  // An Egyptian mobile as people write it: 01x and 8 more digits.
  if (RegExp(r'^01[0125][0-9]{8}$').hasMatch(dialable)) return '2$dialable';
  return null;
}
