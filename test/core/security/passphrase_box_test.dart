import 'dart:convert';
import 'dart:typed_data';

import 'package:daftary/core/security/passphrase_box.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final plain = Uint8List.fromList(utf8.encode('دفتري 1,700'));
  Uint8List seal([String password = 'correct horse']) =>
      PassphraseBox.seal(plain, password, iterations: 10);
  Matcher refuses(PassphraseBoxError error) => throwsA(
    isA<PassphraseBoxException>().having((e) => e.error, 'error', error),
  );

  test('opens with its password, and never seals the same way twice', () {
    final a = seal();
    expect(PassphraseBox.open(a, 'correct horse'), plain);
    expect(seal(), isNot(a));
    expect(latin1.decode(a), isNot(contains('1,700')));
  });

  test('refuses another password', () {
    expect(
      () => PassphraseBox.open(seal(), 'Correct horse'),
      refuses(PassphraseBoxError.wrongPassphrase),
    );
  });

  test('refuses a change anywhere after the header fields', () {
    for (final at in [9, 25, 37]) {
      final box = seal();
      box[at] ^= 1;
      expect(
        () => PassphraseBox.open(box, 'correct horse'),
        refuses(PassphraseBoxError.wrongPassphrase),
        reason: 'byte $at',
      );
    }
  });

  test('refuses what is not a box, and an absurd iteration count', () {
    final notOurs = seal()..[0] = 0;
    final newer = seal()..[4] = 2;
    final slow = seal()..[5] = 0xff;
    for (final bytes in [Uint8List(0), Uint8List(200), notOurs, newer, slow]) {
      expect(
        () => PassphraseBox.open(bytes, 'correct horse'),
        refuses(PassphraseBoxError.notABox),
      );
    }
  });
}
