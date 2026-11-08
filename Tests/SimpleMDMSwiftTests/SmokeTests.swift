import XCTest
import SimpleMDMSwift

final class SmokeTests: XCTestCase {
    let apiKey = ProcessInfo.processInfo.environment["SIMPLEMDM_API_KEY"] ?? ""
    
    
    
    func testAccountDetails() async throws {
        XCTAssertFalse(apiKey.isEmpty, "SIMPLEMDM_API_KEY isn't set for the Test action")
        let details = try await Account(apiKey: apiKey).getAccountDetails()
        XCTAssertFalse(details.attributes.name.isEmpty)
        print(details.attributes.name, details.attributes.appleStoreCountryCode ?? "no country code")
    }
    
    func testGetDevice() async throws {
        let devices = Devices(apiKey: apiKey)
        let list = try await devices.listDevices()
        let first = try XCTUnwrap(list.first, "No devices found")
        
        let device = try await devices.getDevice(deviceId: String(first.id))
        XCTAssertEqual(device.id, first.id)
        let groupIDs = device.relationships?.groups?.data.map(\.id) ?? []
        print(device.attributes.name, device.attributes.osVersion ?? "no OS version", "→ groups:", groupIDs)
    }
    
    func testCreateAndDeleteCustomAttribute() async throws {
        let attributes = CustomAttributes(apiKey: apiKey)
        let name = "swift_smoke_test"
        
        let created = try await attributes.createCustomAttribute(name: name)
        XCTAssertTrue(created.isSuccess, "Create failed with status \(created.statusCode)")
        
        let deleted = try await attributes.deleteCustomAttribute(attributeId: name)
        XCTAssertTrue(deleted.isSuccess, "Delete failed with status \(deleted.statusCode)")
    }
    
    func testUploadProfile() async throws {
        let profiles = CustomConfigurationProfiles(apiKey: apiKey)
        let file = try XCTUnwrap(Bundle.module.url(forResource: "smoketest", withExtension: "mobileconfig"))
        
        let created = try await profiles.createProfile(name: "SmokeTest", mobileconfig: file, attributeSupport: false)
        
        print("Response body:", String(data: created.data, encoding: .utf8) ?? "<not text>")
        
        XCTAssertTrue(created.isSuccess, "Create failed with status \(created.statusCode)")
        
        if !created.isSuccess {
            print("Response body:", String(data: created.data, encoding: .utf8) ?? "<not text>")
        }
        
        // Get the profile ID
        let json = try created.json() as? [String: Any]
        let data = json?["data"] as? [String: Any]
        let id = try XCTUnwrap(data?["id"], "No ID in create response")
        
        let deleted = try await profiles.deleteProfile(profileId: "\(id)")
        XCTAssertTrue(deleted.isSuccess, "Delete failed with status \(deleted.statusCode)")
    }
    func testListProfiles() async throws {
        let profiles = try await CustomConfigurationProfiles(apiKey: apiKey).listProfiles()
        for profile in profiles {
            let groupIDs = profile.relationships?.deviceGroups?.data.map(\.id) ?? []
            print(profile.attributes.name, "→ groups:", groupIDs)
        }
    }
    
    func testListAssignmentGroups() async throws {
        let groups = try await AssignmentGroups(apiKey: apiKey).listAssignmentGroups()
        for group in groups {
            let deviceIDs = group.relationships?.devices?.data.map(\.id) ?? []
            let appIDs = group.relationships?.apps?.data.map(\.id) ?? []
            print(group.attributes.name, "→ Device IDs:", deviceIDs, "-> apps", appIDs)
        }
    }
    
    func testListLogs() async throws {
        let logs = Logs(apiKey: apiKey)
        let list = try await logs.listLogs(maxItems: 10)
        let first = try XCTUnwrap(list.first, "No logs found")
        let log = try await logs.getLog(logId: first.id)
        XCTAssertEqual(log.id, first.id)
        
        print("there are \(list.count) logs. First:", first.attributes.eventType ?? "?", first.attributes.at ?? "?")
        
    }
}
