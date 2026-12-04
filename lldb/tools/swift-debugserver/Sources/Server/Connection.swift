enum Connection {
  case ready(Stream)

  init(_ spec: ConnectionSpec) {
    self = switch spec {
    case fileDescriptor(let fd):
      .ready(Stream(.fileDescriptor(fd)))
    }
  }
}
