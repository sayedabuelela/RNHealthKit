import Foundation
import HealthKit
import React

@objc(HealthKitBridge)
class HealthKitBridge: NSObject {
  let healthStore = HKHealthStore()

  // MARK: - Request Authorization
  @objc
  func requestAuthorization(_ resolve: @escaping RCTPromiseResolveBlock,
                            rejecter reject: @escaping RCTPromiseRejectBlock) {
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
        reject("E_AUTH", "HealthKit auth failed: \(error.localizedDescription)", error)
      } else {
        resolve(success)
      }
    }
  }

  // MARK: - Get Daily Summary
  @objc
  func getDailySummary(_ resolve: @escaping RCTPromiseResolveBlock,
                       rejecter reject: @escaping RCTPromiseRejectBlock) {
    guard HKHealthStore.isHealthDataAvailable() else {
      reject("E_HEALTHKIT", "Health data not available", nil)
      return
    }

    guard let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount),
          let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate) else {
      reject("E_HEALTHKIT", "Invalid quantity types", nil)
      return
    }

    let now = Date()
    let startOfDay = Calendar.current.startOfDay(for: now)
    let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: now, options: .strictStartDate)

    let group = DispatchGroup()
    var totalSteps: Double = 0
    var lastHeartRate: Double = 0

    // Step query
    group.enter()
    let stepQuery = HKStatisticsQuery(quantityType: stepType,
                                      quantitySamplePredicate: predicate,
                                      options: .cumulativeSum) { _, result, _ in
      if let quantity = result?.sumQuantity() {
        totalSteps = quantity.doubleValue(for: HKUnit.count())
      }
      group.leave()
    }

    // Heart rate query
    group.enter()
    let heartRateQuery = HKSampleQuery(sampleType: heartRateType,
                                       predicate: predicate,
                                       limit: 1,
                                       sortDescriptors: [NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)]) { _, samples, _ in
      if let sample = samples?.first as? HKQuantitySample {
        lastHeartRate = sample.quantity.doubleValue(for: HKUnit(from: "count/min"))
      }
      group.leave()
    }

    healthStore.execute(stepQuery)
    healthStore.execute(heartRateQuery)

    group.notify(queue: .main) {
      resolve([
        "steps": Int(totalSteps),
        "heartRate": Int(lastHeartRate)
      ])
    }
  }
}
