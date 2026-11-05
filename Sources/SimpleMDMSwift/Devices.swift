// Devices Module

import Foundation

public class Devices: Connection {
    let endpoint: String
    
    public enum OSUpdateMode: String {
        case smartUpdate = "smart_update"
        case downloadOnly = "download_only"
        case notifyOnly = "notify_only"
        case installAsap = "install_asap"
        case forceUpdate = "force_update"
    }
    
    public enum VersionType: String {
        case latestMajor = "latest_major_version"
        case latestMinor = "latest_minor_version"
    }
    
    
    public override init(apiKey: String, proxyDictionary: [AnyHashable: Any]? = nil) {
        self.endpoint = "https://a.simplemdm.com/api/v1/devices"
        super.init(apiKey: apiKey, proxyDictionary: proxyDictionary)
    }
    
    /// list all devices
    public func listDevices(search: String? = nil) async throws -> [Device] {
        var params: [String: String] = [:]
        if let search, !search.isEmpty { params["search"] = search }
        return try await getResources(endpoint, params: params)
    }
    
    /// get single device
    public func getDevice(deviceId: String) async throws -> Device {
        try await getResource("\(endpoint)/\(deviceId)")
    }
    
    /// update device
    public func updateDevice(deviceId: String, name: String? = nil, deviceName: String? = nil) async throws -> APIResponse {
        var data: [String: String] = [:]
        
        if let name, !name.isEmpty { data["name"] = name }
        if let deviceName, !deviceName.isEmpty { data["device_name"] = deviceName }
        
        guard !data.isEmpty else {
            throw SimpleMDMError.apiError("Nothing to update: pass a name, device name, or both")
        }
        return try await patchData("\(endpoint)/\(deviceId)", data: data)
    }
    
    /// list installed apps
    public func listInstalledApps(deviceId: String) async throws -> [InstalledApp] {
        try await getResources("\(endpoint)/\(deviceId)/installed_apps")
    }
    
    /// list installed profiles
    public func listDeviceProfiles(deviceId: String) async throws -> [InstalledProfile] {
        try await getResources("\(endpoint)/\(deviceId)/profiles")
    }
    
    /// push assigned apps
    public func pushAssignedApps(deviceId: String) async throws -> APIResponse {
        try await postData("\(endpoint)/\(deviceId)/push_apps")
    }
    
    /// refresh device information
    public func refreshInformation(deviceId: String) async throws -> APIResponse {
        try await postData("\(endpoint)/\(deviceId)/refresh")
    }
    
    /// restart device
    public func restartDevice(deviceId: String, notifyUser: Bool? = nil) async throws -> APIResponse {
        var data: [String: String] = [:]
        
        if let notifyUser { data["notify_user"] = String(notifyUser) }
        
        return try await postData("\(endpoint)/\(deviceId)/restart", data: data)
    }
    
    /// shutdown device
    public func shutdownDevice(deviceId: String) async throws -> APIResponse {
        try await postData("\(endpoint)/\(deviceId)/shutdown")
    }
    
    /// lock device
    public func lockDevice(deviceId: String, message: String? = nil, phoneNumber: String? = nil, pin: String? = nil) async throws -> APIResponse {
        var data: [String: String] = [:]
        
        if let message, !message.isEmpty { data["message"] = message }
        if let phoneNumber, !phoneNumber.isEmpty { data["phone_number"] = phoneNumber }
        if let pin, !pin.isEmpty { data["pin"] = pin }
        
        return try await postData("\(endpoint)/\(deviceId)/lock", data: data)
    }
    
    /// erase device
    public func eraseDevice(deviceId: String, clearCustomAttributes: Bool? = nil, disableActivationLock: Bool? = nil, returnToService: Bool? = nil, unassignDirectProfiles: Bool? = nil) async throws -> APIResponse {
        var data: [String: String] = [:]
        
        if let clearCustomAttributes { data["clear_custom_attributes"] = String(clearCustomAttributes) }
        if let disableActivationLock { data["disable_activation_lock"] = String(disableActivationLock) }
        if let returnToService { data["return_to_service"] = String(returnToService) }
        if let unassignDirectProfiles { data["unassign_direct_profiles"] = String(unassignDirectProfiles) }
        
        return try await postData("\(endpoint)/\(deviceId)/wipe", data: data)
    }
    
    /// update OS
    public func updateOS(deviceId: String, osUpdateMode: OSUpdateMode? = nil, versionType: VersionType? = nil) async throws -> APIResponse {
        var data: [String: String] = [:]
        
        if let osUpdateMode { data["os_update_mode"] = osUpdateMode.rawValue }
        if let versionType { data["version_type"] = versionType.rawValue }
        
        return try await postData("\(endpoint)/\(deviceId)/update_os", data: data)
    }
    
    /// list custom attributes
    public func listCustomAttributes(deviceId: String) async throws -> [DeviceCustomAttribute] {
        try await getResources("\(endpoint)/\(deviceId)/custom_attribute_values")
    }
    
    /// disable activation lock
    public func disableActivationLock(deviceId: String) async throws -> APIResponse {
        try await postData("\(endpoint)/\(deviceId)/disable_activation_lock")
    }
    
    /// unenroll device
    public func unenrollDevice(deviceId: String, unassignDirectProfiles: Bool? = nil) async throws -> APIResponse {
        var data: [String: String] = [:]
        
        if let unassignDirectProfiles { data["unassign_direct_profiles"] = String(unassignDirectProfiles) }
        
        return try await postData("\(endpoint)/\(deviceId)/unenroll", data: data)
    }
    
    /// delete device
    public func deleteDevice(deviceId: String) async throws -> APIResponse {
        try await deleteData("\(endpoint)/\(deviceId)")
    }
}
