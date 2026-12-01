/// Base API connections

import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Errors

public enum SimpleMDMError: Error, LocalizedError {
    case apiError(String)
    case invalidURL(String)
    case invalidResponse
    
    public var errorDescription: String? {
        switch self {
        case .apiError(let message): return message
        case .invalidURL(let url): return "Invalid URL: \(url)"
        case .invalidResponse: return "Invalid response"
        }
    }
}

/// Supporting Types

struct UploadFile {
    public let fieldName: String
    public let fileName: String
    public let mimeType: String
    public let data: Data
}

public typealias UploadProgress = @Sendable (_ fractionCompleted: Double) -> Void

final class UploadProgressDelegate: NSObject, URLSessionTaskDelegate, Sendable {
    let onProgress: UploadProgress
    
    init(_ onProgress: @escaping UploadProgress) {
        self.onProgress = onProgress
    }
    
    func urlSession(_ session: URLSession, task: URLSessionTask,
                    didSendBodyData bytesSent: Int64, totalBytesSent: Int64, totalBytesExpectedToSend: Int64) {
        guard totalBytesExpectedToSend > 0 else {return }
        onProgress(Double(totalBytesSent) / Double(totalBytesExpectedToSend))
    }
}


public struct APIResponse {
    public let statusCode: Int
    public let data: Data
    public let headers: [AnyHashable: Any]
    
    public var isSuccess: Bool {
        (200...207).contains(statusCode) }
    
    public func json() throws -> Any {
        try JSONSerialization.jsonObject(with: data)
    }
}

struct ListResponse<ID: Decodable & Sendable & CustomStringConvertible, Attributes: Decodable & Sendable, Relationships: Decodable & Sendable>: Decodable {
        let data: [Resource<ID, Attributes, Relationships>]
        let hasMore: Bool?
    }

struct SingleResponse<ID: Decodable & Sendable & CustomStringConvertible, Attributes: Decodable & Sendable, Relationships: Decodable & Sendable>: Decodable {
    let data: Resource<ID, Attributes, Relationships>
}

struct DataResponse<Payload: Decodable>: Decodable {
    let data: Payload
}

/// Connection

/// Create connection with API key.

public class Connection {
    let apiKey: String
    let session: URLSession
    
    //Parameters:
    //- apiKey: SimpleMDM API Key
    
    init(apiKey: String, proxyDictionary: [AnyHashable: Any]? = nil) {
        self.apiKey = apiKey
        if let proxyDictionary {
            let config = URLSessionConfiguration.default
            config.connectionProxyDictionary = proxyDictionary
            self.session = URLSession(configuration: config)
        } else {
            self.session = .shared
        }
    }
    
    deinit {
        if session !== URLSession.shared {
            session.finishTasksAndInvalidate()
        }
    }
    
    /// Base API URL
    
    func url(_ path: String) -> String {
        "https://a.simplemdm.com/api/v1" + path
    }
    
    /// Basic Auth, API key as username, empty password
    
    private var authorizationHeader: String {
        let token = Data("\(apiKey):".utf8).base64EncodedString()
        return "Basic \(token)"
    }
    
    /// Get Plumbing
    private func performGet(_ url: URL) async throws -> Data {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(authorizationHeader, forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw SimpleMDMError.invalidResponse
        }
        guard (200...207).contains(http.statusCode) else {
            throw SimpleMDMError.apiError("API returned status code \(http.statusCode)")
        }
        return data
    }
    
