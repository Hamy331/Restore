class ProfileReviewsState {
  const ProfileReviewsState({
    this.rows = const [],
    this.tags = const [],
    this.page = 0,
    required this.count,
    required this.average,
    this.more = false,
    this.busy = false,
    this.failed = false,
  });
  final List<Map> rows;
  final List tags;
  final int page, count;
  final double average;
  final bool more, busy, failed;

  ProfileReviewsState loading(bool reset) => ProfileReviewsState(
    rows: reset ? const [] : rows,
    tags: tags,
    page: reset ? 0 : page,
    count: count,
    average: average,
    more: !reset && more,
    busy: true,
  );
  ProfileReviewsState failure() => ProfileReviewsState(
    rows: rows,
    tags: tags,
    page: page,
    count: count,
    average: average,
    more: more,
    failed: true,
  );
}
