import 'package:flutter_test/flutter_test.dart';
import 'package:vegham_delivery/core/models/paged_result.dart';

void main() {
  test('page maths', () {
    const page = PagedResult<int>(items: [1, 2, 3, 4, 5], totalCount: 45, page: 1, pageSize: 20);
    expect(page.pageCount, 3);
    expect(page.hasPrevious, isTrue);
    expect(page.hasNext, isTrue);
    expect(page.firstItemNumber, 21);
    expect(page.lastItemNumber, 25);
  });

  test('empty result has one page and no navigation', () {
    const page = PagedResult<int>(items: [], totalCount: 0, page: 0, pageSize: 20);
    expect(page.pageCount, 1);
    expect(page.hasNext, isFalse);
    expect(page.firstItemNumber, 0);
  });
}
