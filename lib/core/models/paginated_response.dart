class PaginatedResponse<T> {
  final List<T> items;
  final int total;
  final int skip;
  final int limit;

  const PaginatedResponse({
    required this.items,
    required this.total,
    required this.skip,
    required this.limit,
  });

  int get nextSkip => skip + items.length;

  bool get hasMore => items.isNotEmpty && nextSkip < total;

  factory PaginatedResponse.fromMap({
    required Map<String, dynamic> map,
    required String itemsKey,
    required T Function(Map<String, dynamic>) itemFromMap,
  }) {
    final List<Map<String, dynamic>> itemsMap = (map[itemsKey] as List)
        .cast<Map<String, dynamic>>();
    return PaginatedResponse(
      items: itemsMap.map<T>((item) => itemFromMap(item)).toList(),
      limit: map['limit'] as int,
      skip: map['skip'] as int,
      total: map['total'] as int,
    );
  }
}
