import '../../models/category.dart';
import '../../models/menu_item.dart';

abstract class MenuState {}

class MenuInitial extends MenuState {}

class MenuLoading extends MenuState {}

class MenuLoaded extends MenuState {
  final List<Category> categories;
  final List<MenuItem> menuItems;

  MenuLoaded({required this.categories, required this.menuItems});
}

class MenuError extends MenuState {
  final String message;
  MenuError({required this.message});
}
