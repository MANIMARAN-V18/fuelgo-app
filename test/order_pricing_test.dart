import 'package:flutter_test/flutter_test.dart';
import 'package:fuel/utils/order_pricing.dart';

void main() {
  group('calculateOrderTotal', () {
    test('calculates Express delivery with safety seal fee', () {
      final total = calculateOrderTotal(
        pricePerLitre: 100,
        quantity: 10,
        deliverySpeed: 'Express',
        deliveryFeeStandard: 30,
        deliveryFeeExpress: 60,
        safetySealFee: 15,
      );

      expect(total, equals(1075));
    });

    test('calculates Standard delivery with safety seal fee', () {
      final total = calculateOrderTotal(
        pricePerLitre: 92,
        quantity: 5,
        deliverySpeed: 'Standard',
        deliveryFeeStandard: 30,
        deliveryFeeExpress: 60,
        safetySealFee: 15,
      );

      expect(total, equals(505));
    });

    test('includes safety seal fee even for 1 liter', () {
      final total = calculateOrderTotal(
        pricePerLitre: 85,
        quantity: 1,
        deliverySpeed: 'Standard',
        deliveryFeeStandard: 30,
        deliveryFeeExpress: 60,
        safetySealFee: 15,
      );

      expect(total, equals(130));
    });
  });
}
