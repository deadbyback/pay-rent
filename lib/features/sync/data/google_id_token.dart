import 'package:google_sign_in/google_sign_in.dart';
import 'package:pay_rent/features/sync/data/payrent_api.dart';

/// Asks the user to pick a Google account and returns an ID token the
/// server can check.
abstract interface class GoogleIdTokenSource {
  /// Whether this build knows the server's OAuth client ID.
  bool get available;

  /// The token, or null when the user closed the picker.
  Future<String?> idToken();
}

/// Android's account picker (Credential Manager) through `google_sign_in`.
///
/// The ID token is made for the server's *web* client ID, which comes
/// from `--dart-define=GOOGLE_SERVER_CLIENT_ID=...`; the app itself is
/// recognised by its package name and signing certificate, registered as
/// an Android client in the same Google Cloud project.
class GoogleSignInSource implements GoogleIdTokenSource {
  new();

  var _initialized = false;

  @override
  bool get available => PayRentApi.googleServerClientId.isNotEmpty;

  @override
  Future<String?> idToken() async {
    final google = GoogleSignIn.instance;
    if (!_initialized) {
      await google.initialize(serverClientId: PayRentApi.googleServerClientId);
      _initialized = true;
    }
    try {
      final account = await google.authenticate();
      return account.authentication.idToken;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }
}
