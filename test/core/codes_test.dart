import 'package:flutter_test/flutter_test.dart';
import 'package:nimbus/data/models/models.dart';
import 'package:nimbus/data/mock/campus.dart';
import 'package:nimbus/data/mock/decode.dart';
import 'package:nimbus/data/mock/network.dart';

void main() {
  test('rotating code is event-specific and expires at the next window', () {
    final codes = Campus().codes;
    final now = DateTime.fromMillisecondsSinceEpoch(300000);
    final token = codes.payload('showcase', now);
    Checkin verify(int seconds, String id) {
      final at = now.add(Duration(seconds: seconds));
      return decode(token, id, at, codes.currentCode(id, at));
    }

    expect(verify(0, 'showcase'), Checkin.success);
    expect(verify(29, 'showcase'), Checkin.success);
    expect(verify(30, 'showcase'), Checkin.expired);
    expect(verify(1, 'other'), Checkin.wrongEvent);
    expect(verify(-1, 'showcase'), Checkin.expired);
  });
  test('offline scans sync once', () async {
    final data = Campus();
    data.network.mode = NetworkMode.offline;
    expect(await data.scan('showcase', ''), Checkin.queued);
    expect(await data.scan('showcase', ''), Checkin.already);
    data.network.mode = NetworkMode.online;
    data.sync();
    expect(data.pending, isEmpty);
    expect(data.confirmed, {'showcase'});
    expect(await data.scan('showcase', ''), Checkin.already);
  });
}
