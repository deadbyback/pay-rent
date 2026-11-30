/// A rectangle in image pixels.
class OcrBox {
  const new(this.left, this.top, this.width, this.height);

  final double left;
  final double top;
  final double width;
  final double height;

  double get right => left + width;
  double get bottom => top + height;
  double get centerX => left + width / 2;
  double get centerY => top + height / 2;

  /// The smallest box holding both.
  OcrBox union(OcrBox other) {
    final l = left < other.left ? left : other.left;
    final t = top < other.top ? top : other.top;
    final r = right > other.right ? right : other.right;
    final b = bottom > other.bottom ? bottom : other.bottom;
    return OcrBox(l, t, r - l, b - t);
  }

  /// Whether the two overlap vertically by at least half the smaller one:
  /// they sit on one row.
  bool sameRow(OcrBox other) {
    final overlap =
        (bottom < other.bottom ? bottom : other.bottom) -
        (top > other.top ? top : other.top);
    final smaller = height < other.height ? height : other.height;
    return smaller > 0 && overlap >= smaller / 2;
  }

  @override
  String toString() => 'OcrBox($left, $top, $width, $height)';
}

/// A word the text recognizer found.
class OcrElement {
  const new(this.text, this.box);

  final String text;
  final OcrBox box;
}

/// A line of text the recognizer found, made of [elements].
class OcrLine {
  const new(this.text, this.box, {this.elements = const []});

  final String text;
  final OcrBox box;
  final List<OcrElement> elements;
}

/// What the recognizer saw in one picture.
class OcrResult {
  const new({required this.lines, required this.width, required this.height});

  final List<OcrLine> lines;

  /// Size of the recognized picture, for judging position and size.
  final double width;
  final double height;
}
