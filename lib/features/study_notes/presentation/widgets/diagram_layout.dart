import 'dart:math' as math;
import 'dart:ui';

/// Layered layout for node-and-edge diagrams and flowcharts (pure Dart, no
/// widgets — unit-testable). A simplified Sugiyama method:
///   1. cycles are broken by reversing DFS back edges (state machines such as
///      Running → Ready keep their arrow; it is drawn as a side curve);
///   2. layers by longest path, so every forward edge points down (or right);
///   3. crossings reduced with barycenter sweeps;
///   4. each layer centred; sizes come from the measured labels, so long or
///      Hindi labels never overlap.
class DiagramLayout {
  DiagramLayout._(this.rects, this.size, this.routes, this.groupRects);

  /// Node id → box on the canvas.
  final Map<String, Rect> rects;
  final Size size;
  final List<EdgeRoute> routes;

  /// Group id → box around its nodes (room for the group label on top).
  final Map<String, Rect> groupRects;

  static const double margin = 16;
  static const double groupPad = 10;
  static const double groupLabel = 20;

  static DiagramLayout compute({
    required List<String> ids,
    required Map<String, Size> sizes,
    required List<(String, String)> edges,
    bool leftToRight = false,
    Map<String, String?> groupOf = const {},
    double layerGap = 64,
    double nodeGap = 28,
  }) {
    final index = {for (final (i, id) in ids.indexed) id: i};
    final out = {for (final id in ids) id: <String>[]};
    for (final (a, b) in edges) {
      if (a != b) out[a]!.add(b);
    }

    // 1. DFS from sources first (then any unvisited node): back edges found.
    final hasIn = {for (final (_, b) in edges) b};
    final order = [
      ...ids.where((id) => !hasIn.contains(id)),
      ...ids.where(hasIn.contains),
    ];
    final state = <String, int>{}; // 1 = on stack, 2 = done
    final back = <(String, String)>{};
    final dfsOrder = <String>[];
    void dfs(String v) {
      state[v] = 1;
      dfsOrder.add(v);
      for (final w in out[v]!) {
        if (state[w] == 1) {
          back.add((v, w));
        } else if (state[w] == null) {
          dfs(w);
        }
      }
      state[v] = 2;
    }

    for (final v in order) {
      if (state[v] == null) dfs(v);
    }
    // Forward graph (back edges reversed for layering only).
    final fwd = <(String, String)>[
      for (final (a, b) in edges)
        if (a != b) back.contains((a, b)) ? (b, a) : (a, b),
    ];

    // 2. Longest-path layers (Kahn order on the acyclic forward graph).
    final layer = {for (final id in ids) id: 0};
    final indeg = {for (final id in ids) id: 0};
    final next = {for (final id in ids) id: <String>[]};
    for (final (a, b) in fwd) {
      next[a]!.add(b);
      indeg[b] = indeg[b]! + 1;
    }
    final queue = [...ids.where((id) => indeg[id] == 0)];
    while (queue.isNotEmpty) {
      final v = queue.removeAt(0);
      for (final w in next[v]!) {
        layer[w] = math.max(layer[w]!, layer[v]! + 1);
        indeg[w] = indeg[w]! - 1;
        if (indeg[w] == 0) queue.add(w);
      }
    }
    final nLayers = layer.values.fold(0, math.max) + 1;
    final layers = List.generate(nLayers, (_) => <String>[]);
    final discovered = {for (final (i, id) in dfsOrder.indexed) id: i};
    for (final id in ids) {
      layers[layer[id]!].add(id);
    }
    for (final l in layers) {
      l.sort((a, b) => discovered[a]!.compareTo(discovered[b]!));
    }

    // 3. Barycenter sweeps (down then up) to reduce crossings.
    final neighbours = {for (final id in ids) id: <String>{}};
    for (final (a, b) in fwd) {
      neighbours[a]!.add(b);
      neighbours[b]!.add(a);
    }
    for (var sweep = 0; sweep < 4; sweep++) {
      final down = sweep.isEven;
      final range = down
          ? List.generate(nLayers - 1, (i) => i + 1)
          : List.generate(nLayers - 1, (i) => nLayers - 2 - i);
      for (final li in range) {
        final ref = layers[down ? li - 1 : li + 1];
        final pos = {for (final (i, id) in ref.indexed) id: i};
        double bary(String id) {
          final ns = neighbours[id]!.where(pos.containsKey).toList();
          if (ns.isEmpty) return layers[li].indexOf(id).toDouble();
          return ns.map((n) => pos[n]!).reduce((a, b) => a + b) / ns.length;
        }

        final scored = {for (final id in layers[li]) id: bary(id)};
        layers[li].sort((a, b) {
          final c = scored[a]!.compareTo(scored[b]!);
          return c != 0 ? c : index[a]!.compareTo(index[b]!);
        });
      }
    }

    // 4. Coordinates. Main axis = layers; cross axis = nodes within a layer.
    final hasGroups = groupOf.values.any((g) => g != null);
    final extra = hasGroups ? groupPad + groupLabel : 0.0;
    double main(Size s) => leftToRight ? s.width : s.height;
    double cross(Size s) => leftToRight ? s.height : s.width;
    final layerDepth = [
      for (final l in layers)
        l.map((id) => main(sizes[id]!)).fold(0.0, math.max),
    ];
    final layerSpan = [
      for (final l in layers)
        l.map((id) => cross(sizes[id]!)).fold(0.0, (a, b) => a + b) +
            nodeGap * math.max(0, l.length - 1),
    ];
    final widest = layerSpan.fold(0.0, math.max);
    final rects = <String, Rect>{};
    var at = margin + extra;
    for (final (li, l) in layers.indexed) {
      var c = margin + extra + (widest - layerSpan[li]) / 2;
      for (final id in l) {
        final s = sizes[id]!;
        // Centre each node in its layer band.
        final m = at + (layerDepth[li] - main(s)) / 2;
        rects[id] = leftToRight
            ? Rect.fromLTWH(m, c, s.width, s.height)
            : Rect.fromLTWH(c, m, s.width, s.height);
        c += cross(s) + nodeGap;
      }
      // Group label room only where one group ends and the next begins.
      final groupChange =
          hasGroups &&
          li + 1 < nLayers &&
          !_sameGroups(layers[li], layers[li + 1], groupOf);
      at += layerDepth[li] + layerGap + (groupChange ? extra : 0);
    }

    // Groups: a box around their members.
    final groupRects = <String, Rect>{};
    for (final id in ids) {
      final g = groupOf[id];
      if (g == null) continue;
      final r = rects[id]!.inflate(groupPad);
      final withLabel = Rect.fromLTRB(
        r.left,
        r.top - groupLabel,
        r.right,
        r.bottom,
      );
      groupRects[g] = groupRects[g]?.expandToInclude(withLabel) ?? withLabel;
    }

    // Edge routes. Straight when the segment is clear; otherwise (back edges,
    // same-layer edges, edges that skip layers and would pass behind boxes) an
    // orthogonal side route: out of the box sideways, along a lane outside
    // every box of the spanned layers, back in. The far side (right / bottom)
    // is used unless a neighbour blocks the way out; parallel routes get
    // their own lane, so lines and labels never sit on top of each other.
    const laneGap = 30.0;
    bool crossesBoxes(String a, String b) {
      final p = rects[a]!.center;
      final q = rects[b]!.center;
      for (final MapEntry(key: id, value: r) in rects.entries) {
        if (id == a || id == b) continue;
        for (var t = 0.05; t < 1; t += 0.05) {
          if (r.inflate(2).contains(Offset.lerp(p, q, t)!)) return true;
        }
      }
      return false;
    }

    // Is there a box between [id] and the [far] side of its own layer?
    bool blocked(String id, {required bool far}) {
      final r = rects[id]!;
      return layers[layer[id]!].any((o) {
        if (o == id) return false;
        final x = rects[o]!;
        return leftToRight
            ? (far ? x.top >= r.bottom : x.bottom <= r.top)
            : (far ? x.left >= r.right : x.right <= r.left);
      });
    }

    final plans =
        <
          (int, String, String, bool, double?, bool, int)
        >[]; // index, a, b, curved, lane, nearSide, laneNo
    final used =
        <(int, int, bool, int)>[]; // minLayer, maxLayer, nearSide, lane
    for (final (i, (a, b)) in edges.indexed) {
      final curved =
          a == b ||
          back.contains((a, b)) ||
          layer[a] == layer[b] ||
          crossesBoxes(a, b);
      if (!curved || a == b) {
        plans.add((i, a, b, curved, null, false, 0));
        continue;
      }
      final lo = math.min(layer[a]!, layer[b]!);
      final hi = math.max(layer[a]!, layer[b]!);
      final farBlocked = blocked(a, far: true) || blocked(b, far: true);
      final nearBlocked = blocked(a, far: false) || blocked(b, far: false);
      final near = farBlocked && !nearBlocked;
      final n = used
          .where((u) => u.$3 == near && u.$1 <= hi && lo <= u.$2)
          .length;
      used.add((lo, hi, near, n));
      final spanned = [
        for (final id in ids)
          if (layer[id]! >= lo && layer[id]! <= hi) rects[id]!,
      ];
      final double lane = near
          ? (leftToRight
                        ? spanned.map((r) => r.top)
                        : spanned.map((r) => r.left))
                    .fold(double.infinity, math.min) -
                18 -
                laneGap * n
          : (leftToRight
                        ? spanned.map((r) => r.bottom)
                        : spanned.map((r) => r.right))
                    .fold(0.0, math.max) +
                18 +
                laneGap * n;
      plans.add((i, a, b, true, lane, near, n));
    }

    // Lanes on the near side may need room: shift everything (lane label ~40).
    final minLane = plans
        .where((p) => p.$5 != null && p.$6)
        .map((p) => p.$5!)
        .fold(double.infinity, math.min);
    final shift = minLane.isFinite && minLane - 40 < margin
        ? margin + 40 - minLane
        : 0.0;
    final d = leftToRight ? Offset(0, shift) : Offset(shift, 0);
    if (shift > 0) {
      rects.updateAll((_, r) => r.shift(d));
      groupRects.updateAll((_, r) => r.shift(d));
    }

    final routes = [
      for (final (i, a, b, curved, lane, _, n) in plans)
        EdgeRoute(
          index: i,
          from: rects[a]!,
          to: rects[b]!,
          curved: curved,
          leftToRight: leftToRight,
          self: a == b,
          lane: lane == null ? null : lane + shift,
          // Labels on neighbouring lanes are staggered along the route.
          labelT: 0.5 - 0.14 * (n % 3),
        ),
    ];

    var maxX = 0.0;
    var maxY = 0.0;
    for (final r in [...rects.values, ...groupRects.values]) {
      maxX = math.max(maxX, r.right);
      maxY = math.max(maxY, r.bottom);
    }
    // Room for the side routes on the far side (plus their labels).
    for (final r in routes.where((r) => r.curved)) {
      final reach = r.c1;
      maxX = math.max(maxX, reach.dx + (leftToRight ? 0 : 48));
      maxY = math.max(maxY, reach.dy + (leftToRight ? 24 : 0));
    }
    return DiagramLayout._(
      rects,
      Size(maxX + margin, maxY + margin),
      routes,
      groupRects,
    );
  }

