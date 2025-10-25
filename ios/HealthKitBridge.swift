import Foundation
import HealthKit

@objc(HealthKitBridge)
class HealthKitBridge: NSObject {
  private let healthStore = HKHealthStore()

  @objc
  func requestAuthorization(_ resolve: @escaping RCTPromiseResolveBlock, rejecter reject: @escaping RCTPromiseRejectBlock) {
    guard HKHealthStore.isHealthDataAvailable() else {
      reject("E_HEALTHKIT", "Health data not available", nil)
      return
    }

    let readTypes: Set<HKObjectType> = [
      HKObjectType.quantityType(forIdentifier: .stepCount)!,
      HKObjectType.quantityType(forIdentifier: .heartRate)!
    ]

    healthStore.requestAuthorization(toShare: nil, read: readTypes) { success, error in
      if let error = error {
        reject("E_HEALTHKIT", error.localizedDescription, error)
      } else {
        resolve(success)
      }
    }
  }

  @objc
  func getDailySummary(_ resolve: @escaping RCTPromiseResolveBlock, rejecter reject: @escaping RCTPromiseRejectBlock) {
    // Example stub to test bridge
    resolve(["steps": 1234, "heartRate": 72])
  }

  override init() {
    super.init()
    print("✅ HealthKitBridge initialized successfully")
  }
}