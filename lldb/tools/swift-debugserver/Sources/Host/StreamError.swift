public enum StreamError: Error {
  /// The operation failed with the given `errno` value.
  case failure(CInt)
}
