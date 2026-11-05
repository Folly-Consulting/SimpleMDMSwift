// Account module

import Foundation


public class Account: Connection {
    let endpoint: String
    
    public override init(apiKey: String, proxyDictionary: [AnyHashable: Any]? = nil) {
        self.endpoint = "https://a.simplemdm.com/api/v1/account"
        super.init(apiKey: apiKey, proxyDictionary: proxyDictionary)
    }
    
    /// returns account deatils as a dictionary
    public func getAccountDetails() async throws -> AccountDetails {
        try await getSingleton(endpoint)
    }
    
    /// set account details, only details you pass are sent
    public func setAccountDetails(name: String? = nil, countryCode: String? = nil) async throws -> APIResponse {
        var data: [String: String] = [:]
        if let name, !name.isEmpty { data["name"] = name }
        if let countryCode, !countryCode.isEmpty { data["apple_store_country_code"] = countryCode }
        return try await patchData(endpoint, data: data)
    }
}

/// Example Usage
/// let details = try await account.getAccountDetails()
/// print(details["attributes"] ?? "")
///
/// let resp = try await account.setAccountDetails(name: "Folly Consulting", countryCode: "CA")
/// print(resp.statusCode)
