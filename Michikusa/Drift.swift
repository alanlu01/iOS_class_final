import CoreLocation
import SwiftData
import SwiftUI

@MainActor final class StartingPoint: NSObject, ObservableObject, CLLocationManagerDelegate {
  private let manager = CLLocationManager()
  @Published var point: CLLocation?
  @Published var pending = false
  @Published var failed = false
  func request() {
    pending = true
    failed = false
    manager.delegate = self
    manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    if manager.authorizationStatus == .notDetermined {
      manager.requestWhenInUseAuthorization()
    } else {
      locate()
    }
  }
  func locate() {
    switch manager.authorizationStatus {
    case .authorizedWhenInUse, .authorizedAlways: manager.requestLocation()
    case .notDetermined: break
    default:
      pending = false
      failed = true
    }
  }
  nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    Task { @MainActor in if pending { locate() } }
  }
  nonisolated func locationManager(
    _ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]
  ) {
    Task { @MainActor in
      point = locations.last
      pending = false
    }
  }
  nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    Task { @MainActor in
      failed = true
      pending = false
    }
  }
}
struct PlanLabel: View {
  let plan: Plan
  let l: Language
  var body: some View {
    VStack(alignment: .leading, spacing: 6) {
      Text(
        (plan.ai ? l("本機 AI", "端末 AI", "On-device AI") : l("本機配對", "条件マッチ", "Local matching"))
          + "   ·   " + (plan.verified ? "MapKit" : l("路程估算", "概算", "Estimated route"))
      )
      .font(.caption).foregroundStyle(rust)
      Text("\(plan.meters) m  ·  \(plan.minutes) " + l("分鐘，含停留", "分（滞在込み）", "min incl. stops"))
        .font(.subheadline)
    }
  }
}
struct Drift: View {
  let r: Route
  let l: Language
  let history: [Int]
  @State var station = 0
  let begin: (Plan) -> Void
  @StateObject private var location = StartingPoint()
  @Environment(\.dismiss) var dismiss
  @State private var p = Preferences()
  @State private var offline = ProcessInfo.processInfo.arguments.contains("-testOffline")
  @State private var task: Task<Void, Never>?
  @State private var plan: Plan?
  @State private var failed = false
  var body: some View {
    NavigationStack {
      ScrollView {
        VStack(alignment: .leading, spacing: 20) {
          Text(r.roman + "   /   \(p.number) " + l("站", "か所", "STOPS")).captionStyle()
          if let plan {
            Cover(route: r, height: 188)
            HStack(spacing: 0) {
              ForEach(plan.ids.indices, id: \.self) { i in
                if i > 0 { Rectangle().fill(ink.opacity(0.22)).frame(height: 1) }
                Text(String(format: "%02d", i + 1)).font(.caption.monospaced()).foregroundStyle(
                  i == 0 ? .white : ink
                ).frame(width: 30, height: 30).background(
                  i == 0 ? rust : ink.opacity(0.06), in: Circle())
              }
            }
            Text(l("第一站，出發後揭曉。", "最初の行き先は出発後に。", "Your first stop awaits.")).font(.title2)
            Text(plan.prefs.stationName.map { l($0) } ?? l("目前位置", "現在地", "Current location")).font(
              .headline)
            PlanLabel(plan: plan, l: l)
            let free = max(0, plan.prefs.minutes - plan.minutes)
            if free > 0 {
              Text(l("另有 \(free) 分鐘可自由停留", "自由時間はあと \(free) 分", "\(free) min left to linger")).font(
                .footnote
              ).foregroundStyle(.secondary)
            }
            Text(
              l("觀展預留", "入館予算", "Visit allowance") + "  " + (r.id < 2 ? "NT$" : "¥")
                + String(plan.ids.reduce(0) { $0 + r.allowance[$1] }))
            Button {
              begin(plan)
            } label: {
              ActionRow(l("揭曉第一站", "最初の場所へ", "Reveal first stop"))
            }.accessibilityIdentifier("reveal")
            Button(l("重新選擇", "条件を変更", "Change preferences")) { self.plan = nil }
          } else {
            controls.disabled(task != nil)
            if failed {
              Text(
                l(
                  "找不到符合的路線，請增加時間或減少站數。", "時間を延ばすか、場所を減らしてお試しください。",
                  "No match. Allow more time or reduce stops.")
              ).foregroundStyle(rust)
            }
            if task != nil {
              ProgressView(l("正在挑選地點…", "行き先を選んでいます…", "Choosing stops…"))
            } else {
              Button {
                p.visited = history
                p.stationName =
                  location.point != nil
                  ? nil : station == 0 ? r.station : r.catalog.stations[station - 1].name
                p.start =
                  (location.point ?? (station == 0 ? nil : r.catalog.stations[station - 1].point))
                  .map(Preferences.Start.init)
                p.offline = offline
                failed = false
                task = Task {
                  plan = await Planner.make(
                    r, p, origin: p.start?.point ?? r.origin, offline: offline)
                  failed = plan == nil
                  task = nil
                }
              } label: {
                ActionRow(l("規劃漂流", "散歩を組み立てる", "Plan my drift"))
              }
              .accessibilityIdentifier("generate").disabled(location.pending)
            }
          }
        }.padding(22)
      }.page().navigationTitle(l("隨興漂流", "気ままな散歩", "City drift")).navigationBarTitleDisplayMode(
        .inline
      )
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button {
            task?.cancel()
            dismiss()
          } label: {
            Image(systemName: "xmark")
          }
        }
      }
    }.onDisappear { task?.cancel() }
  }
  @ViewBuilder var controls: some View {
    HStack {
      if location.point != nil {
        Label(l("現在位置", "現在地", "Current location"), systemImage: "location")
      } else {
        Picker(selection: $station) {
          Text(l(r.station)).tag(0)
          ForEach(r.catalog.stations.indices, id: \.self) { i in
            Text(l(r.catalog.stations[i].name)).tag(i + 1)
          }
        } label: {
          Image(systemName: "tram")
        }.pickerStyle(.menu).accessibilityIdentifier("station")
      }
      Spacer()
      if location.pending {
        ProgressView()
      } else if location.point != nil {
        Button(l("改用車站", "駅から", "Use station")) { location.point = nil }
      } else {
        Button(l("用目前位置", "現在地から", "Locate me")) { location.request() }
      }
    }.font(.subheadline)
    if location.point != nil {
      Text(
        l(
          "以約百米精度在手帳保存起點，供改道使用。", "再計画用に約100m単位の出発点を手帳に保存します。",
          "The journal saves your approximate start (about 100 m precision) for replanning.")
      ).font(.caption)
    }
    if location.failed {
      Text(l("無法定位，將從車站出發。", "駅を出発点にします。", "Location unavailable. Starting at station.")).font(
        .caption)
    }
    Picker("Time", selection: $p.minutes) {
      ForEach([60, 90, 120, 180], id: \.self) { n in Text("\(n) " + l("分", "分", "min")).tag(n) }
    }.pickerStyle(.segmented)
      .onChange(of: p.minutes) { p.count = nil }
    Stepper(
      l("造訪 \(p.number) 站", "\(p.number) か所", "\(p.number) stops"),
      value: Binding(get: { p.number }, set: { p.count = $0 }), in: 2...8
    ).accessibilityIdentifier("stopCount")
    Picker("Mode", selection: $p.bike) {
      Text(l("步行", "徒歩", "Walk")).tag(false)
      Text(l("自行車", "自転車", "Cycle")).tag(true)
    }.pickerStyle(.segmented)
    Divider()
    Text(l("想怎麼逛？", "どんな気分？", "How do you feel?")).font(.headline)
    Picker("Mood", selection: $p.calm) {
      Text(l("安靜放空", "のんびり", "Unwind")).tag(true)
      Text(l("探索新鮮事", "冒険", "Explore")).tag(false)
    }.pickerStyle(.segmented)
    Picker("Interest", selection: $p.interest) {
      ForEach(p.topics.indices, id: \.self) { i in Text(l(p.topics[i])).tag(i) }
    }.pickerStyle(.segmented)
    Text(l("觀展預算", "入館予算", "Visit budget")).font(.headline)
    Picker("Budget", selection: $p.budget) {
      Text(l("免費", "無料", "Free")).tag(0)
      ForEach(r.id < 2 ? [200, 500] : [500, 1500], id: \.self) { n in
        Text((r.id < 2 ? "NT$" : "¥") + String(n)).tag(n)
      }
    }.pickerStyle(.segmented)
    Text(
      l(
        "預留額為估算，不含交通與餐飲。可只看外觀。", "概算です。交通・食事は別途。外観のみでも楽しめます。",
        "Estimates exclude meals and travel. Visiting interiors is optional.")
    ).font(.caption).foregroundStyle(.secondary)
    Toggle(l("快速離線規劃", "オフラインで計画", "Quick offline plan"), isOn: $offline).font(.subheadline)
    Text(
      offline
        ? l("依條件配對，路程以直線距離推估。", "条件と直線距離で概算します。", "Uses local scoring and straight-line estimates.")
        : l(
          "優先使用裝置端 AI。路段起訖點送交 Apple 地圖計算，無法查詢時改用估算。",
          "端末 AI を優先。各区間の両端を Apple マップに送信し、取得できない場合は概算します。",
          "Prefers on-device AI. Sends leg endpoints to Apple Maps and estimates when unavailable.")
    ).font(.caption).foregroundStyle(.secondary)
  }
}
