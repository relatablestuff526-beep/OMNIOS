import Foundation
import AVFoundation
import CoreLocation
import Photos
import LocalAuthentication
import UserNotifications
import HealthKit
import CoreMotion

public struct PermissionStatusEntry: Identifiable {
    public let id: String
    public let name: String
    public let icon: String
    public let statusText: String
    public let isGranted: Bool
    public let note: String
}

public enum PermissionCenter {
    public static func inspectAll() async -> [PermissionStatusEntry] {
        var entries: [PermissionStatusEntry] = []

        // Biometrics
        let laContext = LAContext()
        var laErr: NSError?
        let bioOK = laContext.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &laErr)
        entries.append(PermissionStatusEntry(
            id: "biometrics",
            name: "Biometrics (Face ID / Touch ID)",
            icon: "faceid",
            statusText: bioOK ? "Available" : "Unavailable / Passcode",
            isGranted: bioOK,
            note: "Used only when unlocking VaultOS."
        ))

        // Notifications
        let notifStatus = await NotificationService.authorizationStatus()
        entries.append(PermissionStatusEntry(
            id: "notifications",
            name: "Local Notifications",
            icon: "bell.badge.fill",
            statusText: notifStatus == .authorized ? "Authorized" : (notifStatus == .denied ? "Denied" : "Not Requested"),
            isGranted: notifStatus == .authorized,
            note: "Requested only for reminders, timers, or scheduled workflow alerts."
        ))

        // Camera
        let cam = AVCaptureDevice.authorizationStatus(for: .video)
        entries.append(PermissionStatusEntry(
            id: "camera",
            name: "Camera",
            icon: "camera.fill",
            statusText: cam == .authorized ? "Authorized" : (cam == .denied ? "Denied" : "Not Requested"),
            isGranted: cam == .authorized,
            note: "On-demand only for document scan, OCR, or QR reading."
        ))

        // Microphone
        let mic = AVAudioApplication.shared.recordPermission
        entries.append(PermissionStatusEntry(
            id: "microphone",
            name: "Microphone",
            icon: "mic.fill",
            statusText: mic == .granted ? "Authorized" : (mic == .denied ? "Denied" : "Not Requested"),
            isGranted: mic == .granted,
            note: "On-demand only when recording in Audio Studio."
        ))

        // Photos
        let photos = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        entries.append(PermissionStatusEntry(
            id: "photos",
            name: "Photo Library",
            icon: "photo.fill",
            statusText: (photos == .authorized || photos == .limited) ? "Authorized" : (photos == .denied ? "Denied" : "Not Requested"),
            isGranted: photos == .authorized || photos == .limited,
            note: "PhotosPicker grants item-only access without broad permission."
        ))

        // Location
        let locStatus = CLLocationManager().authorizationStatus
        let locGranted = locStatus == .authorizedWhenInUse || locStatus == .authorizedAlways
        entries.append(PermissionStatusEntry(
            id: "location",
            name: "Location (When In Use)",
            icon: "location.fill",
            statusText: locGranted ? "Authorized" : (locStatus == .denied ? "Denied" : "Not Requested"),
            isGranted: locGranted,
            note: "Used only on demand for Compass, GPS coordinates, and elevation."
        ))

        // Motion
        let motionAuth = CMMotionActivityManager.authorizationStatus()
        entries.append(PermissionStatusEntry(
            id: "motion",
            name: "Motion & Sensors",
            icon: "gyroscope",
            statusText: motionAuth == .authorized ? "Authorized" : (motionAuth == .denied ? "Denied" : "Not Requested"),
            isGranted: motionAuth == .authorized,
            note: "Used on demand for leveling and compass calibration."
        ))

        // HealthKit (lazy check, never prompts!)
        let hkAvailable = HKHealthStore.isHealthDataAvailable()
        entries.append(PermissionStatusEntry(
            id: "healthkit",
            name: "HealthKit (Optional)",
            icon: "heart.fill",
            statusText: hkAvailable ? "Supported (Opt-In)" : "Unsupported on Device",
            isGranted: false,
            note: "Manual logs always work without HealthKit authorization."
        ))

        return entries
    }

    public static func requestMicrophone() async -> Bool {
        await AVAudioApplication.requestRecordPermission()
    }
}
