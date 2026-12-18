import 'package:meta/meta.dart';

/// One page of a server-side paginated query.
@immutable
class PagedResult<T> {
  const PagedResult({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.pageSize,
  });

  final List<T> items;
  final int totalCount;

  /// Zero-based page index.
  final int page;
  final int pageSize;

  int get pageCount => totalCount == 0 ? 1 : (totalCount / pageSize).ceil();
  bool get hasPrevious => page > 0;
  bool get hasNext => page + 1 < pageCount;
  int get firstItemNumber => totalCount == 0 ? 0 : page * pageSize + 1;
  int get lastItemNumber => page * pageSize + items.length;
}
