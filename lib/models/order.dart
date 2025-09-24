class Order {
  final String restaurant;
  final String status;
  final String id;
  final List<String> items;
  final String date;
  final double total;
  final String image;

  Order({
    required this.restaurant,
    required this.status,
    required this.id,
    required this.items,
    required this.date,
    required this.total,
    required this.image,
  });
}