    /// JSON Decoder
    private func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }
    
    /// Get (typed)
    ///
    /// Fetches every page of a list endpoint and decodes each item as 'Resource<Attributes>'
    ///
    
    func getResources<ID: Decodable & Sendable & CustomStringConvertible, Attributes: Decodable & Sendable, Relationships: Decodable & Sendable>(
        _ url: String,
        params: [String: String]? = nil,
        maxItems: Int? = nil
    ) async throws -> [Resource<ID, Attributes, Relationships>] {
        let decoder = makeDecoder()
        var results: [Resource<ID, Attributes, Relationships>] = []
        var startingAfter: String? = nil
        var hasMore = true
        
        while hasMore {
            guard var components = URLComponents(string: url) else {
                throw SimpleMDMError.invalidURL(url)
            }
            var queryItems = [
                URLQueryItem(name: "limit", value: "100"),
                URLQueryItem(name: "starting_after", value: startingAfter)
            ]
            if let params {
                queryItems += params.map { URLQueryItem(name: $0.key, value: $0.value)}
            }
            components.queryItems = queryItems
            
            guard let requestURL = components.url else {
                throw SimpleMDMError.invalidURL(url)
            }
            
            let data = try await performGet(requestURL)
            let page = try decoder.decode(ListResponse<ID, Attributes,Relationships>.self, from: data)
            
            results.append(contentsOf: page.data)
            if let maxItems, results.count >= maxItems {
                return Array(results.prefix(maxItems))
            }
            hasMore = page.hasMore ?? false
            
            if hasMore {
                guard let last =  page.data.last else { break }
                startingAfter = last.id.description
            }
        }
        return results
        
    }
    
    private func getPayload<Payload: Decodable>(_ url: String) async throws -> Payload {
        guard let requestURL = URL(string: url) else {
            throw SimpleMDMError.invalidURL(url)
        }
        let data = try await performGet(requestURL)
        return try makeDecoder().decode(DataResponse<Payload>.self, from: data).data
    }
    
    func getResource<ID: Decodable & Sendable & CustomStringConvertible, Attributes: Decodable & Sendable, Relationships: Decodable & Sendable>(_ url: String) async throws -> Resource<ID, Attributes, Relationships> {
        try await getPayload(url)
    }
    
    func getSingleton<Attributes: Decodable & Sendable>(_ url: String) async throws -> Singleton<Attributes> {
        try await getPayload(url)
    }

    
    /// PATCH / POST / PUT / DELETE
    
    /// PATCH
    
    func patchData(_ url: String, data: [String: String] = [:], files: [UploadFile]? = nil, progress: UploadProgress? = nil) async throws -> APIResponse {
        try await send(method: "PATCH", url: url, data: data, files: files, progress: progress)
    }
    
    /// POST
    
    func postData(_ url: String, data: [String: String] = [:], files: [UploadFile]? = nil, progress: UploadProgress? = nil) async throws -> APIResponse {
        try await send(method: "POST", url: url, data: data, files: files, progress: progress)
    }
    
    /// PUT
    
    func putData(_ url: String, data: [String: String] = [:], files: [UploadFile]? = nil, progress: UploadProgress? = nil) async throws -> APIResponse {
        try await send(method: "PUT", url: url, data: data, files: files, progress: progress)
    }
    
    /// DELETE
    
    func deleteData(_ url: String) async throws -> APIResponse {
        try await send(method: "DELETE", url: url, data: nil, files: nil)
    }
    
    /// Upload Helper
    
    func makeUpload(from url: URL, fieldName: String = "binary", mimeType: String = "application/octet-stream") throws -> UploadFile {
        let fileData = try Data(contentsOf: url)
        let upload = UploadFile(
            fieldName: fieldName,
            fileName: url.lastPathComponent,
            mimeType: mimeType,
            data: fileData)
        return upload
    }
    
    
    /// Request plumbing
    
    
    
    private func send(method: String,
                      url: String,
                      data: [String: String]?,
                      files: [UploadFile]?,
                      progress: UploadProgress? = nil) async throws -> APIResponse {
        guard let requestURL = URL(string: url) else {
            throw SimpleMDMError.invalidURL(url)
        }
        
        var request = URLRequest(url: requestURL)
        request.httpMethod = method
        request.setValue(authorizationHeader, forHTTPHeaderField: "Authorization")
        
        var bodyData: Data? = nil
        if let files, !files.isEmpty {
            let boundary = "Boundary-\(UUID().uuidString)"
            request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
            bodyData = multipartBody(fields: data ?? [:], files: files, boundary: boundary)
        } else if let data, !data.isEmpty {
            request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            bodyData = formEncoded(data).data(using: .utf8)
        }
        
        let result: (Data, URLResponse)
        #if canImport(FoundationNetworking)
        request.httpBody = bodyData
        result = try await session.data(for: request)
        #else
        if let bodyData, let progress {
            result = try await session.upload(for: request, from: bodyData, delegate: UploadProgressDelegate(progress))
        } else {
            request.httpBody = bodyData
            result = try await session.data(for: request)
        }
        #endif
        
        let (body, response) = result
        guard let http = response as? HTTPURLResponse else {
            throw SimpleMDMError.invalidResponse
        }
        return APIResponse(statusCode: http.statusCode, data: body, headers: http.allHeaderFields)
    }
    
    private func formEncoded(_ fields: [String: String]) -> String {
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "_.-")
        return fields.map { key, value in
            let k = key.addingPercentEncoding(withAllowedCharacters: allowed) ?? key
            let v = value.addingPercentEncoding(withAllowedCharacters: allowed) ?? value
            return "\(k)=\(v)"
        }
        .joined(separator: "&")
    }
    
    private func multipartBody(fields: [String: String], files: [UploadFile], boundary: String) -> Data {
        var body = Data()
        let lineBreak = "\r\n"
        
        for (key, value) in fields {
            body.append("--\(boundary)\(lineBreak)")
            body.append("Content-Disposition: form-data; name=\"\(key)\"\(lineBreak)\(lineBreak)")
            body.append("\(value)\(lineBreak)")
        }
        
        for file in files {
            body.append("--\(boundary)\(lineBreak)")
            body.append("Content-Disposition: form-data; name=\"\(file.fieldName)\"; filename=\"\(file.fileName)\"\(lineBreak)")
            body.append("Content-Type: \(file.mimeType)\(lineBreak)\(lineBreak)")
            body.append(file.data)
            body.append(lineBreak)
        }
        
        body.append("--\(boundary)--\(lineBreak)")
        return body
    }
}
    
    private extension Data {
        mutating func append(_ string: String) {
            append(Data(string.utf8))
        }
    }




/// Example usage
///
/// let conn = Connection(apiKey: "YOUR_API_KEY")
/// let devices = try await conn.getData(conn.url("/devices"))
/// let resp = try await conn.postData(conn.url("/device_groups/123/devices/456"), data: [:])
/// print(resp.statusCode)

