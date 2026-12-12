import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase_client/src/google_play_signature.dart';

void main() {
  group('GooglePlaySignature', () {
    // A key pair made for this test with openssl; only the public half is
    // here. The signature is `openssl dgst -sha1 -sign` of [purchaseJson].
    const licenseKey =
        'MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAjScEkNHVgUkDYeHqq5iY'
        '8kOj7CuPrfsZU82LG9P3SwwFC+ayplU/11NzHHChMcrrRQ252FLE6gJt30Dwww/M'
        'c7TRORMr8Ie8sGANHYDQytd7UZMNhI98T9/kNqaJHjbu7zz0s6MLAprnw6kR7+NE'
        'N1NsyB0p5uhtXzyx8nrfQsKJbKXLshEQ8uz3tGF+7ClXkL8VIRArlAQjt2/EuIAL'
        '/64NPvRvxVM89gkat5l0FM+mtfJ/Q5ri7YGM/eA64/hbOStbFooCaVMT9tBiZC2i'
        'RmsD+B+fEKfEd17/ezE9/qNzTC/5cdMIb91xUZylKcFaY0WZZUo+rVWjd0ZHecp0'
        'QQIDAQAB';
    const purchaseJson =
        '{"orderId":"GPA.3301-2345-6789-01234","packageName":"com.alestiago.preguntas_mercancias","productId":"premium","purchaseTime":1765558920000,"purchaseState":0,"purchaseToken":"token-1","quantity":1,"acknowledged":false}';
    const signature =
        'F0oR0lJTJmoEDKt7OqR9knto579dCx7VjuTP89IVoHyDzIIaTFaAFvl74JA9Yrj8'
        'HahOSa490uR3crCjU92A0n4l5W3oKZMTKM2gQVryLcqTzveakUr6pNWaA9wyWwUa'
        '87YynVdMC5ZQHCEb3UCQAhPHv4ufTbf6tBAM4eQrgxjZumsfTQYMlxdk6sOpksxp'
        'W700F0oRU+8xaylKZmoXGT1jAlvnMZAbw/hbawmFjeU+kiSPBzRcue0uzcyHQlAX'
        '3+ZgPm8BR+7LERN0KQs0Yc+lrLBYMTLISjlwo5488IdirZ3niHTLwd6nfiKtN1HP'
        'ri8J9gh+93wM4AaiOn+euw==';

    final verifier = GooglePlaySignature(licenseKey);

    test('accepts a purchase Google Play signed', () {
      expect(verifier.verify(purchaseJson, signature), isTrue);
    });

    test('rejects a changed purchase', () {
      expect(
        verifier.verify(
          purchaseJson.replaceFirst('premium', 'premium2'),
          signature,
        ),
        isFalse,
      );
    });

    test('rejects a signature that is not Google Play\'s', () {
      expect(verifier.verify(purchaseJson, 'AAAA'), isFalse);
      expect(verifier.verify(purchaseJson, 'not base64!'), isFalse);
      expect(verifier.verify(purchaseJson, ''), isFalse);
    });

    test('rejects a purchase without its JSON', () {
      expect(verifier.verify('', signature), isFalse);
    });

    test('refuses a key that is not one', () {
      expect(() => GooglePlaySignature('not a key'), throwsFormatException);
      expect(() => GooglePlaySignature('AAAA'), throwsFormatException);
    });
  });
}
