enum Phase { loading, data, empty, offline, error, loadingMore }

class ViewState<T> {
  const ViewState(this.phase, [this.data]);
  final Phase phase;
  final T? data;
  bool get loading => phase == Phase.loading;
  bool get offline => phase == Phase.offline;
}
