// DEP Servers Module

import Foundation

public class DEPServers: Connection {
    let endpoint: String
    
    public override init(apiKey: String, proxyDictionary: [AnyHashable: Any]? = nil) {
        self.endpoint = "https://a.simplemdm.com/api/v1/dep_servers"
        super.init(apiKey: apiKey, proxyDictionary: proxyDictionary)
    }
    
    /// list all DEP servers
    public func listDEPServers() async throws -> [DEPServer] {
        try await getResources(endpoint)
    }
    
    /// retrieve one
    public func getDEPServer(serverId: String) async throws -> DEPServer {
        try await getResource("\(endpoint)/\(serverId)")
    }
    
    /// sync with Apple
    public func syncDEPServer(serverId: String) async throws -> APIResponse {
        try await postData("\(endpoint)/dep_devices")
    }
    
    /// list DEP devices
    public func listDEPDevices(serverId: String) async throws -> [DEPDevice] {
        try await getResources("\(endpoint)/dep_devices")
    }
    
    /// get one DEP device
    public func getDEPDevice(serverId: String, deviceId: String) async throws -> DEPDevice {
        try await getResource("\(endpoint)/dep_devices/\(deviceId)")
    }
}
