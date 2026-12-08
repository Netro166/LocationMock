import CoreLocation

protocol LocationProviding: AnyObject {
    var onUpdate: ((CLLocation) -> Void)? { get set }
    func start()
}

final class MockLocationProvider: LocationProviding {
    var onUpdate: ((CLLocation) -> Void)?
    var coordinate = CLLocationCoordinate2D(latitude: 24.7136, longitude: 46.6753)

    func start() {
        onUpdate?(CLLocation(latitude: coordinate.latitude,
                             longitude: coordinate.longitude))
    }
}

final class RealLocationProvider: NSObject, LocationProviding, CLLocationManagerDelegate {
    var onUpdate: ((CLLocation) -> Void)?
    private let manager = CLLocationManager()

    func start() {
        manager.delegate = self
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
    }

    func locationManager(_ manager: CLLocationManager,
                         didUpdateLocations locations: [CLLocation]) {
        if let last = locations.last { onUpdate?(last) }
    }
}
