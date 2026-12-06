/// A rectangle in image pixels.
class OcrBox {
  const new(this.left, this.top, this.width, this.height);

  factory fromJson(List<Object?> json) => OcrBox(
    (json[0]! as num).toDouble(),
    (json[1]! as num).toDouble(),
    (json[2]! as num).toDouble(),
    (json[3]! as num).toDouble(),
  );

  final double left;
  final double top;
  final double width;
  final double height;

  List<double> toJson() => [
    for (final v in [left, top, width, height]) v.roundToDouble(),
  ];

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

/// One character the recognizer found, with how much of its box is red.
class OcrSymbol {
  const new(this.text, this.box, {this.redness});

  factory fromJson(Map<String, Object?> json) => OcrSymbol(
    json['t']! as String,
    OcrBox.fromJson(json['b']! as List<Object?>),
    redness: (json['r'] as num?)?.toDouble(),
  );

  final String text;
  final OcrBox box;

  /// Share (0–1) of the box's pixels that are clearly red: fraction drums
  /// are red, or white on red. `null` when not measured.
  final double? redness;

  OcrSymbol withRedness(double value) => OcrSymbol(text, box, redness: value);

  Map<String, Object?> toJson() => {
    't': text,
    'b': box.toJson(),
    if (redness case final r?) 'r': double.parse(r.toStringAsFixed(3)),
  };
}

/// A word the text recognizer found.
class OcrElement {
  const new(this.text, this.box, {this.symbols = const []});

  factory fromJson(Map<String, Object?> json) => OcrElement(
    json['t']! as String,
    OcrBox.fromJson(json['b']! as List<Object?>),
    symbols: [
      for (final s in (json['s'] as List<Object?>?) ?? const [])
        OcrSymbol.fromJson(s! as Map<String, Object?>),
    ],
  );

  final String text;
  final OcrBox box;

  /// Its characters, when the recognizer reports them.
  final List<OcrSymbol> symbols;

  Map<String, Object?> toJson() => {
    't': text,
    'b': box.toJson(),
    if (symbols.isNotEmpty) 's': [for (final s in symbols) s.toJson()],
  };
}

/// A line of text the recognizer found, made of [elements].
class OcrLine {
  const new(this.text, this.box, {this.elements = const []});

  factory fromJson(Map<String, Object?> json) => OcrLine(
    json['t']! as String,
    OcrBox.fromJson(json['b']! as List<Object?>),
    elements: [
      for (final e in (json['e'] as List<Object?>?) ?? const [])
        OcrElement.fromJson(e! as Map<String, Object?>),
    ],
  );

  final String text;
  final OcrBox box;
  final List<OcrElement> elements;

  Map<String, Object?> toJson() => {
    't': text,
    'b': box.toJson(),
    'e': [for (final e in elements) e.toJson()],
  };
}

/// What the recognizer saw in one picture.
class OcrResult {
  const new({
    required this.lines,
    required this.width,
    required this.height,
    this.variant = '',
  });

  factory fromJson(Map<String, Object?> json) => OcrResult(
    width: (json['w']! as num).toDouble(),
    height: (json['h']! as num).toDouble(),
    variant: (json['v'] as String?) ?? '',
    lines: [
      for (final l in json['l']! as List<Object?>)
        OcrLine.fromJson(l! as Map<String, Object?>),
    ],
  );

  final List<OcrLine> lines;

  /// Size of the recognized picture, for judging position and size.
  final double width;
  final double height;

  /// How the picture was prepared when the bench compares preparations
  /// (see `PrepVariant`); empty for the app's own.
  final String variant;

  /// Compact JSON, for recording real recognizer output as test data.
  Map<String, Object?> toJson() => {
    'w': width,
    'h': height,
    if (variant.isNotEmpty) 'v': variant,
    'l': [for (final l in lines) l.toJson()],
  };
}
