import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wayagram/core/data/model/model.dart';

part 'categories_filter_widget_vm.g.dart';

class CategoryFilterState {
  final List<String> selected;

  CategoryFilterState({this.selected = const []});

  CategoryFilterState copyWith({List<String>? selected}) {
    return CategoryFilterState(selected: selected ?? this.selected);
  }
}

@riverpod
class CategoriesFilterWidgetVm extends _$CategoriesFilterWidgetVm {
  @override
  CategoryFilterState build() {
    return CategoryFilterState();
  }

  List<String> updateSelectedCategory(Select cat) {
    final selectedList = List<String>.from(state.selected);

    if (selectedList.contains(cat.value)) {
      selectedList.remove(cat.value);
    } else {
      selectedList.add(cat.value);
    }

    state = state.copyWith(selected: selectedList);
    return selectedList;
  }

  List<String> selectAll() {
    state = state.copyWith(selected: []);
    return [];
  }
}
