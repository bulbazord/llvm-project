import Darwin

public struct StreamDarwin: StreamInterface, ~Copyable {
  // The stream does not take ownership of the file descriptor; whoever
  // provided it (which may be stdin/stdout) is responsible for closing it.
  private let fd: CInt

  public init(_ s: StreamDescription) {
    switch s {
    case .fileDescriptor(let fd):
      self.fd = fd
    }

    // Writing to a disconnected socket should fail with EPIPE rather than
    // kill the process with SIGPIPE. This is best-effort: it fails with
    // ENOTSOCK if the descriptor is not a socket, which is fine.
    var on: CInt = 1
    _ = setsockopt(fd, SOL_SOCKET, SO_NOSIGPIPE, &on,
                   socklen_t(MemoryLayout<CInt>.size))
  }

  public func wait(timeout: Duration?) throws(StreamError) -> Bool {
    let deadline = timeout.map { ContinuousClock.now + $0 }

    while true {
      var pfd = pollfd(fd: fd, events: Int16(POLLIN), revents: 0)

      let ms: CInt
      if let deadline {
        let remaining = ContinuousClock.now.duration(to: deadline)
        if remaining <= .zero {
          ms = 0
        } else {
          // Round up so we never spin with a sub-millisecond remainder.
          let (seconds, attoseconds) = remaining.components
          let total = seconds * 1_000 + (attoseconds + 999_999_999_999_999) / 1_000_000_000_000_000
          ms = CInt(clamping: total)
        }
      } else {
        ms = -1
      }

      let result = poll(&pfd, 1, ms)
      if result > 0 {
        // POLLHUP/POLLERR/POLLNVAL also count as "ready": read() will
        // surface EOF or the error.
        return true
      }
      if result == 0 {
        // poll() may return early for clamped timeouts; only report a
        // timeout once the deadline has actually passed.
        if let deadline, ContinuousClock.now < deadline { continue }
        return false
      }
      if errno != EINTR {
        throw .failure(errno)
      }
    }
  }

  public func read(into: inout OutputSpan<UInt8>) throws(StreamError) -> Int {
    let fd = self.fd
    return try into.withUnsafeMutableBufferPointer {
      (buffer, initialized) throws(StreamError) -> Int in
      let remaining = buffer.count - initialized
      guard remaining > 0, let base = buffer.baseAddress else { return 0 }

      while true {
        let n = Darwin.read(fd, base + initialized, remaining)
        if n >= 0 {
          initialized += n
          return n
        }
        if errno != EINTR {
          throw .failure(errno)
        }
      }
    }
  }

  public func write(from: inout Span<UInt8>) throws(StreamError) {
    guard !from.isEmpty else { return }

    let fd = self.fd
    let written = try from.withUnsafeBufferPointer {
      (buffer) throws(StreamError) -> Int in
      while true {
        let n = Darwin.write(fd, buffer.baseAddress, buffer.count)
        if n >= 0 {
          return n
        }
        if errno != EINTR {
          throw .failure(errno)
        }
      }
    }
    from = from.extracting(droppingFirst: written)
  }
}
