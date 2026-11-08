// Logs Module

import Foundation

public class Logs: Connection {
    let endpoint: String
    
    public override init(apiKey: String, proxyDictionary: [AnyHashable: Any]? = nil) {
        self.endpoint = "https://a.simplemdm.com/api/v1/logs"
        super.init(apiKey: apiKey, proxyDictionary: proxyDictionary)
    }
    /// list logs
    public func listLogs(maxItems: Int? = nil) async throws -> [Log] {
        return try await getResources(endpoint, maxItems: maxItems)
    }
    
    /// get one log
    public func getLog(logId: String) async throws -> Log {
        try await getResource("\(endpoint)/\(logId)")
    }
    
}

/// example usage:
/// let logs = try await Logs(apiKey: "YOUR_KEY").listLogs()
/// print(logs.count)              /// how many entries
/// print(logs.first?["id"] ?? "") /// ID of the first one

