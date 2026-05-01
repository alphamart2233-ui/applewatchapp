import Foundation
import CoreMotion
import WatchKit
import Combine

enum PostureState {
    case good, bad, uncalibrated
}

class PostureMonitor: ObservableObject {
    private let motionManager = CMMotionManager()

    @Published var postureState: PostureState = .uncalibrated
    @Published var isMonitoring: Bool = false
    @Published var badPostureDuration: TimeInterval = 0
    @Published var deviationAngle: Double = 0
    @Published var isCalibrated: Bool = false

    var sensitivityThreshold: Double = 15.0

    private var calibratedPitch: Double = 0
    private var calibratedRoll: Double = 0
    private var badPostureStartTime: Date?
    private let alertThresholdSeconds: TimeInterval = 10

    func calibrate() {
        guard motionManager.isDeviceMotionAvailable else { return }
        motionManager.deviceMotionUpdateInterval = 0.5
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self, let motion else { return }
            self.calibratedPitch = motion.attitude.pitch * 180 / .pi
            self.calibratedRoll  = motion.attitude.roll  * 180 / .pi
            self.isCalibrated = true
            self.motionManager.stopDeviceMotionUpdates()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                self.startMonitoring()
            }
        }
    }

    func startMonitoring() {
        guard motionManager.isDeviceMotionAvailable, isCalibrated else { return }
        isMonitoring = true
        motionManager.deviceMotionUpdateInterval = 0.5
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self, let motion else { return }
            self.process(motion)
        }
    }

    func stopMonitoring() {
        motionManager.stopDeviceMotionUpdates()
        isMonitoring = false
        badPostureStartTime = nil
        badPostureDuration = 0
    }

    private func process(_ motion: CMDeviceMotion) {
        let pitch = motion.attitude.pitch * 180 / .pi
        let roll  = motion.attitude.roll  * 180 / .pi
        deviationAngle = max(abs(pitch - calibratedPitch), abs(roll - calibratedRoll))

        if deviationAngle > sensitivityThreshold {
            if badPostureStartTime == nil { badPostureStartTime = Date() }
            badPostureDuration = Date().timeIntervalSince(badPostureStartTime!)
            postureState = .bad
            if badPostureDuration >= alertThresholdSeconds {
                WKInterfaceDevice.current().play(.notification)
                badPostureStartTime = Date()
            }
        } else {
            badPostureStartTime = nil
            badPostureDuration = 0
            postureState = .good
        }
    }
}
