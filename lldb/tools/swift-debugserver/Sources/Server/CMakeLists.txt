add_lldb_library(debugserverServer
  Connection.swift
  ConnectionError.swift
  ConnectionSpec.swift
  GDBServer.swift
  Server.swift

  LINK_LIBS
    debugserverHost
)
