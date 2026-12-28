import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/api.dart';
import 'package:pointycastle/block/aes.dart';
import 'package:pointycastle/block/modes/gcm.dart';
import 'package:pointycastle/digests/sha256.dart';
import 'package:pointycastle/key_derivators/api.dart';
import 'package:pointycastle/key_derivators/pbkdf2.dart';
import 'package:pointycastle/macs/hmac.dart';

/// Why [PassphraseBox.open] refused a file.
enum PassphraseBoxError {
  /// Not one of our files, or made by a newer app.
  notABox,

  /// The password is wrong or the file is damaged; the cipher cannot tell
  /// which.
  wrongPassphrase,
}

class PassphraseBoxException implements Exception {
  const PassphraseBoxException(this.error);

  final PassphraseBoxError error;
}

/// Seals bytes with a password the user chose (024): AES-256-GCM under a
/// PBKDF2-HMAC-SHA256 key. Pure Dart and slow on purpose; run it off the
/// main isolate.
///
/// Layout: `"DFTR" | version(1) | iterations(4, big endian) | salt(16) |
/// nonce(12) | ciphertext | tag(16)`. Everything before the ciphertext is
/// authenticated with it.
abstract final class PassphraseBox {
  static const List<int> _magic = [0x44, 0x46, 0x54, 0x52];
  static const int _version = 1;
  static const int _saltStart = 9;
  static const int _nonceStart = _saltStart + 16;
  static const int _headerLength = _nonceStart + 12;
  static const int _tagLength = 16;

  /// About a second or two on a phone; kept in the file, so it can be raised
  /// later without breaking older files.
  static const int defaultIterations = 300000;

  /// A crafted file must not be able to keep the phone busy for hours.
  static const int _maxIterations = 5000000;

  static Uint8List seal(
    Uint8List plain,
    String passphrase, {
    int iterations = defaultIterations,
  }) {
    final random = Random.secure();
    final header = Uint8List(_headerLength)
      ..setAll(0, _magic)
      ..[4] = _version;
    ByteData.sublistView(header).setUint32(5, iterations);
    for (var i = _saltStart; i < _headerLength; i++) {
      header[i] = random.nextInt(256);
    }
    final sealed = _gcm(true, header, passphrase).process(plain);
    return (BytesBuilder(copy: false)
          ..add(header)
          ..add(sealed))
        .toBytes();
  }

  /// The sealed bytes. Throws a [PassphraseBoxException].
  static Uint8List open(Uint8List box, String passphrase) {
    if (box.length < _headerLength + _tagLength || box[4] != _version) {
      throw const PassphraseBoxException(PassphraseBoxError.notABox);
    }
    for (var i = 0; i < _magic.length; i++) {
      if (box[i] != _magic[i]) {
        throw const PassphraseBoxException(PassphraseBoxError.notABox);
      }
    }
    final header = Uint8List.sublistView(box, 0, _headerLength);
    final iterations = ByteData.sublistView(header).getUint32(5);
    if (iterations < 1 || iterations > _maxIterations) {
      throw const PassphraseBoxException(PassphraseBoxError.notABox);
    }
    try {
      return _gcm(
        false,
        header,
        passphrase,
      ).process(Uint8List.sublistView(box, _headerLength));
    } on InvalidCipherTextException {
      throw const PassphraseBoxException(PassphraseBoxError.wrongPassphrase);
    }
  }

  static GCMBlockCipher _gcm(
    bool encrypt,
    Uint8List header,
    String passphrase,
  ) {
    final derivator = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64))
      ..init(
        Pbkdf2Parameters(
          Uint8List.sublistView(header, _saltStart, _nonceStart),
          ByteData.sublistView(header).getUint32(5),
          32,
        ),
      );
    final key = derivator.process(
      Uint8List.fromList(utf8.encode(passphrase)),
    );
    return GCMBlockCipher(AESEngine())..init(
      encrypt,
      AEADParameters(
        KeyParameter(key),
        _tagLength * 8,
        Uint8List.sublistView(header, _nonceStart, _headerLength),
        header,
      ),
    );
  }
}
