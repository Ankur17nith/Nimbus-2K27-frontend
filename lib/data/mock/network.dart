enum NetworkMode { online, offline, failing }

class FakeNetwork {
  FakeNetwork({this.latency = const Duration(milliseconds: 1400)});
  final Duration latency;
  NetworkMode mode = NetworkMode.online;
  bool get offline => mode == NetworkMode.offline;
  Future<void> delay({bool first = true}) async {
    await Future<void>.delayed(
      first ? latency : const Duration(milliseconds: 600),
    );
    if (mode == NetworkMode.failing) throw StateError('Connection failed');
  }
}
