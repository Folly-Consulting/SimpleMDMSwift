// Apps Module

import Foundation

public class Apps: Connection {
    let endpoint: String
    
    public enum AppSource {
        case appStore(id: String)
        case bundle(id: String)
        case binary(fileURL: URL)
    }
    
    public override init(apiKey: String, proxyDictionary: [AnyHashable: Any]? = nil) {
        self.endpoint = "https://a.simplemdm.com/api/v1/apps"
        super.init(apiKey: apiKey, proxyDictionary: proxyDictionary)
    }
    
    /// list all apps
    public func listApps() async throws -> [App] {
        try await getResources(endpoint)
    }
    
    /// get a single app
    public func getApp(appId: Int) async throws -> App {
        try await getResource("\(endpoint)/\(appId)")
    }
    
    /// upload an app
    public func createApp(source: AppSource, name: String? = nil, progress: UploadProgress? = nil) async throws -> APIResponse {
        var data: [String: String] = [:]
        var files: [UploadFile] = []
        
        switch source {
        case .appStore(let id):
            data["app_store_id"] = id
        case .bundle(let id):
            data["bundle_id"] = id
        case .binary(let url):
            files.append(try makeUpload(from: url))
        }
        if let name, !name.isEmpty { data["name"] = name }
        return try await postData(endpoint, data: data, files: files, progress: progress)
    }
    
    /// update an app's information
    public func updateApp(appId: Int, binary: URL? = nil, name: String? = nil, progress: UploadProgress? = nil) async throws -> APIResponse {
        var data: [String: String] = [:]
        var files: [UploadFile] = []
        
        if let name, !name.isEmpty { data["name"] = name }
        
        if let url = binary {
            files.append(try makeUpload(from: url))
        }
        
        guard !data.isEmpty || !files.isEmpty else {
            throw SimpleMDMError.apiError("Nothing to update: pass a binary, a name, or both")
        }
        
        return try await patchData("\(endpoint)/\(appId)", data: data, files: files, progress: progress)
    }
    
    /// delete an app
    public func deleteApp(appId: Int) async throws -> APIResponse {
        try await deleteData("\(endpoint)/\(appId)")
    }
    
}
