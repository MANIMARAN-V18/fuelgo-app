/// Computes the grand total for a fuel order including delivery and safety seal fees.
int calculateOrderTotal({
  required int pricePerLitre,
  required int quantity,
  required String deliverySpeed,
  required int deliveryFeeStandard,
  required int deliveryFeeExpress,
  required int safetySealFee,
}) {
  final fuelTotal = pricePerLitre * quantity;
  final deliveryFee =
      deliverySpeed == 'Express' ? deliveryFeeExpress : deliveryFeeStandard;
  return fuelTotal + deliveryFee + safetySealFee;
}
