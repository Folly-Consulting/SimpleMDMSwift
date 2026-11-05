// Attribute Models

import Foundation

public struct ResourceIdentifier: Decodable, Sendable {
    public let type: String
    public let id: Int
}

public struct ToMany: Decodable, Sendable {
    public let data: [ResourceIdentifier]
}

public struct ToOne: Decodable, Sendable {
    public let data: [ResourceIdentifier?]
}

public struct Resource<Attributes: Decodable & Sendable, Relationships: Decodable & Sendable>: Decodable, Sendable {
    public let id: Int
    public let type: String
    public let attributes: Attributes
    public let relationships: Relationships?
}

public struct Singleton<Attributes: Decodable & Sendable>: Decodable, Sendable {
    public let type: String
    public let attributes: Attributes
}


public struct DeviceAttributes: Decodable, Sendable {
    public let name: String
    public let id: Int?
    public let serialNumber: String?
    public let osVersion: String?
    public let model: String?
    public let modelName: String?
    public let lastSeenAt: String?
}

public struct DeviceCustomAttributeAttributes: Decodable, Sendable {
    public let id: String?
    public let value: String?
}

public struct DeviceRelationships: Decodable, Sendable {
    public let groups: ToMany?
}

public struct InstalledAppAttributes: Decodable, Sendable {
    public let name: String?
    public let identifier: String?
    public let version: String?
    public let shortVersion: String?
    public let bundleSize: Int?
    public let dynamicSize: Int?
    public let managed: Bool?
    public let discoveredAt: String?
    public let lastSeenAt: String?
}

public struct InstalledProfileAttributes: Decodable, Sendable {
    public let name: String?
    public let profileIdentified: String?
    public let userScope: Bool?
    public let attributeSupport: Bool?
}

public struct AppAttributes: Decodable, Sendable {
    public let name: String
    public let bundleIdentifier: String?
    public let version: String?
    public let platformSupport: String?
    public let appType: String?
}

public struct ProfileAttributes: Decodable, Sendable {
    public let name: String
    public let groupCount: Int?
}

public struct ProfileRelationships: Decodable, Sendable {
    public let deviceGroups: ToMany?
}

public struct AssignmentGroupAttributes: Decodable, Sendable {
    public let name: String
    public let id: Int?
    public let groupType: String?
    public let autoDeploy: Bool?
}

public struct AssignmentGroupRelationships: Decodable, Sendable {
    public let apps: ToMany?
    public let devices: ToMany?
}

public struct LogAttributes: Decodable, Sendable {
    public let eventType: String?
    public let at: String?
}

public struct CustomAttributeAttributes: Decodable, Sendable {
    public let id: String
    public let name: String?
}

public struct AccountAttributes: Decodable, Sendable {
    public let name: String
    public let appleStoreCountryCode: String?
}

public struct NoRelationships: Decodable, Sendable {}

public typealias AccountDetails = Singleton<AccountAttributes>
public typealias Log = Resource<LogAttributes, NoRelationships>
public typealias CustomAttribute = Resource<CustomAttributeAttributes, NoRelationships>
public typealias Device = Resource<DeviceAttributes, DeviceRelationships>
public typealias DeviceCustomAttribute = Resource<DeviceCustomAttributeAttributes, NoRelationships>
public typealias InstalledApp = Resource<InstalledAppAttributes, NoRelationships>
public typealias InstalledProfile = Resource<InstalledProfileAttributes, NoRelationships>
public typealias App = Resource<AppAttributes, NoRelationships>
public typealias Profile = Resource<ProfileAttributes, ProfileRelationships>
public typealias AssignmentGroup = Resource<AssignmentGroupAttributes, AssignmentGroupRelationships>

