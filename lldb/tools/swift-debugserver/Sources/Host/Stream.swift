public enum StreamDescription {
  case fileDescriptor(CInt)
}

public protocol StreamInterface: ~Copyable {
  init(_: StreamDescription)
  func wait(timeout: Duration?)
  func read(into: inout OutputSpan<UInt8>)
  func write(into: inout Span<UInt8>)
}