  /// True when no two node boxes overlap (tests / safety).
  bool get overlapFree {
    final rs = rects.values.toList();
    for (var i = 0; i < rs.length; i++) {
      for (var j = i + 1; j < rs.length; j++) {
        if (rs[i].overlaps(rs[j])) return false;
      }
    }
    return true;
  }
}

bool _sameGroups(List<String> a, List<String> b, Map<String, String?> g) {
  final x = {for (final id in a) g[id]};
  final y = {for (final id in b) g[id]};
  return x.length == y.length && x.containsAll(y);
}

/// Geometry of one edge, from box to box.
class EdgeRoute {
  EdgeRoute({
    required this.index,
    required this.from,
    required this.to,
    required this.curved,
    required this.leftToRight,
    this.self = false,
    this.lane,
    this.labelT = 0.5,
  });

  /// Where along a side route its label sits (staggered between lanes).
  final double labelT;
  final int index;

  /// Side lane (x for top-to-bottom, y for left-to-right) of a routed edge.
  final double? lane;
  final Rect from;
  final Rect to;
  final bool curved;
  final bool leftToRight;
  final bool self;

  /// Control point of a curved edge: pushed to the side so it never runs
  /// through the boxes it connects.
  /// Cubic control points: leave the box sideways, run along the lane, come
  /// back in — the curve never passes behind another box.
  Offset get c1 => switch (lane) {
    null => control,
    final l =>
      leftToRight ? Offset(from.center.dx, l) : Offset(l, from.center.dy),
  };
  Offset get c2 => switch (lane) {
    null => control,
    final l => leftToRight ? Offset(to.center.dx, l) : Offset(l, to.center.dy),
  };

  Offset get control {
    final mid = (from.center + to.center) / 2;
    if (self) return from.centerRight + const Offset(40, 0);
    return leftToRight
        ? Offset(mid.dx, math.max(from.bottom, to.bottom) + 36)
        : Offset(math.max(from.right, to.right) + 36, mid.dy);
  }
}
