import MapKit
import SwiftData
import SwiftUI

struct TracePoint: Codable {
  let lat, lon: Double
  var coordinate: CLLocationCoordinate2D { .init(latitude: lat, longitude: lon) }
}
extension Walk {
  var track: [TracePoint] {
    guard let trail else { return [] }
    return (try? JSONDecoder().decode([TracePoint].self, from: trail)) ?? []
  }
}
@MainActor final class Recorder: NSObject, ObservableObject, CLLocationManagerDelegate {
  private let manager = CLLocationManager()
  private var walk: Walk?
  @Published var running = false
  @Published var denied = false
  func start(_ w: Walk) {
    walk = w
    manager.delegate = self
    manager.distanceFilter = 20
    manager.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
    running = true
    denied = false
    authorize()
  }
  private func authorize() {
    guard running else { return }
    switch manager.authorizationStatus {
    case .notDetermined: manager.requestWhenInUseAuthorization()
    case .authorizedAlways, .authorizedWhenInUse: manager.startUpdatingLocation()
    default:
      stop()
      denied = true
    }
  }
  func stop() {
    manager.stopUpdatingLocation()
    running = false
    walk = nil
  }
  nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    Task { @MainActor in authorize() }
  }
  nonisolated func locationManager(
    _ manager: CLLocationManager, didUpdateLocations points: [CLLocation]
  ) {
    Task { @MainActor in
      guard let walk, running else { return }
      var series = walk.track
      for p in points
      where (0...60).contains(p.horizontalAccuracy) && abs(p.timestamp.timeIntervalSinceNow) < 30 {
        if let last = series.last,
          p.distance(from: CLLocation(latitude: last.lat, longitude: last.lon)) < 12
        {
          continue
        }
        series.append(TracePoint(lat: p.coordinate.latitude, lon: p.coordinate.longitude))
      }
      walk.trail = try? JSONEncoder().encode(series)
    }
  }
  nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    if (error as? CLError)?.code == .denied {
      Task { @MainActor in
        stop()
        denied = true
      }
    }
  }
}
struct PhotoCover: View {
  let w: Walk
  let height: CGFloat
  var body: some View {
    if let photo = w.cover, let image = UIImage(data: photo) {
      GeometryReader { geo in
        Image(uiImage: image).resizable().scaledToFill().frame(
          width: geo.size.width, height: height
        ).clipped()
      }.frame(height: height).allowsHitTesting(false)
    } else {
      Cover(route: w.route, height: height).allowsHitTesting(false)
    }
  }
}
struct Footprints: View {
  let w: Walk
  let l: Language
  var body: some View {
    let points = w.track.map(\.coordinate)
    let stops = Array(w.route.stops.prefix(min(w.step + 1, w.count)))
    VStack(alignment: .leading, spacing: 8) {
      Map {
        if points.count > 1 {
          MapPolyline(coordinates: points).stroke(rust, lineWidth: 4)
        } else if stops.count > 1 {
          MapPolyline(coordinates: stops.map(\.location)).stroke(
            rust, style: StrokeStyle(lineWidth: 2, dash: [4, 5]))
        }
        forPins(stops)
      }.mapStyle(.standard(elevation: .flat, emphasis: .muted)).frame(height: 196).id(
        stops.last?.id)
      HStack {
        Text(
          points.count > 1 ? l("定位足跡", "位置履歴", "GPS track") : l("站點示意", "地点の概略", "Stop overview"))
        Spacer()
        if !w.finished {
          Button {
            stops.last?.directions(l, bike: w.plan?.prefs.bike == true)
          } label: {
            Label(l("開啟導航", "ナビを開く", "Directions"), systemImage: "arrow.up.right")
          }
        }
      }.font(.subheadline)
    }
  }
  @MapContentBuilder func forPins(_ stops: [Stop]) -> some MapContent {
    ForEach(stops.indices, id: \.self) { i in
      Annotation(l(stops[i].name), coordinate: stops[i].location) {
        Text("\(i+1)").font(.caption.bold()).foregroundStyle(.white).frame(width: 26, height: 26)
          .background(rust, in: Circle()).overlay(Circle().stroke(.white, lineWidth: 2))
      }
    }
  }
}
struct Chapter: View {
  let index: Int
  let w: Walk
  let l: Language
  var body: some View {
    let s = w.route.stops[index]
    ZStack(alignment: .bottomLeading) {
      if let img = UIImage(data: w.photos[index]) {
        GeometryReader { g in
          Image(uiImage: img).resizable().scaledToFill().frame(width: g.size.width, height: 242)
            .clipped()
        }.frame(height: 242)
      } else {
        Cover(route: w.route, height: 242)
      }
      LinearGradient(colors: [.clear, .black.opacity(0.77)], startPoint: .top, endPoint: .bottom)
      VStack(alignment: .leading, spacing: 8) {
        Text(w.route.roman + "    /    " + String(format: "%02d", index + 1)).font(
          .caption.monospaced()
        ).tracking(2)
        Text(l(s.name)).font(.custom("HiraMinProN-W6", size: 30, relativeTo: .title))
          .accessibilityIdentifier("stop")
        Text((l == .en ? Language.ja : Language.en)(s.name)).font(.subheadline).tracking(1)
      }.foregroundStyle(.white).padding(20)
    }.frame(height: 242).clipped().overlay(alignment: .topTrailing) {
      if w.photos[index].isEmpty {
        Text(l("城市封面", "街の表紙", "City cover")).font(.caption2).padding(.horizontal, 9).padding(
          .vertical, 5
        ).background(paper.opacity(0.9)).padding(12)
      }
    }.allowsHitTesting(false)
    HStack(spacing: 5) {
      ForEach(0..<w.count, id: \.self) { i in
        Rectangle().fill(i <= index ? rust : ink.opacity(0.13)).frame(height: 3)
      }
    }
    HStack(spacing: 12) {
      let leg = w.plan?.legs[index]
      Label(
        leg.map { ($0.verified ? "" : "≈ ") + "\($0.meters) m  ·  \($0.minutes) min" }
          ?? l(w.route.station), systemImage: w.plan?.prefs.bike == true ? "bicycle" : "figure.walk"
      )
      Spacer()
      Button {
        s.directions(l, bike: w.plan?.prefs.bike == true)
      } label: {
        Label(l("導航", "経路", "Go"), systemImage: "location.north.fill").padding(.horizontal, 15)
          .frame(height: 39).foregroundStyle(.white).background(
            Color(red: 0.22, green: 0.3, blue: 0.24), in: .rect(cornerRadius: 5))
      }
    }.font(.subheadline.weight(.medium))
    if index > 0 {
      HStack {
        Image(systemName: "checkmark.circle.fill").foregroundStyle(rust)
        Text(l(w.route.stops[index - 1].name)).lineLimit(1)
        Image(systemName: "arrow.right")
        Text(l(s.name)).lineLimit(1)
      }.font(.caption).foregroundStyle(.secondary)
    }
  }
}
