import Darwin

public struct StreamDarwin: StreamInterface, ~Copyable {
  public init(_ s: StreamDescription) {
  }

  public func wait(timeout: Duration?) {
  }
  
  public func read(into: inout OutputSpan<UInt8>) {
  }

  public func write(into: inout Span<UInt8>) {
  }
}
