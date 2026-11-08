// Custom Configuration Profiles Module

import Foundation

public class CustomConfigurationProfiles: Connection {
    let endpoint: String
    
   public override init(apiKey: String, proxyDictionary: [AnyHashable: Any]? = nil) {
        self.endpoint = "https://a.simplemdm.com/api/v1/custom_configuration_profiles"
        super.init(apiKey: apiKey, proxyDictionary: proxyDictionary)
    }
    
    /// list all
    public func listProfiles() async throws -> [Profile] {
        try await getResources(endpoint)
    }
    
    /// create profile
    public func createProfile(name: String, mobileconfig: URL, attributeSupport: Bool? = nil) async throws -> APIResponse {
        var data: [String: String] = ["name": name]
        var files: [UploadFile] = []
        
        if let attributeSupport { data["attribute_support"] = String(attributeSupport) }
        
        files.append(try makeUpload(from: mobileconfig, fieldName: "mobileconfig", mimeType: "application/x-apple-aspen-config"))
        
        return try await postData(endpoint, data: data, files: files)
    }
    
    /// update profile
    public func updateProfile(profileId: String, name: String? = nil, mobileconfig: URL? = nil) async throws -> APIResponse {
        var data: [String: String] = [:]
        var files: [UploadFile] = []
        
        if let name, !name.isEmpty { data["name"] = name }
        if let mobileconfig { files.append(try makeUpload(from: mobileconfig, fieldName: "mobileconfig", mimeType: "application/x-apple-aspen-config")) }
        
        guard !data.isEmpty || !files.isEmpty else {
            throw SimpleMDMError.apiError("Nothing to update: pass a mobileconfig file, a name, or both")
        }
        return try await patchData("\(endpoint)/\(profileId)", data: data, files: files)
    }
    
    /// delete profile
    public func deleteProfile(profileId: String) async throws -> APIResponse {
        try await deleteData("\(endpoint)/\(profileId)")
    }
    
    /// assign to device
    public func assignProfileToDevice(profileId: String, deviceId: String) async throws -> APIResponse {
        try await postData("\(endpoint)/\(profileId)/devices/\(deviceId)")
    }
    
    /// unassign from device
    public func unassignProfileFromDevice(profileId: String, deviceId: String) async throws -> APIResponse {
        try await deleteData("\(endpoint)/\(profileId)/devices/\(deviceId)")
    }
}
