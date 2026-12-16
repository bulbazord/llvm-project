public enum StreamDescription {
  case fileDescriptor(CInt)
}

public protocol StreamInterface: ~Copyable {
  init(_: StreamDescription)

  /// Block until the stream is ready to be read from, or until `timeout`
  /// elapses. A `nil` timeout waits indefinitely.
  ///
  /// - Returns: `true` if the stream is ready to be read (this includes
  ///   end-of-file and error conditions, which `read` will report), `false`
  ///   if the timeout elapsed first.
  func wait(timeout: Duration?) throws(StreamError) -> Bool

  /// Read available bytes, appending them to `into` (up to its remaining
  /// capacity).
  ///
  /// - Returns: The number of bytes read. Zero means end-of-file, unless
  ///   `into` had no remaining capacity.
  func read(into: inout OutputSpan<UInt8>) throws(StreamError) -> Int

  /// Write bytes from the front of `from`. On return, `from` has been
  /// advanced past the bytes that were written, which may be fewer than
  /// were provided; callers should loop until `from` is empty.
  func write(from: inout Span<UInt8>) throws(StreamError)
}
