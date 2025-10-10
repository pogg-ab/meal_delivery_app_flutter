abstract class MenuEvent {}

class FetchMenuAndCategories extends MenuEvent {
  final String restaurantId;
  FetchMenuAndCategories({required this.restaurantId});
}
