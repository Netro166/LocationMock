import SwiftUI
import CoreLocation

public final class LocationService: ObservableObject {
    public static let shared = LocationService()

    @Published public var location: CLLocation?
    @Published public var mockCoordinate = CLLocationCoordinate2D(latitude: 24.7136, longitude: 46.6753)
    @Published public var useMock = false {
        didSet {
            if useMock { pushMock() } else { stopRoute(); real.start() }
        }
    }

    private let real = RealLocationProvider()
    private var routeTimer: Timer?

    private init() {
        real.onUpdate = { [weak self] loc in
            DispatchQueue.main.async {
                guard let self, !self.useMock else { return }
                self.location = loc
            }
        }
        real.start()
    }

    // MARK: - Mock

    public func setMock(_ c: CLLocationCoordinate2D) {
        stopRoute()
        mockCoordinate = c
        useMock = true
        pushMock()
    }

    private func pushMock() {
        location = CLLocation(latitude: mockCoordinate.latitude,
                              longitude: mockCoordinate.longitude)
    }

    // MARK: - Route simulation

    /// speed بالمتر/ثانية
    public func simulateRoute(from a: CLLocationCoordinate2D,
                       to b: CLLocationCoordinate2D,
                       speed: Double) {
        stopRoute()
        useMock = true
        let meters = CLLocation(latitude: a.latitude, longitude: a.longitude)
            .distance(from: CLLocation(latitude: b.latitude, longitude: b.longitude))
        let steps = max(1, Int(meters / max(speed, 0.1)))
        var i = 0

        routeTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] t in
            guard let self else { t.invalidate(); return }
            i += 1
            let f = min(1, Double(i) / Double(steps))
            let c = CLLocationCoordinate2D(
                latitude: a.latitude + (b.latitude - a.latitude) * f,
                longitude: a.longitude + (b.longitude - a.longitude) * f)
            self.mockCoordinate = c
            self.location = CLLocation(coordinate: c, altitude: 0,
                                       horizontalAccuracy: 5, verticalAccuracy: -1,
                                       course: -1, speed: speed, timestamp: Date())
            if f >= 1 { t.invalidate() }
        }
    }

    public func stopRoute() {
        routeTimer?.invalidate()
        routeTimer = nil
    }
}
