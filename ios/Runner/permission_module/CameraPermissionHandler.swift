//
//  Untitled.swift
//  Runner
//
//  Created by Tran Huu Thang on 3/10/25.
//
import Foundation
import AVFoundation
import Flutter

class CameraPermissionHandler {
    
    // MARK: - Check quyền camera
    static func checkCameraPermission(result: @escaping FlutterResult) {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized:
            result("authorized - Camera permission granted")
        case .denied:
            result("denied - Camera permission denied")
        case .restricted:
            result("restricted - Camera access restricted")
        case .notDetermined:
            result("notDetermined - Camera permission not requested yet")
        @unknown default:
            result("unknown - Unknown camera permission status")
        }
    }
    
    // MARK: - Xin quyền camera
    static func requestCameraPermission(result: @escaping FlutterResult) {
        let currentStatus = AVCaptureDevice.authorizationStatus(for: .video)
        
        if currentStatus == .notDetermined {
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    if granted {
                        result("authorized - Camera permission granted")
                    } else {
                        result("denied - Camera permission denied by user")
                    }
                }
            }
        } else {
            // Permission đã được quyết định
            switch currentStatus {
            case .authorized:
                result("already_granted - Camera permission already granted")
            case .denied:
                result("already_denied - Camera permission already denied")
            case .restricted:
                result("restricted - Camera access restricted by system")
            @unknown default:
                result("unknown - Unknown permission status")
            }
        }
    }
    
    // MARK: - Kiểm tra lần cài mới
    static func checkFreshInstall(result: @escaping FlutterResult) {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        result(status == .notDetermined)
    }
}
