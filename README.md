# SimpleMDMSwift

## Summary

This is a project based on SimpleMDMpy by Steve Kueng (https://github.com/SteveKueng/simpleMDMpy). This started as a project for me to learn how to work in swift after being semi familiar with Python. It will likely be an evolving project as I integrate this package with other applications. 

---

## Installation

Add SimpleMDMSwift to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/Folly-Consulting/SimpleMDMSwift", from: "1.0.0"),
],
targets: [
    .target(name: "YourApp", dependencies: ["SimpleMDMSwift"]),
]
```


Requires Swift 6.4, and macOS 12 / iOS 15 or later. Linux is supported.

## Quick Start

```swift
import SimpleMDMSwift

let devices = Devices(apiKey: ProcessInfo.processInfo.environment["SIMPLEMDM_API_KEY"] ?? "")

let all = try await devices.listDevices()
print("\(all.count) devices")

for device in all {
    print(device.attributes.name, device.attributes.osVersion ?? "Unknown OS")
}
```

> Load your API key from the environment or the Keychain. Never commit it to source code.

## Listing and Reading Responses

List methods return typed models (`[Device]`), so fields autocomplete:
`device.id`, `device.attributes.name`, `device.attributes.deviceHealth?.camera`.

## Commands

Commands return an `APIResponse`. Check `isSuccess` to see whether SimpleMDM accepted the request:

```swift
let response = try await devices.restartDevice(deviceId: 1234, notifyUser: true)

if response.isSuccess {
    print("Restart Sent")
} else {
    print("Failed with status \(response.statusCode)")
}
```

Optional parameters are only sent when you pass them:

```swift
try await devices.lockDevice(deviceId: 1234,
                             message: "This Mac is now locked",
                             phoneNumber: "555-555-5555")
```

## Error Handling

Reading methods throw `SimpleMDMError` for failed requests, and `DecodingError` if a response doesn't match the model:

```swift
do {
    let device = try await devices.getDevice(deviceId: 1234)
} catch SimpleMDMError.apiError(let message) {
    print("SimpleMDM returned an error:", message) // e.g. "API returned status code 404"
} catch {
    print("Request Failed:", error)
}

```

Command methods don't throw an error status. Check `response.isSuccess` instead.

## Running the tests

The tests are **live smoke tests**: they call the real SimpleMDM API rather than a mock. They need an API key, and some of them create and delete objects in that account.

> ⚠️ **Use a test or sandbox SimpleMDM account, not a production one.** The write tests clean up after themselves, but if a test fails partway through, what it created is left behind.

### What the tests do

| Test | Reads | Writes |
| --- | --- | --- |
| `testAccountDetails` | Account name and country code | — |
| `testGetDevice` | Lists devices, then fetches the first one | — |
| `testListProfiles` | Custom configuration profiles | — |
| `testListAssignmentGroups` | Assignment groups | — |
| `testListLogs` | The 10 most recent log entries | — |
| `testCreateAndDeleteCustomAttribute` | — | Creates a custom attribute named `swift_smoke_test`, then deletes it |
| `testUploadProfile` | — | Uploads a profile named `SmokeTest` (bundled `smoketest.mobileconfig`), then deletes it |

`testGetDevice` needs at least one enrolled device in the account.

If a write test fails before its cleanup step, delete the leftover `swift_smoke_test` attribute or `SmokeTest` profile in the SimpleMDM dashboard before running the tests again.

### Requirements

- An API key from **Settings → API** in SimpleMDM, with read and write access to the account, devices, custom attributes, profiles, assignment groups and logs.
- The key in the `SIMPLEMDM_API_KEY` environment variable. **Never commit it**, or paste it into code or issues.

### From Terminal

```bash
read -s SIMPLEMDM_API_KEY && export SIMPLEMDM_API_KEY   # paste the key; it won't be shown
swift test
```

### In Xcode

Edit the scheme (**Product → Scheme → Edit Scheme…**), and under **Run → Arguments → Environment Variables**, add `SIMPLEMDM_API_KEY`. The **Test** action uses the Run action's variables by default. Then run the tests with ⌘U.

Keep the scheme **unshared** (uncheck **Shared** in **Manage Schemes**), so it's saved in `xcuserdata/`, which is gitignored. If Xcode offers to create a **test plan**, decline: test plans are saved in the repository, and would store the key in a file that gets committed.

### On Linux (Docker)

```bash
docker run --rm -e SIMPLEMDM_API_KEY -v "$PWD":/work -w /work swift:latest swift test --build-system native
```

`--build-system native` makes sure the bundled `smoketest.mobileconfig` is found.
# Module Examples

Note that each example stands alone.

### Account Module
```swift
let account = Account(apiKey: apiKey)

// Get all account details
// getAccountDetails()

let all = try await account.getAccountDetails()

// Set the account details -> Set name, Country Code
// setAccountDetails()

let response = try await account.setAccountDetails(name: "Account Name", countryCode: "CA")

```

### Apps Module
```swift
let apps = Apps(apiKey: apiKey)

