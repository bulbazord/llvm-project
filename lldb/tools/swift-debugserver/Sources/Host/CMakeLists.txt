set(host_sources
  Host.swift
  SessionIsolationError.swift
  Stream.swift
  StreamError.swift
)

if(APPLE)
  list(APPEND host_sources
    Darwin/HostDarwin.swift
    Darwin/StreamDarwin.swift)
endif()

add_lldb_library(debugserverHost
  ${host_sources}
)
