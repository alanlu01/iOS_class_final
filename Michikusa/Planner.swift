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
    return stops + extra[id] + catalog.places.enumerated().map { $0.element.stop($0.offset) }
  }
  // 0 streets, 1 waterside/greenery, 2 culture. Optional admission allowance, not a ticket quote.
  var tags: [Int] {
    [
      [0, 2, 1, 2, 0, 2], [0, 1, 0, 0, 1, 2], [1, 1, 2, 1, 2, 2], [2, 0, 1, 0, 1, 2],
      [0, 0, 1, 0, 1, 2],
    ][id] + catalog.places.map(\.tag)
  }
  var allowance: [Int] {
    [
      [0, 0, 0, 0, 0, 200], [0, 0, 0, 0, 0, 200], [0, 0, 500, 0, 500, 1500], [0, 0, 0, 0, 0, 1500],
      [0, 1500, 0, 0, 0, 1500],
    ][id] + Array(repeating: 0, count: catalog.places.count)
  }
  var catalog: CityBook { CityBook.all[id] }
}
struct CityBook: Decodable {
  let stations, places: [Place]
  static let all: [CityBook] = {
    let url =
      Bundle.main.url(forResource: "Places", withExtension: "json")
      ?? URL(fileURLWithPath: "Michikusa/Places.json")
    guard let data = try? Data(contentsOf: url),
      let result = try? JSONDecoder().decode([CityBook].self, from: data), result.count == 5
    else { return Array(repeating: CityBook(stations: [], places: []), count: 5) }
    return result
  }()
  struct Place: Codable {
    let name: String
    let lat, lon: Double
    let tag: Int
    var point: CLLocation { CLLocation(latitude: lat, longitude: lon) }
    func stop(_ i: Int) -> Stop {
      let prompts = [
        [
          "找一塊手寫招牌，記下字的顏色。|手書き看板の文字の色を記す。|Find a hand-painted sign and note the ink color.",
          "聽一會兒街聲，哪個聲音最近？|一番近い街の音は？|Which street sound feels closest?",
          "從街角拍下光和影的交界。|街角で光と影の境目を撮る。|Frame the edge of a shadow.",
        ],
        [
          "用兩種綠色填滿畫面。|二つの緑を一枚に。|Frame two shades of green.",
          "找一處風經過的痕跡。|風の跡を探す。|Find a trace of the wind.",
          "記下此刻天空的顏色。|今の空の色を記す。|Name the color of the sky.",
        ],
        [
          "從外牆找一個重複的圖案。|外壁に繰り返す模様を探す。|Find a repeating motif on the facade.",
          "留意入口的材質與紋理。|入口の素材と質感を観察。|Notice the textures at the entrance.",
          "想像寄一張明信片，你會拍哪個角度？|絵葉書にするならどの角度？|Choose a postcard view.",
        ],
      ]
      return Stop(name, lat, lon, prompts[tag][i % 3])
    }
  }
}
struct Preferences: Codable {
  var count: Int?
  var stationName: String?
  var visited: [Int]?
  var number: Int {
    min(8, max(2, count ?? (minutes <= 60 ? 2 : minutes <= 90 ? 3 : minutes <= 120 ? 5 : 8)))
  }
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
    let n = previous?.ids.count ?? p.number
    let recent = Set(p.visited ?? [])
    let points = pool.map {
      CLLocation(latitude: $0.location.latitude, longitude: $0.location.longitude)
    }
    struct Path {
      var ids: [Int], legs: [Plan.Leg], score: Int, spent: Int, time: Int
    }
    let past = Array((previous?.legs ?? []).prefix(step))
    var beam = [
      Path(
        ids: kept, legs: past, score: 0, spent: kept.reduce(0) { $0 + cost[$1] },
        time: past.reduce(n * p.stay) { $0 + $1.minutes })
    ]
    for depth in step..<n {
      var next: [Path] = []
      for path in beam {
        let last = depth == step ? origin : points[path.ids.last!]
        for i in pool.indices
        where !path.ids.contains(i) && i != excluded && path.spent + cost[i] <= p.budget {
          let leg = estimate(last, points[i], bike: p.bike)
          guard path.time + leg.minutes + n - depth - 1 <= p.minutes else { continue }
          var score =
            path.score + (tags[i] == p.interest ? 22 : 0) + (p.calm && tags[i] == 1 ? 9 : 0)
          if !p.calm && !path.ids.contains(where: { tags[$0] == tags[i] }) { score += 15 }
          score -= recent.contains(i) ? 65 : 0
          score -= leg.meters / (p.bike ? 85 : 48)
          score += Int.random(in: 0...10)
          next.append(
            Path(
              ids: path.ids + [i], legs: path.legs + [leg], score: score,
              spent: path.spent + cost[i], time: path.time + leg.minutes))
        }
      }
      var seen = Set<[Int]>()
      beam = []
      // Reserve short prefixes so an attractive detour cannot crowd out all feasible completions.
      if depth < n - 1 {
        for item in next.sorted(by: { $0.time < $1.time }) {
          let key = item.ids.sorted() + [item.ids.last!]
          if seen.insert(key).inserted { beam.append(item) }
          if beam.count == 8 { break }
        }
      }
      for item in next.sorted(by: { $0.score > $1.score }) {
        let key = item.ids.sorted() + (depth == n - 1 ? [] : [item.ids.last!])
        if seen.insert(key).inserted { beam.append(item) }
        if beam.count == 40 { break }
      }
      if beam.isEmpty { return [] }
    }
    return beam.map { Plan(prefs: p, ids: $0.ids, legs: $0.legs, ai: false) }
  }
  static func choose(_ candidates: [Plan], _ r: Route, _ p: Preferences) async throws -> Int {
    let pool = r.pool
    let rows = candidates.enumerated().map { i, plan in
      let names = plan.ids.map { Language.en(pool[$0].name) }.joined(separator: " > ")
      return "\(i): \(names), \(plan.minutes) min, \(plan.meters)m"
    }
    let prompt =
      "Choose the best ordered \(candidates[0].ids.count)-stop route in \(r.roman) for a \(p.calm ? "quiet relaxed":"varied adventurous") \(p.bike ? "bike ride":"walk") focused on \(Language.en(p.topics[p.interest])). Limit \(p.minutes) min. All options fit the budget. Return one option number.\n"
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
      for j in step..<plan.ids.count {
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