// List all Apps
// listApps()

let all = try await apps.listApps()

// Get a Single App -> Requires appId
// getApp()

let app = try await apps.getApp(appId: 1234)

// Upload an App -> Requires App Source, name, file. AppSource enum includes App Store Id, Bundle ID or Binary.
// createApp()

let uploadApp = try await apps.createApp(source: .bundle(id: "com.tst.simpleMDM"), name: "New App")

// Update an App's Information
// updateApp()

let appUpdate = try await apps.updateApp(appId: 1234, binary: URL(fileURLWithPath: "/path/to/MyApp.pkg"), name: "New App Name")

// Delete an App -> Requires appId
// deleteApp()

let response = try await apps.deleteApp(appId: 1234)
```

### Assignment Groups Module
```swift
let assignmentGroups = AssignmentGroups(apiKey: apiKey)

// List all Assignment Groups
// listAssignmentGroups()

let all = try await assignmentGroups.listAssignmentGroups()

// Get Single Assignment Group -> Requires Assignment Group ID
// getAssignmentGroup()

let assignmentGroup = try await assignmentGroups.getAssignmentGroup(groupId: 1234)

// Create a Static Assignment Group -> requires name
// createAssignmentGroup()

let createGroup = try await assignmentGroups.createAssignmentGroup(name: "Assignment Group Name")

// Update Assignment Group Information -> Requires Group ID, optional Name, Priority, Auto Deploy
// updateAssignmentGroup()

let updateGroup = try await assignmentGroups.updateAssignmentGroup(groupId: 1234, name: "Updated Name", priority: 3, autoDeploy: true)

// Clone Assignment Group -> Requires Group ID
// cloneAssignmentGroup()

let cloneGroup = try await assignmentGroups.cloneAssignmentGroup(groupId: 1234)

// Delete an Assignment Group -> Requires Group ID
// deleteAssignmentGroup()

let response = try await assignmentGroups.deleteAssignmentGroup(groupId: 1234)

// MARK: App Manipulation

// Assign App -> Requires Group ID, App ID, Install Type, Deployment Type
// assignApp()

let response = try await assignmentGroups.assignApp(groupId: 1234, appId: 5678, installType: .managed, deploymentType: .munki)

// Unassign App -> Requires Group ID, App ID
// unassignApp()

let response = try await assignmentGroups.unassignApp(groupId: 1234, appId: 5678)

// Push Apps -> Requires Group ID
// pushApps()

let response = try await assignmentGroups.pushApps(groupId: 1234)

// Update Apps -> Requires Group ID
// updateApps()

let response = try await assignmentGroups.updateApps(groupId: 1234)

// MARK: Device Manipulation

// Assign Device -> Requires Group ID, Device ID, Optional to remove other groups
// assignDevice()

let response = try await assignmentGroups.assignDevice(groupId: 1234, deviceId: 5678, removeOthers: true)

// Unassign Device -> Requires Group ID, Device ID
// unassignDevice()

let response = try await assignmentGroups.unassignDevice(groupId: 5678, deviceId: 1234)

// MARK: Profile Manipulation

// Assign Profile -> Requires Profile ID, Group ID
// assignProfile()

let response = try await assignmentGroups.assignProfile(groupId: 1234, profileId: 5678)

// Unassign Profile -> Requires Profile ID, Group ID
// unassignProfile()

let response = try await assignmentGroups.unassignProfile(groupId: 1234, profileId: 5678)

// Sync Profiles -> Requires Group ID, Rate limited once every ~30 seconds
// syncProfiles()

let response = try await assignmentGroups.syncProfiles(groupId: 1234)

```
### Custom Attributes Module
```swift
let customAttributes = CustomAttributes(apiKey: apiKey)

// Get All Custom Attributes
// listCustomAttributes()

let list = try await customAttributes.listCustomAttributes()

// Create Custom Attribute -> Requires Name
// createCustomAttribute()

let newAttribute = try await customAttributes.createCustomAttribute(name: "New Attribute Name")

// Delete Custom Attribute -> Requires Attribute ID
// deleteCustomAttribute()

let response = try await customAttributes.deleteCustomAttribute(attributeId: "Attribute Name")
```
### Custom Configuration Profiles Module
```swift
let profiles = CustomConfigurationProfiles(apiKey: apiKey)

// List all Profiles
// listProfiles()

let listAll = try await profiles.listProfiles()

// Create a profile -> Requires name, mobileconfig path. Optional: Attribute Support
// createProfile()

let profile = try await profiles.createProfile(name: "Profile Name", mobileconfig: URL(fileURLWithPath: "Path/To/Mobileconfig"), attributeSupport: true)

// Update Profile -> Requires Profile ID. Requires either a Name, or a Mobileconfig
// updateProfile()

let profileUpdate = try await profiles.updateProfile(profileId: 1234, name: "Updated Profile Name", mobileconfig: URL(fileURLWithPath: "Path/To/Updated/Profile"))

// Delete Profile -> Requires Profile ID
// deleteProfile()

let response = try await profiles.deleteProfile(profileId:1234)

