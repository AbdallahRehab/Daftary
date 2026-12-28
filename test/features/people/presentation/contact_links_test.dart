import 'package:daftary/features/people/presentation/contact_links.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String? number(String? phone) =>
      whatsAppUri(phone, message: 'hi')?.pathSegments.single;

  test('an Egyptian mobile gets its country code', () {
    expect(number('01001234567'), '201001234567');
    expect(number('010 0123-4567'), '201001234567');
    expect(number('٠١٠٠١٢٣٤٥٦٧'), '201001234567');
  });

  test('an international number is used as it is', () {
    expect(number('+966 50 123 4567'), '966501234567');
    expect(number('00966501234567'), '966501234567');
  });

  test('no WhatsApp link when the country cannot be told', () {
    expect(number('0221234567'), isNull);
    expect(number('12345'), isNull);
    expect(number(''), isNull);
    expect(number(null), isNull);
  });

  test('the message is typed in, line breaks included', () {
    final uri = whatsAppUri('01001234567', message: 'حسابنا\n500 ج.م')!;
    expect(uri.host, 'wa.me');
    expect(uri.queryParameters['text'], 'حسابنا\n500 ج.م');
  });

  test('any number with digits can be called', () {
    expect(callUri('02 2123 4567').toString(), 'tel:0221234567');
    expect(callUri('+20 100 123 4567').toString(), 'tel:+201001234567');
    expect(callUri('—'), isNull);
    expect(callUri(null), isNull);
  });
}
