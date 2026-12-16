import debugserverHost

public enum ConnectionError: Error {
  /// The underlying stream reported an error.
  case stream(StreamError)
}
