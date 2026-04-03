//
//  LocationPermissionHandler.swift
//  Runner
//
//  Created by Tran Huu Thang on 3/10/25.
//

import CoreLocation
import Flutter
import Foundation

class LocationPermissionHandler: NSObject, CLLocationManagerDelegate {
    private var locationManager: CLLocationManager?
    private var permissionResult: FlutterResult?

    // MARK: - Request Permission
    func requestLocationPermission(result: @escaping FlutterResult) {
        self.permissionResult = result
        self.locationManager = CLLocationManager()
        self.locationManager?.delegate = self

        let status = CLLocationManager.authorizationStatus()
        switch status {
        case .notDetermined:
            self.locationManager?.requestWhenInUseAuthorization()
        case .restricted:
            result("restricted - Location access restricted")
        case .denied:
            result("denied - Location permission denied")
        case .authorizedAlways, .authorizedWhenInUse:
            result("authorized - Location permission granted")
        @unknown default:
            result("unknown - Unknown location permission status")
        }
    }

    // MARK: - Check Permission
    func checkLocationPermission(result: @escaping FlutterResult) {
        let status = CLLocationManager.authorizationStatus()
        switch status {
        case .authorizedAlways, .authorizedWhenInUse:
            result("authorized - Location permission granted")
        case .denied:
            result("denied - Location permission denied")
        case .restricted:
            result("restricted - Location access restricted")
        case .notDetermined:
            result("notDetermined - Location permission not requested yet")
        @unknown default:
            result("unknown - Unknown location permission status")
        }
    }

    // MARK: - CLLocationManagerDelegate
    func locationManager(
        _ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus
    ) {
        guard let result = permissionResult else { return }
        switch status {
        case .authorizedAlways, .authorizedWhenInUse:
            result("authorized - Location permission granted")
        case .restricted:
            result("restricted - Location access restricted")
        case .denied:
            result("denied - Location permission denied")
        case .notDetermined:
            break
        @unknown default:
            result("unknown - Unknown location permission status")
        }
        permissionResult = nil
    }
}
