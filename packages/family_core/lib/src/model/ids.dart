import 'dart:math';

final _random = Random.secure();

/// UUIDv7: time-ordered, so ids stay stable and sortable through backup, restore and merge.
String uuidV7({DateTime? now}) {
  final ms = (now ?? DateTime.now()).millisecondsSinceEpoch;
  final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
  for (var i = 0; i < 6; i++) {
    bytes[i] = (ms >> (8 * (5 - i))) & 0xff;
  }
  bytes[6] = 0x70 | (bytes[6] & 0x0f);
  bytes[8] = 0x80 | (bytes[8] & 0x3f);
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

/// Hybrid logical clock. Encoded as a fixed-width string so plain string order is clock order.
class Hlc implements Comparable<Hlc> {
  const Hlc(this.millis, this.counter, this.node);

  factory Hlc.parse(String s) {
    final parts = s.split(':');
    return Hlc(int.parse(parts[0]), int.parse(parts[1], radix: 16), parts.sublist(2).join(':'));
  }

  final int millis;
  final int counter;
  final String node;

  @override
  int compareTo(Hlc other) {
    final c = millis.compareTo(other.millis);
    if (c != 0) return c;
    final d = counter.compareTo(other.counter);
    return d != 0 ? d : node.compareTo(other.node);
  }

  @override
  String toString() => '${millis.toString().padLeft(15, '0')}:${counter.toRadixString(16).padLeft(4, '0')}:$node';
}

class HlcClock {
  HlcClock(this.node, {Hlc? last}) : _last = last ?? Hlc(0, 0, node);

  final String node;
  Hlc _last;

  Hlc now([DateTime? wall]) {
    final ms = (wall ?? DateTime.now()).millisecondsSinceEpoch;
    _last = ms > _last.millis ? Hlc(ms, 0, node) : Hlc(_last.millis, _last.counter + 1, node);
    return _last;
  }

  /// Advances past a clock value received from another device.
  Hlc receive(Hlc remote, [DateTime? wall]) {
    final ms = (wall ?? DateTime.now()).millisecondsSinceEpoch;
    final maxMs = [ms, _last.millis, remote.millis].reduce((a, b) => a > b ? a : b);
    int counter;
    if (maxMs == _last.millis && maxMs == remote.millis) {
      counter = (_last.counter > remote.counter ? _last.counter : remote.counter) + 1;
    } else if (maxMs == _last.millis) {
      counter = _last.counter + 1;
    } else if (maxMs == remote.millis) {
      counter = remote.counter + 1;
    } else {
      counter = 0;
    }
    _last = Hlc(maxMs, counter, node);
    return _last;
  }
}
