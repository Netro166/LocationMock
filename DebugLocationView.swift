import SwiftUI
import CoreLocation

public struct DebugLocationView: View {
    public init() {}
    @ObservedObject var service = LocationService.shared
    @State private var lat = ""
    @State private var lon = ""
    @State private var from = 0
    @State private var to = 1
    @State private var speed = 1.4

    private let cities: [(String, Double, Double)] = [
        ("الرياض", 24.7136, 46.6753),
        ("جدة", 21.4858, 39.1925),
        ("دبي", 25.2048, 55.2708),
        ("القاهرة", 30.0444, 31.2357),
        ("لندن", 51.5074, -0.1278),
        ("نيويورك", 40.7128, -74.0060)
    ]

    public var body: some View {
        Form {
            Section {
                Toggle("استخدم موقع وهمي", isOn: $service.useMock)
            }

            Section("مدن جاهزة") {
                ForEach(cities, id: \.0) { c in
                    Button(c.0) {
                        service.setMock(.init(latitude: c.1, longitude: c.2))
                    }
                }
            }

            Section("إحداثيات يدوية") {
                TextField("Latitude", text: $lat).keyboardType(.numbersAndPunctuation)
                TextField("Longitude", text: $lon).keyboardType(.numbersAndPunctuation)
                Button("تطبيق") {
                    if let a = Double(lat), let b = Double(lon),
                       (-90...90).contains(a), (-180...180).contains(b) {
                        service.setMock(.init(latitude: a, longitude: b))
                    }
                }
            }

            Section("مسار متحرك") {
                Picker("من", selection: $from) {
                    ForEach(cities.indices, id: \.self) { Text(cities[$0].0).tag($0) }
                }
                Picker("إلى", selection: $to) {
                    ForEach(cities.indices, id: \.self) { Text(cities[$0].0).tag($0) }
                }
                Picker("السرعة", selection: $speed) {
                    Text("مشي").tag(1.4)
                    Text("جري").tag(3.0)
                    Text("سيارة").tag(14.0)
                    Text("طيارة").tag(250.0)
                }
                Button("ابدأ") {
                    let a = cities[from], b = cities[to]
                    service.simulateRoute(from: .init(latitude: a.1, longitude: a.2),
                                          to: .init(latitude: b.1, longitude: b.2),
                                          speed: speed)
                }
                Button("وقف", role: .destructive) { service.stopRoute() }
            }

            if let l = service.location {
                Section("الموقع الحالي") {
                    Text("\(l.coordinate.latitude), \(l.coordinate.longitude)")
                        .font(.footnote.monospaced())
                }
            }
        }
        .navigationTitle("Debug Location")
    }
}
