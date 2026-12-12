import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/asn1.dart';
import 'package:pointycastle/export.dart';

/// Checks that Google Play signed a purchase, with the app's licensing key.
///
/// Google Play signs each purchase's JSON with the app's private key
/// (SHA1withRSA); the public half is the app's license key, in Play Console
/// under Monetize with Play > Monetization setup > Licensing.
///
/// Done on the device, since there is no server: it stops a fake billing
/// service, not a modified app (plan, Appendix A).
final class GooglePlaySignature {
  /// Throws a [FormatException] when [licenseKey] isn't a base64 RSA public
  /// key, so a wrong key fails at start-up, not at the first purchase.
  GooglePlaySignature(String licenseKey) : _key = _parseKey(licenseKey);

  final RSAPublicKey _key;

  /// Whether [signature] (base64) is Google Play's signature of
  /// [signedData], the purchase's original JSON, byte for byte.
  bool verify(String signedData, String signature) {
    if (signedData.isEmpty || signature.isEmpty) {
      return false;
    }
    try {
      final signer = RSASigner(SHA1Digest(), _sha1DigestIdentifier)
        ..init(false, PublicKeyParameter<RSAPublicKey>(_key));
      return signer.verifySignature(
        Uint8List.fromList(utf8.encode(signedData)),
        RSASignature(base64.decode(signature)),
      );
    } on Object {
      // A malformed signature is not Google's.
      return false;
    }
  }

  /// The DER object identifier of SHA-1, as PKCS #1 signatures carry it.
  static const _sha1DigestIdentifier = '06052b0e03021a';

  /// Reads an X.509 SubjectPublicKeyInfo holding an RSA key: a sequence of the
  /// algorithm and a bit string, which holds the modulus and the exponent.
  static RSAPublicKey _parseKey(String licenseKey) {
    try {
      final der = base64.decode(licenseKey.trim());
      final info = ASN1Parser(der).nextObject() as ASN1Sequence;
      final bits = info.elements![1] as ASN1BitString;
      final rsaKey =
          ASN1Parser(Uint8List.fromList(bits.stringValues!)).nextObject()
              as ASN1Sequence;
      final modulus = (rsaKey.elements![0] as ASN1Integer).integer!;
      final exponent = (rsaKey.elements![1] as ASN1Integer).integer!;
      return RSAPublicKey(modulus, exponent);
    } on Object catch (error) {
      throw FormatException('Not a Google Play license key: $error');
    }
  }
}
