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
    public let data: ResourceIdentifier?
}

public struct Resource<ID: Decodable & Sendable & CustomStringConvertible, Attributes: Decodable & Sendable, Relationships: Decodable & Sendable>: Decodable, Sendable {
    public let id: ID
    public let type: String
    public let attributes: Attributes
    public let relationships: Relationships?
}

public struct Singleton<Attributes: Decodable & Sendable>: Decodable, Sendable {
    public let type: String
    public let attributes: Attributes
}

public struct LenientInt: Decodable, Sendable {
    public let value: Int?
    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let number = try? container.decode(Int.self) {
            value = number
        } else if let text = try? container.decode(String.self) {
            value = Int(text)
        } else {
            value = nil
        }
    }
}


public struct DeviceAttributes: Decodable, Sendable {
    public let name: String
    public let id: Int?
    public let serialNumber: String?
    public let osVersion: String?
    public let model: String?
    public let modelName: String?
    public let lastSeenAt: String?
    public let lastSeenIp: String?
    public let enrolledAt: String?
    public let status: String?
    public let enrollmentChannels: [String]?
    public let deviceName: String?
    public let buildVersion: String?
    public let productName: String?
    public let uniqueIdentifier: String?
    public let processorArchitecture: String?
    public let imei: String?
    public let meid: String?
    public let deviceCapacity: Double?
    public let availableDeviceCapacity: Double?
    public let batteryLevel: String?
    public let modemFirmwareVersion: String?
    public let iccid: String?
    public let bluetoothMac : String?
    public let ethernetMacs: [String]?
    public let wifiMac: String?
    public let currentCarrierNetwork: String?
    public let simCarrierNetwork: String?
    public let subscriberCarrierNetwork: String?
    public let carrierSettingsVersion: String?
    public let phoneNumber: String?
    public let voiceRoamingEnabled: Bool?
    public let dataRoamingEnabled: Bool?
    public let isRoaming: Bool?
    public let subscriberMcc: String?
    public let subscriberMnc: String?
    public let simmnc: String?
    public let currentMcc: String?
    public let currentMnc: String?
    public let hardwareEncryptionCaps: Int?
    public let passcodePresent: Bool?
    public let passcodeCompliant: Bool?
    public let passcodeCompliantWithProfiles: Bool?
    public let isSupervised: Bool?
    public let isDepEnrollment: Bool?
    public let isUserApprovedEnrollment: Bool?
    public let isDeviceLocatorServiceEnabled: Bool?
    public let isDoNotDisturbInEffect: Bool?
    public let personalHotspotEnabled: Bool?
    public let itunesStoreAccountIsActive: Bool?
    public let isCloudBackupEnabled: Bool?
    public let filevaultEnaabled: Bool?
    public let firmwarePasswordEnabled: Bool?
    public let recoveryLockPasswordEnabled: Bool?
    public let remoteDesktopEnabled: Bool?
    public let managedAppleId: String?
    public let systemIntegrityProtectionEnabled: Bool?
    public let locationLatitude: String?
    public let locationLongitude: String?
    public let locationAccuracy: String?
    public let locationUpdatedAt: String?
    public let deviceHealth: DeviceHealth?
    public struct DeviceHealth: Decodable, Sendable {
        public let baseband: String?
        public let camera: String?
        public let display: String?
        public let faceId: String?
        public let nfc: String?
        public let touchId: String?
        public let ultraWideband: String?
    }
    public let osUpdate: OsUpdate?
    public struct OsUpdate: Decodable, Sendable {
        public let automaticOsInstallationEnabled: Bool?
        public let automaticAppInstallationEnabled: Bool?
        public let automaticCheckEnabled: Bool?
        public let automaticSecurityUpdatesEnabled: Bool?
        public let backgroundDownloadEnabled: Bool?
        public let catalogUrl: String?
        public let defaultCatalog: Bool?
        public let performPeriodicCheck: Bool?
        public let previousScanDate: String?
        public let previousScanResult: String?
    }
    public let firewall: Firewall?
    public struct Firewall: Decodable, Sendable {
        public let enabled: Bool?
        public let blockAllIncoming: Bool?
        public let stealthMode: Bool?
    }
}

public struct DeviceCustomAttributeAttributes: Decodable, Sendable {
    public let value: String?
    public let name: String?
    public let defaultValue: String?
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
    public let profileIdentifier: String?
    public let userScope: Bool?
    public let attributeSupport: Bool?
}

public struct AppAttributes: Decodable, Sendable {
    public let name: String
    public let bundleIdentifier: String?
    public let version: String?
    public let platformSupport: String?
    public let appType: String?
    public let itunesStoreId: Int?
    public let processingStatus: String?
}

public struct ProfileAttributes: Decodable, Sendable {
    public let name: String
    public let reinstallAfterOsUpdate: Bool?
    public let profileIdentifier: String?
    public let userScope: Bool?
    public let attributeSupport: Bool?
    public let escapeAttributes: Bool?
    public let declarative: Bool?
    public let autoRenewScepBasedCertificates: Bool?
    public let minimumMacosVersion: String?
    public let maximumMacosVersion: String?
    public let allowedMacosArchitecture: String?
    public let allowedPlatforms: [String]?
    public let groupCount: Int?
    public let deviceCount: Int?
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
    public let namespace: String?
    public let eventType: String?
    public let level: LenientInt?
    public let source: String?
    public let at: String?
//    public let metadata: String? // returns json array
}

public struct LogRelationships: Decodable, Sendable {
    public let account: ToOne?
    public let user: ToOne?
}
public struct CustomAttributeAttributes: Decodable, Sendable {
    public let name: String?
}

public struct AccountAttributes: Decodable, Sendable {
    public let name: String
    public let appleStoreCountryCode: String?
}

public struct DEPServerAttributes: Decodable, Sendable {
    public let serverName: String
    public let organizationName: String?
    public let tokenExpiresAt: String?
    public let lastSyncedAt: String?
}

public struct DEPDeviceAttributes: Decodable, Sendable {
    public let serialNumber: String
    public let checkedInAt: String?
    public let color: String?
    public let model: String?
}

//public struct DEPDeviceRelationships: Decodable, Sendable {
//    public let id: ToMany?
//    public let type: ToMany?
//}


public struct NoRelationships: Decodable, Sendable {}

public typealias AccountDetails = Singleton<AccountAttributes>
public typealias Log = Resource<String, LogAttributes, LogRelationships>
public typealias CustomAttribute = Resource<Int, CustomAttributeAttributes, NoRelationships>
public typealias Device = Resource<Int, DeviceAttributes, DeviceRelationships>
public typealias DeviceCustomAttribute = Resource<Int, DeviceCustomAttributeAttributes, NoRelationships>
public typealias InstalledApp = Resource<Int, InstalledAppAttributes, NoRelationships>
public typealias InstalledProfile = Resource<Int, InstalledProfileAttributes, NoRelationships>
public typealias App = Resource<Int, AppAttributes, NoRelationships>
public typealias Profile = Resource<Int, ProfileAttributes, ProfileRelationships>
public typealias AssignmentGroup = Resource<Int, AssignmentGroupAttributes, AssignmentGroupRelationships>
public typealias DEPServer = Resource<Int, DEPServerAttributes, NoRelationships>
public typealias DEPDevice = Resource<Int, DEPDeviceAttributes, NoRelationships>
