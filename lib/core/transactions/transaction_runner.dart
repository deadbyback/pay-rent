/// Runs a unit of work atomically: either every write inside [run] is
/// saved, or none is.
///
/// Domain use cases depend on this interface, so they stay free of the
/// database library.
abstract interface class TransactionRunner {
  Future<T> run<T>(Future<T> Function() action);
}
