import XCTest
@testable import StepWidget

final class HealthKitManagerTests: XCTestCase {

    func testSharedInstanceExists() {
        let manager = HealthKitManager.shared
        XCTAssertNotNil(manager)
    }

    func testInitialStepCountIsZero() {
        let manager = HealthKitManager.shared
        XCTAssertEqual(manager.stepCount, 0)
    }

    func testAppGroupSaving() {
        // Test saving to App Group
        if let userDefaults = UserDefaults(suiteName: "group.com.stepwidget.shared") {
            userDefaults.set(1234, forKey: "todaySteps")
            userDefaults.set(Date(), forKey: "lastUpdate")
            userDefaults.synchronize()

            // Test retrieving from App Group
            let steps = HealthKitManager.getStepsFromAppGroup()
            XCTAssertEqual(steps, 1234)

            let lastUpdate = HealthKitManager.getLastUpdateFromAppGroup()
            XCTAssertNotNil(lastUpdate)
        }
    }

    func testAppGroupRetrievalWithNoData() {
        // Clear any existing data
        if let userDefaults = UserDefaults(suiteName: "group.com.stepwidget.shared") {
            userDefaults.removeObject(forKey: "todaySteps")
            userDefaults.synchronize()
        }

        let steps = HealthKitManager.getStepsFromAppGroup()
        XCTAssertEqual(steps, 0)
    }

    func testHealthKitErrorDescription() {
        let error = HealthKitError.notAvailable
        XCTAssertEqual(error.errorDescription, "HealthKit is not available on this device")
    }
}
