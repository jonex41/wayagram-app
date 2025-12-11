import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'filter_vm.g.dart';

class FilterState {
  final List<String> selectedCategory;
  final String minPrice;
  final String maxPrice;
  final List<String> deliveryType;
  final List<String> discountType;
  final int minHeight;
  final int maxHeight;
  final int minWidth;
  final int maxWidth;
  final int minDepth;
  final int maxDepth;
  final String location;
  final List<String> condition;
  final List<String> colors;
  final List<String> chosenStates;

  const FilterState(
      {this.selectedCategory = const [],
      this.minPrice = '',
      this.maxPrice = '',
      this.deliveryType = const [],
      this.discountType = const [],
      this.condition = const [],
      this.chosenStates = const [],
      this.minHeight = 0,
      this.maxHeight = 100,
      this.minWidth = 0,
      this.maxWidth = 100,
      this.minDepth = 0,
      this.maxDepth = 100,
      this.location = '',
      this.colors = const []});

  FilterState copyWith({
    List<String>? selectedCategory,
    String? minPrice,
    String? maxPrice,
    List<String>? deliveryType,
    List<String>? discountType,
    int? minHeight,
    int? maxHeight,
    int? minWidth,
    int? maxWidth,
    int? minDepth,
    int? maxDepth,
    String? location,
    List<String>? colors,
    List<String>? chosenStates,
    List<String>? condition,
  }) {
    return FilterState(
      selectedCategory: selectedCategory ?? this.selectedCategory,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      deliveryType: deliveryType ?? this.deliveryType,
      discountType: discountType ?? this.discountType,
      minHeight: minHeight ?? this.minHeight,
      maxHeight: maxHeight ?? this.maxHeight,
      minWidth: minWidth ?? this.minWidth,
      maxWidth: maxWidth ?? this.maxWidth,
      minDepth: minDepth ?? this.minDepth,
      maxDepth: maxDepth ?? this.maxDepth,
      location: location ?? this.location,
      colors: colors ?? this.colors,
      chosenStates: chosenStates ?? this.chosenStates,
      condition: condition ?? this.condition,
    );
  }
}

@riverpod
class FilterVm extends _$FilterVm {
  @override
  FilterState build() => const FilterState();

  void updateCategory(String category) {
    final categories = List<String>.from(state.selectedCategory);
    if (categories.contains(category)) {
      categories.remove(category);
    } else {
      categories.add(category);
    }
    state = state.copyWith(selectedCategory: categories);
  }

  void updateStates(String chosenState) {
    final states = List<String>.from(state.chosenStates);
    if (states.contains(chosenState)) {
      states.remove(chosenState);
    } else {
      states.add(chosenState);
    }
    state = state.copyWith(chosenStates: states);
  }

  void updatePriceRange(String min, String max) {
    state = state.copyWith(minPrice: min, maxPrice: max);
  }

  void updateDeliveryType(String type) {
    final deliveryTypes = List<String>.from(state.deliveryType);
    if (deliveryTypes.contains(type)) {
      deliveryTypes.remove(type);
    } else {
      deliveryTypes.add(type);
    }
    state = state.copyWith(deliveryType: deliveryTypes);
  }

  void updateCondition(String cond) {
    final conditions = List<String>.from(state.condition);
    if (conditions.contains(cond)) {
      conditions.remove(cond);
    } else {
      conditions.add(cond);
    }
    state = state.copyWith(condition: conditions);
  }

  void updateDiscountType(String type) {
    final discountTypes = List<String>.from(state.discountType);
    if (discountTypes.contains(type)) {
      discountTypes.remove(type);
    } else {
      discountTypes.add(type);
    }
    state = state.copyWith(discountType: discountTypes);
  }

  void updateHeight(int min, int max) {
    state = state.copyWith(minHeight: min, maxHeight: max);
  }

  void updateColors(String color) {
    final colors = List<String>.from(state.colors);
    if (colors.contains(color)) {
      colors.remove(color);
    } else {
      colors.add(color);
    }
    state = state.copyWith(colors: colors);
  }

  void updateDepth(int min, int max) {
    state = state.copyWith(minDepth: min, maxDepth: max);
  }

  void updateWidth(int min, int max) {
    state = state.copyWith(minWidth: min, maxWidth: max);
  }

  void updateLocation(String location) {
    state = state.copyWith(location: location);
  }

  void reset() {
    state = const FilterState();
  }
}
