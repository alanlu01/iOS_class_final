import FoundationModels
import MapKit

// IDs are persisted in journals. Append new candidates without changing existing order.
extension Route {
  var origin: CLLocation {
    [
      CLLocation(latitude: 25.0493, longitude: 121.5102),
      CLLocation(latitude: 22.6246, longitude: 120.2840),
      CLLocation(latitude: 35.6821, longitude: 139.7984),
      CLLocation(latitude: 34.6922, longitude: 135.5012),
      CLLocation(latitude: 35.1708, longitude: 136.9089),
    ][id]
  }
  var pool: [Stop] {
    let extra = [
      [
        Stop(
          "北門|北門|North Gate", 25.04772, 121.51148,
          "看看城門與街道交界的線條。|城門と道の境目を眺める。|Follow the outline of the old gate."),
        Stop(
          "臺北郵局|台北郵便局|Taipei Post Office", 25.0474, 121.51198,
          "找一扇左右對稱的窗。|左右対称の窓を探す。|Find a symmetrical window."),
        Stop(
          "台北當代藝術館前|台北当代芸術館前|MOCA Taipei exterior", 25.05065, 121.51807,
          "記下紅磚之外的一種顏色。|赤レンガ以外の色を記す。|Note a color beyond the red brick."),
      ],
      [
        Stop(
          "蓬萊倉庫群|蓬萊倉庫群|Penglai Warehouses", 22.6208, 120.2775,
          "沿著屋頂畫出一道折線。|屋根の輪郭をなぞる。|Trace the roofline."),
        Stop(
          "哈瑪星鐵道文化園區|哈瑪星鉄道文化園区|Hamasen Railway Park", 22.6215, 120.2748,
          "找出草地裡的平行線。|芝生の平行線を探す。|Find parallel lines in the grass."),
        Stop(
          "哈瑪星台灣鐵道館前|哈瑪星台湾鉄道館前|Hamasen Railway Museum exterior", 22.6204, 120.2767,
          "找一個舊時代的符號。|昔の印を探す。|Spot a sign from another era."),
      ],
      [
        Stop(
          "萬年橋|萬年橋|Mannen Bridge", 35.6847, 139.7908,
          "觀察兩岸水色的不同。|両岸の水の色を比べる。|Compare the water on either bank."),
        Stop(
          "芭蕉紀念館前|芭蕉記念館前|Basho Museum exterior", 35.6868, 139.7914,
          "用三行寫下街景。|街並みを三行で書く。|Describe the street in three lines."),
        Stop(
          "東京都現代美術館前|東京都現代美術館前|Museum of Contemporary Art Tokyo exterior", 35.6798, 139.8083,
          "留意牆面與天空的比例。|壁と空の比率を見る。|Compare the wall to the sky."),
      ],
      [
        Stop(
          "大阪市役所前|大阪市役所前|Osaka City Hall exterior", 34.69374, 135.502,
          "觀察樹影落在哪裡。|木陰の形を眺める。|Trace a tree shadow."),
        Stop(
          "難波橋|難波橋|Naniwa Bridge", 34.6929, 135.5063,
          "找橋邊的獅子。|橋のライオンを探す。|Look for the bridge lions."),
        Stop(
          "東洋陶瓷美術館前|東洋陶磁美術館前|Museum of Oriental Ceramics exterior", 34.6933, 135.5051,
          "找一種像釉面的質地。|釉薬のような質感を探す。|Find a glaze-like texture."),
      ],
      [
        Stop("SUNSHINE SAKAE", 35.1699, 136.9073, "找一個圓形構圖。|円を使って撮る。|Frame a circle."),
        Stop(
          "久屋大通庭園|久屋大通庭園フラリエ|Hisaya-odori Garden Flarie", 35.1608, 136.9088,
          "找三種不同的綠。|緑を三色探す。|Find three shades of green."),
        Stop(
          "愛知藝術文化中心前|愛知芸術文化センター前|Aichi Arts Center exterior", 35.1711, 136.9123,
          "找出交錯的直線。|交わる直線を探す。|Find intersecting lines."),
      ],
    ]
    return stops + extra[id]
  }
  // 0 streets, 1 waterside/greenery, 2 culture. Optional admission allowance, not a ticket quote.
  var tags: [Int] {
    [
      [0, 2, 1, 2, 0, 2], [0, 1, 0, 0, 1, 2], [1, 1, 2, 1, 2, 2], [2, 0, 1, 0, 1, 2],
      [0, 0, 1, 0, 1, 2],
    ][id]
  }
  var allowance: [Int] {
    [
      [0, 0, 0, 0, 0, 200], [0, 0, 0, 0, 0, 200], [0, 0, 500, 0, 500, 1500], [0, 0, 0, 0, 0, 1500],
      [0, 1500, 0, 0, 0, 1500],
    ][id]
  }
}
struct Preferences: Codable {
  var minutes = 90
  var budget = 0
  var bike = false
  var offline = false
  struct Start: Codable {
    let lat, lon: Double
    init(_ point: CLLocation) {
      lat = (point.coordinate.latitude * 1000).rounded() / 1000
      lon = (point.coordinate.longitude * 1000).rounded() / 1000
    }
    var point: CLLocation { CLLocation(latitude: lat, longitude: lon) }
  }
  var start: Start?
  var calm = true
  var interest = 0
  var stay: Int { calm ? 12 : 8 }
  var topics: [String] { ["街景|街並み|Streets", "自然|自然|Nature", "文化|文化|Culture"] }
}
struct Plan: Codable {
  let prefs: Preferences
  let ids: [Int]
  let legs: [Leg]
  let ai: Bool
  var minutes: Int { legs.reduce(0) { $0 + $1.minutes } + prefs.stay * ids.count }
  var meters: Int { legs.reduce(0) { $0 + $1.meters } }
  var verified: Bool { legs.allSatisfy(\.verified) }
  struct Leg: Codable {
    let meters, minutes: Int
    let verified: Bool
  }
}
@Generable struct Choice {
  @Guide(description: "The zero-based option number from the list.")
  var option: Int
}
enum Planner {
  static func estimate(_ a: CLLocation, _ b: CLLocation, bike: Bool) -> Plan.Leg {
    let meters = Int(ceil(a.distance(from: b) * 1.35))
    return .init(
      meters: meters, minutes: max(1, Int(ceil(Double(meters) / (bike ? 180 : 68)))),
      verified: false)
  }
  static func options(_ r: Route, _ p: Preferences, origin: CLLocation, previous: Plan?, step: Int)
    -> [Plan]
  {
    let pool = r.pool
    let tags = r.tags
    let cost = r.allowance
    let kept = Array((previous?.ids ?? []).prefix(step))
    let excluded = previous?.ids[step]
    var scored: [(Int, Plan)] = []
    func extend(_ ids: [Int], _ legs: [Plan.Leg], _ last: CLLocation) {
      if ids.count == 3 {
        let plan = Plan(prefs: p, ids: ids, legs: legs, ai: false)
        guard plan.minutes <= p.minutes else { return }
        let score = ids.reduce(0) { total, i in
          total + (tags[i] == p.interest ? 35 : 0) + (p.calm && tags[i] == 1 ? 18 : 0)
            + (cost[i] > 0 ? 8 : 0)
        }
        scored.append(
          (
            score + Set(ids.map { tags[$0] }).count * (p.calm ? 3 : 18) - plan.meters
              / (p.calm ? 65 : 150) + Int.random(in: 0...8), plan
          ))
        return
      }
      for i in pool.indices where !ids.contains(i) && i != excluded {
        guard cost[i] + ids.reduce(0, { $0 + cost[$1] }) <= p.budget else { continue }
        let next = CLLocation(
          latitude: pool[i].location.latitude, longitude: pool[i].location.longitude)
        extend(ids + [i], legs + [estimate(last, next, bike: p.bike)], next)
      }
    }
    extend(kept, Array((previous?.legs ?? []).prefix(step)), origin)
    return scored.sorted { $0.0 > $1.0 }.map(\.1)
  }
  static func choose(_ candidates: [Plan], _ r: Route, _ p: Preferences) async throws -> Int {
    let pool = r.pool
    let rows = candidates.enumerated().map { i, plan in
      let names = plan.ids.map { Language.en(pool[$0].name) }.joined(separator: " > ")
      return "\(i): \(names), \(plan.minutes) min, \(plan.meters)m"
    }
    let prompt =
      "Choose the best ordered three-stop route in \(r.roman) for a \(p.calm ? "quiet relaxed":"varied adventurous") \(p.bike ? "bike ride":"walk") focused on \(Language.en(p.topics[p.interest])). Limit \(p.minutes) min. All options fit the budget. Return one option number.\n"
      + rows.joined(separator: "\n")
    return try await LanguageModelSession().respond(to: prompt, generating: Choice.self).content
      .option
  }
  static func directions(_ a: CLLocation, _ b: CLLocation, bike: Bool) async throws -> Plan.Leg? {
    let request = MKDirections.Request()
    request.source = MKMapItem(location: a, address: nil)
    request.destination = MKMapItem(location: b, address: nil)
    request.transportType = bike ? .cycling : .walking
    let service = MKDirections(request: request)
    let timeout = Task {
      try await Task.sleep(for: .seconds(5))
      service.cancel()
    }
    defer { timeout.cancel() }
    guard let route = try await service.calculate().routes.first else { return nil }
    return .init(
      meters: Int(ceil(route.distance)), minutes: max(1, Int(ceil(route.expectedTravelTime / 60))),
      verified: true)
  }
  static func make(
    _ r: Route, _ p: Preferences, origin: CLLocation, previous: Plan? = nil, step: Int = 0,
    offline: Bool = false
  ) async -> Plan? {
    let list = options(r, p, origin: origin, previous: previous, step: step)
    guard !list.isEmpty else { return nil }
    if offline { return list.first }
    let shortlist = Array(list.prefix(8))
    var choice: Int?
    if SystemLanguageModel.default.isAvailable, let n = try? await choose(shortlist, r, p),
      shortlist.indices.contains(n)
    {
      choice = n
    }
    let pool = r.pool
    var online = true
    for index in [choice ?? 0] + list.indices.filter({ $0 != (choice ?? 0) }).prefix(2) {
      let plan = list[index]
      var legs = plan.legs
      var start = origin
      var blocked = false
      for j in step..<3 {
        guard !Task.isCancelled else { return nil }
        let target = pool[plan.ids[j]].location
        let end = CLLocation(latitude: target.latitude, longitude: target.longitude)
        if online {
          do {
            guard let leg = try await directions(start, end, bike: p.bike) else {
              blocked = true
              break
            }
            legs[j] = leg
          } catch let e as MKError where e.code == .directionsNotFound {
            blocked = true
            break
          } catch { online = false }
        }
        start = end
      }
      let result = Plan(prefs: p, ids: plan.ids, legs: legs, ai: choice == index)
      if !blocked && result.minutes <= p.minutes { return result }
    }
    return nil
  }
}
