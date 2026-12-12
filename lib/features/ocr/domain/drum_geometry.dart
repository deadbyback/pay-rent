import 'dart:math' as math;

/// A point in pixels or in fractions, as the context says.
typedef DrumPoint = ({double x, double y});

/// Width and height the drum strip is cut to, in pixels.
const stripWidth = 320;
const stripHeight = 64;

/// Columns the strip holds, as wide as one drum is tall times this
/// (`2.3 × width / 8` is the height a drum cell has in the strip).
const _cellAspect = 2.3;

/// The register window's four corners, top left, top right, bottom right,
/// bottom left, read from the refiner's eight numbers (`x, y` pairs, as
/// fractions of the crop) and given in pixels of a [width] × [height] crop.
List<DrumPoint> cornersInCrop(
  List<double> eight, {
  required double width,
  required double height,
}) {
  assert(eight.length == 8, 'four corners are eight numbers');
  return [
    for (var i = 0; i < 4; i++)
      (x: eight[i * 2] * width, y: eight[i * 2 + 1] * height),
  ];
}

/// The window's corners grown, along the drums' height, until a drum cell
/// has the shape the reader was trained on: a window cut tight around the
/// digits would stretch them.
List<DrumPoint> stripCorners(List<DrumPoint> corners) {
  assert(corners.length == 4, 'four corners');
  final [tl, tr, br, bl] = corners;
  double distance(DrumPoint a, DrumPoint b) =>
      math.sqrt(math.pow(a.x - b.x, 2) + math.pow(a.y - b.y, 2));
  final width = (distance(tr, tl) + distance(br, bl)) / 2;
  final height = (distance(bl, tl) + distance(br, tr)) / 2;
  if (height <= 0) return corners;
  final e = math.max(0, ((_cellAspect * width / 8) / height - 1) / 2);
  DrumPoint grown(DrumPoint p, DrumPoint other) =>
      (x: p.x + (p.x - other.x) * e, y: p.y + (p.y - other.y) * e);
  return [grown(tl, bl), grown(tr, br), grown(br, tr), grown(bl, tl)];
}

/// Where in the crop the strip's pixel ([column], [row]) comes from: a
/// bilinear patch between the four [corners] (top left, top right, bottom
/// right, bottom left).
DrumPoint stripSource(List<DrumPoint> corners, int column, int row) {
  final u = (column + 0.5) / stripWidth;
  final v = (row + 0.5) / stripHeight;
  final [tl, tr, br, bl] = corners;
  final a = (1 - u) * (1 - v);
  final b = u * (1 - v);
  final c = u * v;
  final d = (1 - u) * v;
  return (
    x: a * tl.x + b * tr.x + c * br.x + d * bl.x,
    y: a * tl.y + b * tr.y + c * br.y + d * bl.y,
  );
}
