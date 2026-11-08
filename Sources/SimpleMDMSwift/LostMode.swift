// Lost Mode Module
// Lost mode only functions on compatable devices

import Foundation

public class LostMode: Connection {
    let endpoint: String
    
    public override init(apiKey: String, proxyDictionary: [AnyHashable: Any]? = nil) {
        self.endpoint = "https://a.simplemdm.com/api/v1/devices"
        super.init(apiKey: apiKey, proxyDictionary: proxyDictionary)
    }
    
    /// enable lost mode
    public func enableLostMode(deviceId: String, message: String? = nil, phoneNumber: String? = nil, footnote: String? = nil) async throws -> APIResponse {
        var data: [String: String] = [:]
        
        if let message, !message.isEmpty { data["message"] = message }
        if let phoneNumber, !phoneNumber.isEmpty { data["phone_number"] = phoneNumber }
        if let footnote, !footnote.isEmpty { data["footnote"] = footnote }
        
        return try await postData("\(endpoint)/\(deviceId)/lost_mode", data: data)
    }
    
    /// disable lost mode
    public func disableLostMode(deviceId: String) async throws -> APIResponse {
        try await deleteData("\(endpoint)/\(deviceId)/lost_mode")
    }
    
    /// play a sound
    public func playSound(deviceId: String) async throws -> APIResponse {
        try await postData("\(endpoint)/\(deviceId)/lost_mode/play_sound")
    }
    
    /// update location
    public func updateLocation(deviceId: String) async throws -> APIResponse {
        try await postData("\(endpoint)/\(deviceId)/lost_mode/update_location")
    }
}
