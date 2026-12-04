public struct GDBServer {
  let server: Server

  init(_ connection: Connection) {
    server = Server(connection)
  }
}
