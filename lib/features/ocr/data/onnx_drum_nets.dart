import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pay_rent/features/ocr/data/drum_pipeline.dart';
import 'package:pay_rent/features/ocr/domain/drum_geometry.dart';
import 'package:pay_rent/features/ocr/domain/drum_reading.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'onnx_drum_nets.g.dart';

/// Folder (in the app's external files) and files the drum model is
/// looked for in. The model is an experiment: it is not in the build, and
/// without these files the app doesn't use it. Put them there with
/// `adb push` to `Android/data/app.payrent/files/drum-models/`.
const drumModelFolder = 'drum-models';
const drumRefinerFile = 'refiner.onnx';
const drumReaderFile = 'reader.onnx';

/// The drum model's two networks, run by ONNX Runtime.
class OnnxDrumNets implements DrumNets {
  new _(this._refiner, this._reader);

  final OrtSession _refiner;
  final OrtSession _reader;

  /// Opens the model in [dir], null when its files aren't there.
  static Future<OnnxDrumNets?> open(Directory dir) async {
    final refiner = File(p.join(dir.path, drumRefinerFile));
    final reader = File(p.join(dir.path, drumReaderFile));
    if (!refiner.existsSync() || !reader.existsSync()) return null;
    final onnx = OnnxRuntime();
    final refinerSession = await onnx.createSession(refiner.path);
    try {
      return OnnxDrumNets._(
        refinerSession,
        await onnx.createSession(reader.path),
      );
    } on Object {
      await refinerSession.close();
      rethrow;
    }
  }

  @override
  Future<List<double>> refine(Float32List crop) async {
    final flat = await _run(_refiner, crop, [
      1,
      refinerHeight,
      refinerWidth,
      3,
    ]);
    if (flat.length != 8) {
      throw StateError('The refiner gave ${flat.length} numbers, not 8');
    }
    return flat;
  }

  @override
  Future<List<List<double>>> read(Float32List strip) async {
    final flat = await _run(_reader, strip, [1, stripHeight, stripWidth, 3]);
    if (flat.length != drumCount * 10) {
      throw StateError('The reader gave ${flat.length} numbers, not 80');
    }
    return [
      for (var drum = 0; drum < drumCount; drum++)
        flat.sublist(drum * 10, drum * 10 + 10),
    ];
  }

  Future<List<double>> _run(
    OrtSession session,
    Float32List input,
    List<int> shape,
  ) async {
    final tensor = await OrtValue.fromList(input, shape);
    Map<String, OrtValue>? outputs;
    try {
      outputs = await session.run({session.inputNames.first: tensor});
      final first = outputs.values.first;
      return [
        for (final v in await first.asFlattenedList()) (v as num).toDouble(),
      ];
    } finally {
      await tensor.dispose();
      for (final output in outputs?.values ?? const <OrtValue>[]) {
        await output.dispose();
      }
    }
  }

  Future<void> close() async {
    await _refiner.close();
    await _reader.close();
  }
}

/// The drum model's pipeline, null when the model isn't on the phone (or
/// can't be opened).
@Riverpod(keepAlive: true)
Future<DrumPipeline?> drumPipeline(Ref ref) async {
  try {
    final files = await getExternalStorageDirectory();
    if (files == null) return null;
    final nets = await OnnxDrumNets.open(
      Directory(p.join(files.path, drumModelFolder)),
    );
    if (nets == null) return null;
    ref.onDispose(nets.close);
    return DrumPipeline(nets);
  } on Object {
    return null;
  }
}
