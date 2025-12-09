import Foundation
import HealthKit
import Observation

@Observable
@MainActor
final class HealthKitManager {
    static let shared = HealthKitManager()

    private let healthStore = HKHealthStore()
    private let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!

    var stepCount: Int = 0
    var isAuthorized: Bool = false
    var authorizationError: Error?

    private init() {}

    // MARK: - Authorization

    func requestAuthorization() async {
        guard HKHealthStore.isHealthDataAvailable() else {
            authorizationError = HealthKitError.notAvailable
            return
        }

        let typesToRead: Set<HKObjectType> = [stepType]

        do {
            try await healthStore.requestAuthorization(toShare: [], read: typesToRead)
            isAuthorized = true
            await fetchTodaySteps()
        } catch {
            authorizationError = error
            isAuthorized = false
        }
    }

    // MARK: - Fetching Steps

    func fetchTodaySteps() async {
        let now = Date()
        let startOfDay = Calendar.current.startOfDay(for: now)

        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: now,
            options: .strictStartDate
        )

        await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: stepType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { [weak self] _, result, error in
                guard let self = self else {
                    continuation.resume()
                    return
                }

                Task { @MainActor in
                    if let error = error {
                        self.authorizationError = error
                        continuation.resume()
                        return
                    }

                    if let sum = result?.sumQuantity() {
                        let steps = Int(sum.doubleValue(for: HKUnit.count()))
                        self.stepCount = steps

                        // Save to App Group for widget access
                        self.saveStepsToAppGroup(steps)
                    } else {
                        self.stepCount = 0
                        self.saveStepsToAppGroup(0)
                    }

                    continuation.resume()
                }
            }

            healthStore.execute(query)
        }
    }

    // MARK: - App Group Sharing

    private func saveStepsToAppGroup(_ steps: Int) {
        if let userDefaults = UserDefaults(suiteName: "group.com.stepwidget.shared") {
            userDefaults.set(steps, forKey: "todaySteps")
            userDefaults.set(Date(), forKey: "lastUpdate")
            userDefaults.synchronize()
        }
    }

    nonisolated static func getStepsFromAppGroup() -> Int {
        if let userDefaults = UserDefaults(suiteName: "group.com.stepwidget.shared") {
            return userDefaults.integer(forKey: "todaySteps")
        }
        return 0
    }

    nonisolated static func getLastUpdateFromAppGroup() -> Date? {
        if let userDefaults = UserDefaults(suiteName: "group.com.stepwidget.shared") {
            return userDefaults.object(forKey: "lastUpdate") as? Date
        }
        return nil
    }
}

// MARK: - Error Types

enum HealthKitError: LocalizedError {
    case notAvailable

    var errorDescription: String? {
        switch self {
        case .notAvailable:
            return "HealthKit is not available on this device"
        }
    }
}
