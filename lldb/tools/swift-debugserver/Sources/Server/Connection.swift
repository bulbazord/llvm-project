import debugserverHost

public enum Connection: ~Copyable {
  case ready(Stream)

  public init(_ spec: ConnectionSpec) {
    self = switch spec {
    case .fileDescriptor(let fd):
      .ready(Stream(.fileDescriptor(fd)))
    }
  }

  /// Block until there is data to read, or until `timeout` elapses. A `nil`
  /// timeout waits indefinitely.
  ///
  /// - Returns: `true` if the connection is ready to be read from (this
  ///   includes end-of-file and error conditions, which `read` will report),
  ///   `false` if the timeout elapsed first.
  public func wait(timeout: Duration? = nil) throws(ConnectionError) -> Bool {
    switch self {
    case .ready(let stream):
      do throws(StreamError) {
        return try stream.wait(timeout: timeout)
      } catch {
        throw .stream(error)
      }
    }
  }

  /// Read available bytes, appending them to `into` (up to its remaining
  /// capacity).
  ///
  /// - Returns: The number of bytes read. Zero means the remote end closed
  ///   the connection, unless `into` had no remaining capacity.
  public func read(
    into: inout OutputSpan<UInt8>
  ) throws(ConnectionError) -> Int {
    switch self {
    case .ready(let stream):
      do throws(StreamError) {
        return try stream.read(into: &into)
      } catch {
        throw .stream(error)
      }
    }
  }

  /// Write bytes from the front of `from`. On return, `from` has been
  /// advanced past the bytes that were written, which may be fewer than were
  /// provided; callers should loop until `from` is empty.
  public func write(from: inout Span<UInt8>) throws(ConnectionError) {
    switch self {
    case .ready(let stream):
      do throws(StreamError) {
        try stream.write(from: &from)
      } catch {
        throw .stream(error)
      }
    }
  }
}
