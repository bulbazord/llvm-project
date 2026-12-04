public struct GDBServer: ~Copyable {
  let server: Server

  public init(_ connection: consuming Connection) {
    server = Server(connection: connection)
  }
}
