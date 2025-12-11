import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wayagram/features/shop/data/model/shop_state.dart';

part 'paginated_data_vm.g.dart';

class PaginatedDataState {
  final bool isLoading;
  final List<dynamic> data;
  final bool hasNextPage;
  final int currentPage;
  final bool initialLoading;

  const PaginatedDataState({
    this.isLoading = false,
    this.hasNextPage = false,
    this.initialLoading = false,
    this.data = const [],
    this.currentPage = 1,
  });

  PaginatedDataState copyWith({
    bool? isLoading,
    bool? hasNextPage,
    List<dynamic>? data,
    int? currentPage,
    bool? initialLoading,
  }) {
    return PaginatedDataState(
      isLoading: isLoading ?? this.isLoading,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      currentPage: currentPage ?? this.currentPage,
      initialLoading: initialLoading ?? this.initialLoading,
      data: data ?? this.data,
    );
  }
}

@riverpod
class PaginatedDataVm extends _$PaginatedDataVm {
  @override
  PaginatedDataState build() {
    return PaginatedDataState();
  }

  Future<void> initialize(
    Future<PaginatedResult?> Function({required int page}) fetchData,
  ) async {
    try {
      state = state.copyWith(initialLoading: true);

      if (state.currentPage > 1) {
        state = state.copyWith(currentPage: 1, data: []);
      }
      final result = await fetchData(page: 1);
      if (result != null) {
        state =
            state.copyWith(hasNextPage: result.hasNextPage, data: result.items);
      }
    } catch (_) {
      rethrow;
    } finally {
      state = state.copyWith(initialLoading: false);
    }
  }

  Future<void> loadMoreItems(
      Future<PaginatedResult?> Function({required int page})
          fetchData) async {
    if (!state.hasNextPage || state.isLoading) return;
    state = state.copyWith(isLoading: true);

    try {
      final result = await fetchData(page: state.currentPage + 1);
      if (result != null && result.items.isNotEmpty) {
        state = state.copyWith(
          data: [...state.data, ...result.items],
          currentPage: state.currentPage + 1,
          hasNextPage: result.hasNextPage,
          isLoading: false,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }
}
