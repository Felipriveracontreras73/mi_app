class Sale {
  final String crop;
  final double quantity;
  final double unitPrice;
  final DateTime date;
  final String buyer;
  final String partner;

  Sale({
    required this.crop,
    required this.quantity,
    required this.unitPrice,
    required this.date,
    required this.buyer,
    required this.partner,
  });

  double get total => quantity * unitPrice;
}
