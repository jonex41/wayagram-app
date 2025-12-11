import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'product_image_widget_vm.g.dart';

class ProductImageState {
  final int currentPage;

  const ProductImageState({this.currentPage = 0});

  ProductImageState copyWith({int? currentPage}) {
    return ProductImageState(currentPage: currentPage ?? this.currentPage);
  }
}

@riverpod
class ProductImageWidgetVm extends _$ProductImageWidgetVm {
  late final PageController _pageController;

  @override
  ProductImageState build() {
    _pageController = PageController();
    ref.onDispose(() => _pageController.dispose());
    return const ProductImageState();
  }

  int get currentPage => state.currentPage;
  PageController get pageController => _pageController;

  void changePage(int page) {
    state = state.copyWith(currentPage: page);
  }
}
