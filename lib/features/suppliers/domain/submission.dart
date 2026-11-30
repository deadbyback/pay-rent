import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pay_rent/features/suppliers/domain/supplier.dart';

part 'submission.freezed.dart';

/// A reading the user sent to the meter's supplier, with optional proof.
@freezed
abstract class Submission with _$Submission {
  const factory({
    required String id,
    required String meterId,
    required String readingId,
    required DateTime submittedAt,
    ChannelKind? channel,

    /// Request number or the bot's reply.
    String? confirmation,

    /// Screenshot of the reply.
    String? photoId,
  }) = _Submission;
}

/// Fields needed to record a [Submission]; the repository assigns the id.
@freezed
abstract class SubmissionDraft with _$SubmissionDraft {
  const factory({
    required String meterId,
    required String readingId,
    required DateTime submittedAt,
    ChannelKind? channel,
    String? confirmation,
    String? photoId,
  }) = _SubmissionDraft;
}
