import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/features/ocr/data/sample_uploader.dart';

/// Sends recognition samples left from earlier runs, a little after the
/// app starts so as not to slow the first screens.
class SampleUploadStarter extends ConsumerStatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<SampleUploadStarter> createState() =>
      _SampleUploadStarterState();
}

class _SampleUploadStarterState extends ConsumerState<SampleUploadStarter> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 10), () {
      if (mounted) ref.read(sampleUploaderProvider).start();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
