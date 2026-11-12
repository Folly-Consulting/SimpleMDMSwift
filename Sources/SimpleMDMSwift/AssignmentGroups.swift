// Assignment Groups Module

import Foundation

public class AssignmentGroups: Connection {
    let endpoint: String
    
    public enum InstallType: String {
        case managed
        case selfServe = "self_serve"
        case defaultInstalls = "default_installs"
        case managedUpdates = "managed_updates"
    }
    
    public enum DeploymentType: String {
        case standard
        case munki
    }
    
    public override init(apiKey: String, proxyDictionary: [AnyHashable: Any]? = nil) {
        self.endpoint = "https://a.simplemdm.com/api/v1/assignment_groups"
        super.init(apiKey: apiKey, proxyDictionary: proxyDictionary)
    }
    
    
    // MARK: Assignment Group Manipulation
    
    /// list all assignment groups
    public func listAssignmentGroups() async throws -> [AssignmentGroup] {
        try await getResources(endpoint)
    }
    
    /// get single assignment group
    public func getAssignmentGroup(groupId: String) async throws -> AssignmentGroup {
        try await getResource("\(endpoint)/\(groupId)")
    }
    
    /// create static assignment group
    public func createAssignmentGroup(name: String) async throws -> APIResponse {
        try await postData(endpoint, data: ["name": name])
    }
    
    /// update assignment group information
    public func updateAssignmentGroup(groupId: String, name: String? = nil, priority: Int? = nil, autoDeploy: Bool? = nil) async throws -> APIResponse {
        var data: [String: String] = [:]
        
        if let name, !name.isEmpty { data["name"] = name }
        if let priority { data["priority"] = String(priority) }
        if let autoDeploy { data["auto_deploy"] = String(autoDeploy) }
        
        guard !data.isEmpty else {
            throw SimpleMDMError.apiError("Nothing to pass, Name Required, Priority & Auto Deploy optional")
        }
        return try await patchData("\(endpoint)/\(groupId)", data: data)
    }
    
    /// clone assignment group
    public func cloneAssignmentGroup(groupId: String) async throws -> APIResponse {
        try await postData("\(endpoint)/\(groupId)/clone")
    }
    
    /// delete assignment group
    public func deleteAssignmentGroup(groupId: String) async throws -> APIResponse {
        try await deleteData("\(endpoint)/\(groupId)")
    }
    
    // MARK: App manipulation
    
    /// assign app
    public func assignApp(groupId: String, appId: Int, installType: InstallType? = nil, deploymentType: DeploymentType? = nil) async throws -> APIResponse {
        var data: [String: String] = [:]
        
        if let installType { data["install_type"] = installType.rawValue }
        if let deploymentType { data["deployment_type"] = deploymentType.rawValue }
        
        return try await postData("\(endpoint)/\(groupId)/apps/\(appId)", data: data)
    }
    
    /// unassign app
    public func unassignApp(groupId: String, appId: Int) async throws -> APIResponse {
        try await deleteData("\(endpoint)/\(groupId)/apps/\(appId)")
    }
    
    /// push apps
    public func pushApps(groupId: String) async throws -> APIResponse {
        try await postData("\(endpoint)/\(groupId)/update_apps")
    }
    
    /// update apps
    public func updateApps(groupId: String) async throws -> APIResponse {
        try await postData("\(endpoint)/\(groupId)/update_apps")
    }
    
    // MARK: Device Manipulation
    
    /// assign device
    public func assignDevice(groupId: String, deviceId: Int, removeOthers: Bool? = nil) async throws -> APIResponse {
        var data: [String: String] = [:]
        if let removeOthers {
            data["remove_others"] = String(removeOthers)
        }
        return try await postData("\(endpoint)/\(groupId)/devices/\(deviceId)", data: data)
    }
    
    /// unassign device
    public func unassignDevice(groupId: String, deviceId: Int) async throws -> APIResponse {
        try await deleteData("\(endpoint)/\(groupId)/devices/\(deviceId)")
    }
    
    // MARK: Profile Manipulation
    
    /// assign profile
    public func assignProfile(groupId: String, profileId: Int) async throws -> APIResponse {
        try await postData("\(endpoint)/\(groupId)/profiles/\(profileId)")
    }
    
    /// unassign profile
    public func unassignProfile(groupId: String, profileId: Int) async throws -> APIResponse {
        try await deleteData("\(endpoint)/\(groupId)/profiles/\(profileId)")
    }
    
    /// sync profiles, rate limited to once every ~30 seconds
    public func syncProfiles(groupId: String) async throws -> APIResponse {
        try await postData("\(endpoint)/\(groupId)/sync_profiles")
    }
}
