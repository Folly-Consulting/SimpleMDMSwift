// Custom Attributes Module

import Foundation

public class CustomAttributes: Connection {
    let endpoint: String
    
    public override init(apiKey: String, proxyDictionary: [AnyHashable: Any]? = nil) {
        self.endpoint = "https://a.simplemdm.com/api/v1/custom_attributes"
        super.init(apiKey: apiKey, proxyDictionary: proxyDictionary)
    }
    
    /// get all custom attributes
    public func listCustomAttributes() async throws -> [CustomAttribute] {
        try await getResources(endpoint)
    }
    
    /// create custom attribute
    public func createCustomAttribute(name: String) async throws -> APIResponse {
        try await postData(endpoint, data: ["name": name])
    }
    
    /// delete custom attribute
    public func deleteCustomAttribute(attributeId: String) async throws -> APIResponse {
        try await deleteData("\(endpoint)/\(attributeId)")
    }
}
