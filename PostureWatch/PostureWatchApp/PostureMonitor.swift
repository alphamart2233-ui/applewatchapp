import Foundation
import CoreMotion
import WatchKit
import Combine

enum PostureState {
    case good
    case bad
    case uncalibrated
    case monitoring
}

class PostureMonitor: ObservableObject {
    private let motionManager = CMMotionManager()
    private let updateInterval: TimeInterval = 0.5

    @Published var postureState: PostureState = .uncalibrated
    @Published var currentPitch: Double = 0
    @Published var currentRoll: Double = 0
    @Published var isMonitoring: Bool = false
    @Published var badPostureDuration: TimeInterval = 0
    @Published var calibratedPitch: Double = 0
    @Published var calibratedRoll: Double = 0
    @Published var isCalibrated: Bool = false
    @Published var deviationAngle: Double = 0

    private var badPostureStartTime: Date?
    private let alertThresholdSeconds: TimeInterval = 10
    private let deviationThreshold: Double = 15.0 // degrees

    var sensitivityThreshold: Double = 15.0

    func calibrate() {
        guard motionManager.isDeviceMotionAvailable else { return }

        motionManager.deviceMotionUpdateInterval = updateInterval
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self, let motion else { return }
            let pitch = motion.attitude.pitch * 180 / .pi
            let roll = motion.attitude.roll * 180 / .pi
            self.calibratedPitch = pitch
            self.calibratedRoll = roll
            self.isCalibrated = true
            self.postureState = .monitoring
            self.motionManager.stopDeviceMotionUpdates()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                self.startMonitoring()
            }
        }
    }

    func startMonitoring() {
        guard motionManager.isDeviceMotionAvailable, isCalibrated else { return }

        isMonitoring = true
        motionManager.deviceMotionUpdateInterval = updateInterval
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self, let motion else { return }
            self.processMotion(motion)
        }
    }

    func stopMonitoring() {
        motionManager.stopDeviceMotionUpdates()
        isMonitoring = false
        badPostureStartTime = nil
        badPostureDuration = 0
        postureState = isCalibrated ? .monitoring : .uncalibrated
    }

    private func processMotion(_ motion: CMDeviceMotion) {
        let pitch = motion.attitude.pitch * 180 / .pi
        let roll = motion.attitude.roll * 180 / .pi

        currentPitch = pitch
        currentRoll = roll

        let pitchDelta = abs(pitch - calibratedPitch)
        let rollDelta = abs(roll - calibratedRoll)
        deviationAngle = max(pitchDelta, rollDelta)

        let isBad = deviationAngle > sensitivityThreshold

        if isBad {
            if badPostureStartTime == nil {
                badPostureStartTime = Date()
            }
            badPostureDuration = Date().timeIntervalSince(badPostureStartTime!)
            postureState = .bad

            if badPostureDuration >= alertThresholdSeconds {
                triggerHapticAlert()
                badPostureStartTime = Date() // reset so it doesn't keep firing
            }
        } else {
            if postureState == .bad {
                badPostureStartTime = nil
                badPostureDuration = 0
                postureState = .good
            } else {
                postureState = .good
            }
        }
    }

    private func triggerHapticAlert() {
        WKInterfaceDevice.current().play(.notification)
    }
}
