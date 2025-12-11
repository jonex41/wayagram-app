import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayagram/shared/paginated_data/vm/paginated_data_vm.dart';
import 'package:wayagram/features/shop/data/model/shop_state.dart';

class PaginatedDataView<T> extends ConsumerStatefulWidget {
  final Future<PaginatedResult<T>?> Function({required int page}) fetchData;
  final Widget Function(List<T>, ScrollController) result;
  final Widget? loadingState;
  final Widget? emptyState;
  final bool hasSearchFilter;
  final Widget? trailingWidget;

  const PaginatedDataView({
    super.key,
    this.hasSearchFilter = false,
    this.emptyState,
    required this.fetchData,
    this.trailingWidget,
    this.loadingState,
    required this.result,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _PaginatedDataViewState<T>();
}

class _PaginatedDataViewState<T> extends ConsumerState<PaginatedDataView<T>> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    _scrollController.addListener(_scrollListener);
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      ref.read(paginatedDataVmProvider.notifier).initialize(widget.fetchData);
    });
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 100) {
      ref
          .read(paginatedDataVmProvider.notifier)
          .loadMoreItems(widget.fetchData);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(paginatedDataVmProvider);

    if (state.initialLoading) {
      return widget.loadingState ??
          const Center(child: CircularProgressIndicator());
    }

    if (state.data.isEmpty) {
      return Center(child: widget.emptyState ?? const Text("No Data"));
    }

    return ListView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        if (widget.trailingWidget != null) ...[
          widget.trailingWidget ?? SizedBox.shrink(),
        ],
        RefreshIndicator(
          onRefresh: () async {
            ref
                .read(paginatedDataVmProvider.notifier)
                .initialize(widget.fetchData);
          },
          child: widget.result(state.data.cast<T>(), _scrollController),
        ),
        if (state.isLoading)
          widget.loadingState ??
              const Center(child: CircularProgressIndicator()),
      ],
    );
  }
}
