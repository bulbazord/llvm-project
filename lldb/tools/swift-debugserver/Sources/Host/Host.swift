#if os(anyAppleOS)
public typealias Host = HostDarwin
public typealias Stream = StreamDarwin
#else
#error("Unsupported host")
#endif

public protocol HostInterface {
  static func isolateSession() throws(SessionIsolationError)
}