// Assign Profile Directly to Device -> Requires Profile ID, Device ID
// assignProfileToDevice()

let response = try await profiles.assignProfileToDevice(profileId: 1234, deviceId: 5678)

// Unassign Profile from Device -> Requires Profile ID, Device ID
// unassignProfileFromDevice()

let response = try await profiles.unassignProfileFromDevice(profileId: 1234, deviceId: 5678)
```
### DEP Servers Module
```swift
let dep = DEPServers(apiKey: apiKey)

// List all DEP Servers
// listDEPServers()

let listAll = try await dep.listDEPServers()

// Retrieve One DEP Server -> Requires DEP Server ID
// getDEPServer()

let server = try await dep.getDEPServer(serverId: 1234)

// Sync with Apple -> Requires DEP Server ID
// syncDEPServer()

let response = try await dep.syncDEPServer(serverId: 1234)

// List DEP Devices -> Requires Server ID
// listDEPDevices()

let depDevices = try await dep.listDEPDevices(serverId: 1234)

// Get one DEP Device -> Requires Server ID, Device ID
//getDEPDevice()

let depDevice = try await dep.getDEPDevice(serverId: 1234, deviceId: 5678)
```
### Devices Module
```swift
let devices = Devices(apiKey: apiKey)

// List All Devices
// listDevices()

let list = try await devices.listDevices()

// Get a Single Device -> Requires Device ID
// getDevice()

let device = try await devices.getDevice(deviceId: 1234)

// Update Device -> Requires device ID. Updates SimpleMDM Name, and/or Device Name
// updateDevice()

let response = try await devices.updateDevice(deviceId: 1234, name: "SimpleMDM Name", deviceName: "Device Name") 

// List Installed Apps -> Requires Device ID
// listInstalledApps()

let appList = try await devices.listInstalledApps(deviceId:1234)

// List Installed Profiles -> Requires Device ID
// listDeviceProfiles()

let profileList = try await devices.listDeviceProfiles(deviceId: 1234)

// Push Assigned Apps -> Requires Device ID
// pushAssignedApps()

let response = try await devices.pushAssignedApps(deviceId: 1234)

// Refresh Device Information -> Requires Device ID
// refreshInformation()

let response = try await devices.refreshInformation(deviceId: 1234)

// Restart Device -> Requires Device ID. Optional: Notify User
// restartDevice()

let response = try await devices.restartDevice(deviceId: 1234)

// Shutdown Device -> Requires Device ID
// shutdownDevice()

let response = try await devices.shutdownDevice(deviceId: 1234)

// Lock Device -> Requires Device ID. Optional: Message, Phone number, Pin
// lockDevice()

let response = try await devices.lockDevice(deviceId: 1234, message: "The device is locked", phoneNumber: "555-555-5555", pin: "123456")

// Erase Device -> Requires Device ID. Optional: Clear Custom Attributes, Disable Activation Lock, Unassign Direct Profiles
// eraseDevice()

let response = try await devices.eraseDevice(deviceId: 1234, clearCustomAttributes: true, disableActivationLock: true)

// Update OS -> Requires Device ID. Optional: OS Update Mode, Version Type
// updateOS()

let response = try await devices.updateOS(deviceId: 1234, osUpdateMode: .forceUpdate, versionType: .latestMajor)

// List custom Attributes -> Requires Device ID
// listCustomAttributes()

let attributes = try await devices.listCustomAttributes(deviceId: 1234)

// Disable Activation Lock -> Requires Device ID
// disableActivationLock()

let response = try await devices.disableActivationLock(deviceId: 1234)

// Unenroll Device -> Requires Device ID. Optional: Unassign Direct Profiles
// unenrollDevice()

let response = try await devices.unenrollDevice(deviceId: 1234, unassignDirectProfiles: true)

// Delete Device -> Requires Device ID
// deleteDevice()

let response = try await devices.deleteDevice(deviceId: 1234)
```
### Logs Module
```swift
let logs = Logs(apiKey: apiKey)

// List all Logs -> Can state Max Items
// listLogs()

let list = try await logs.listLogs(maxItems: 10)

// Get one log -> Requires Log ID
// getLog()

let log = try await logs.getLog(logId: "d27de65ee4ac4f369fafb73e114b119b")
```
### Lost Mode Module
```swift
let lostMode = LostMode(apiKey: apiKey)

// Enable Lost Mode -> Requires Device ID. Optional: Message, Phone Number, Foot Note
// enableLostMode()

let response = try await lostMode.enableLostMode(deviceId: 1234, message: "I'm lost", phoneNumber: "555-555-5555", footnote: "this is a footnote")

// Disable Lost Mode -> Requires Device ID
// disableLostMode()

let response = try await lostMode.disableLostMode(deviceId: 1234)

// Play a Sound -> Requires Device ID
// playSound()

let response = try await lostMode.playSound(deviceId: 1234)

// Update Location -> Requires Device ID
// updateLocation()

let location = try await lostMode.updateLocation(deviceId: 1234)
```
