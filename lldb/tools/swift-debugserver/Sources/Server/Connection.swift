import debugserverHost

public enum Connection: ~Copyable {
  case ready(Stream)

  public init(_ spec: ConnectionSpec) {
    self = switch spec {
    case .fileDescriptor(let fd):
      .ready(Stream(.fileDescriptor(fd)))
    }
  }
}
