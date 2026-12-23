import MapKit
import SwiftData
import SwiftUI

enum Language: String, CaseIterable {
  case zh = "繁體中文"
  case ja = "日本語"
  case en = "English"
  var locale: Locale { Locale(identifier: self == .zh ? "zh-Hant" : self == .ja ? "ja" : "en") }
  func callAsFunction(_ zh: String, _ ja: String, _ en: String) -> String {
    switch self {
    case .zh: zh
    case .ja: ja
    case .en: en
    }
  }
  func callAsFunction(_ value: String) -> String {
    let parts = value.components(separatedBy: "|")
    return parts.count == 3 ? self(parts[0], parts[1], parts[2]) : value
  }
}
struct Stop: Identifiable {
  let name: String
  let location: CLLocationCoordinate2D
  let observation: String
  var id: String { name }
  init(_ name: String, _ lat: Double, _ lon: Double, _ observation: String) {
    self.name = name
    location = .init(latitude: lat, longitude: lon)
    self.observation = observation
  }
  func directions(_ l: Language, bike: Bool = false) {
    let item = MKMapItem(
      location: CLLocation(latitude: location.latitude, longitude: location.longitude), address: nil
    )
    item.name = l(name)
    item.openInMaps(launchOptions: [
      MKLaunchOptionsDirectionsModeKey: bike
        ? MKLaunchOptionsDirectionsModeCycling : MKLaunchOptionsDirectionsModeWalking
    ])
  }
}
struct Route: Identifiable {
  let id: Int
  let city, station, title, detail: String
  let minutes: Int
  let stops: [Stop]
  var image: String { "city\(id).jpg" }
  var roman: String { Language.en(city).uppercased() }
  static let all = [
    Route(
      id: 0, city: "台北|台北|Taipei", station: "G13 北門|G13 北門|G13 Beimen",
      title: "從布市走到河邊|布市場から川辺へ|From cloth stalls to the river",
      detail:
        "從永樂市場沿著騎樓走，穿過迪化街，在碼頭等一班船。|永楽市場から軒下を歩き、迪化街を抜けて船を待つ。|Follow the arcades of Dihua Street from the fabric market to the wharf.",
      minutes: 90,
      stops: [
        Stop(
          "永樂市場|永楽市場|Yongle Market", 25.05499, 121.51009,
          "挑一塊想帶回家的花布，記下它的顏色。|持ち帰りたい布を一枚選び、色を書き留める。|Pick a fabric you would take home. Note its colors."
        ),
        Stop(
          "台北霞海城隍廟|台北霞海城隍廟|Xia Hai City God Temple", 25.05562, 121.51015,
          "站在騎樓下，聽一分鐘街上的聲音。|軒下で一分間、通りの音に耳を澄ます。|Listen to the street for one minute under the arcade."
        ),
        Stop(
          "大稻埕碼頭|大稲埕埠頭|Dadaocheng Wharf", 25.05665, 121.50734,
          "拍下河面上最亮的一小塊光。|川面の一番明るいところを一枚。|Photograph the brightest patch of water."),
      ]),
    Route(
      id: 1, city: "高雄|高雄|Kaohsiung", station: "O2 鹽埕埔|O2 塩埕埔|O2 Yanchengpu",
      title: "港邊的舊倉庫|港の古い倉庫|Warehouses by the harbor",
      detail:
        "從鹽埕的倉庫群出發，循著鐵軌散步到海風裡。|塩埕の倉庫街から線路に沿って、潮風の中へ。|Follow the old rails from the warehouses toward the sea breeze.",
      minutes: 75,
      stops: [
        Stop(
          "駁二大勇倉庫群|駁二大勇倉庫群|Dayong Warehouses", 22.62024, 120.28173,
          "找一扇留下舊漆的門。|古い塗装が残る扉を探す。|Look for old paint on a door."),
        Stop(
          "大港橋|大港橋|Great Harbor Bridge", 22.61856, 120.28208,
          "從橋邊數一數停泊的船。|橋のそばで船を数える。|Count the boats beside the bridge."),
        Stop(
          "駁二大義倉庫群|駁二大義倉庫群|Dayi Warehouses", 22.61798, 120.28436,
          "記下海風帶來的味道。|潮風が運ぶ匂いを記す。|What scent does the breeze carry?"),
      ]),
    Route(
      id: 2, city: "東京|東京|Tokyo", station: "Z11 清澄白河|Z11 清澄白河|Z11 Kiyosumi-shirakawa",
      title: "清澄白河的午後|清澄白河の午後|An afternoon in Kiyosumi",
      detail:
        "穿過公園的樹蔭，沿庭園外牆走進深川的老街。|木陰を抜け、庭園の塀に沿って深川の商店街へ。|Walk through the shade and along the garden wall into Fukagawa.",
      minutes: 90,
      stops: [
        Stop(
          "清澄公園|清澄公園|Kiyosumi Park", 35.68199, 139.79508,
          "找一張樹下的長椅，坐一會。|木陰のベンチでひと休み。|Pause on a shaded bench."),
        Stop(
          "清澄庭園入口|清澄庭園入口|Kiyosumi Gardens entrance", 35.68138, 139.79713,
          "拍下圍牆的影子。入園另收費。|塀の影を撮る。入園は有料。|Frame the wall’s shadow. Garden admission costs extra."),
        Stop(
          "深川江戶資料館前|深川江戸資料館前|Fukagawa Edo Museum exterior", 35.68162, 139.80002,
          "在附近找一塊手寫招牌。|近くで手書きの看板を探す。|Find a handwritten sign nearby."),
      ]),
    Route(
      id: 3, city: "大阪|大阪|Osaka", station: "M17 淀屋橋|M17 淀屋橋|M17 Yodoyabashi",
      title: "中之島的紅磚|中之島の赤レンガ|Red brick on Nakanoshima",
      detail:
        "沿河往東，從石柱、紅磚一路走到兩條河之間的花園。|川沿いに東へ。石柱と赤レンガを抜け、二つの川に挟まれた庭へ。|Head east past stone columns and red brick to a garden between two rivers.",
      minutes: 60,
      stops: [
        Stop(
          "中之島圖書館|中之島図書館|Nakanoshima Library", 34.69347, 135.50272,
          "抬頭看石柱頂端的花紋。|柱の上の模様を見上げる。|Trace the carvings above the columns."),
        Stop(
          "大阪市中央公會堂|大阪市中央公会堂|Osaka Central Public Hall", 34.69351, 135.50424,
          "找兩種不同的磚紅色。|赤レンガの色の違いを探す。|Find two shades of brick red."),
        Stop(
          "中之島玫瑰園|中之島バラ園|Nakanoshima Rose Garden", 34.69217, 135.5075,
          "選一側河岸，畫面裡留一座橋。|片方の岸を選び、橋を一つ入れて撮る。|Frame a bridge from either bank."),
      ]),
    Route(
      id: 4, city: "名古屋|名古屋|Nagoya", station: "H10 榮|H10 栄|H10 Sakae",
      title: "榮町的天際線|栄の空を歩く|Above the streets of Sakae",
      detail:
        "從玻璃屋頂走到電視塔，再沿著久屋大通往北散步。|ガラスの屋根からテレビ塔へ。久屋大通を北へ歩く。|From a glass roof to the TV tower, follow Hisaya Odori north.",
      minutes: 60,
      stops: [
        Stop(
          "綠洲 21|オアシス21|Oasis 21", 35.17122, 136.91086,
          "找出玻璃裡的另一片天空。|ガラスに映る空を探す。|Find the sky reflected in glass."),
        Stop(
          "中部電力 MIRAI TOWER|中部電力 MIRAI TOWER|Chubu Electric Power MIRAI TOWER", 35.17235, 136.90898,
          "試著只拍塔的一角。|塔の一部だけを撮る。|Photograph just a fragment of the tower."),
        Stop(
          "久屋大通公園 北側|久屋大通公園 北側|Hisaya Odori Park North", 35.17532, 136.90815,
          "回頭看塔現在有多高。|振り返って塔の高さを見比べる。|Look back. How tall does the tower seem now?"),
      ]),
  ]
}

@Model final class Walk {
  var owner: String
  var city: Int
  var date = Date()
  var step = 0
  var notes = ["", "", ""]
  @Attribute(.externalStorage) var photos: [Data] = [Data(), Data(), Data()]
  var summary = ""
  var customTitle: String?
  var coverKey: String?
  var layout: Int?
  var times: [Date]?
  var trail: Data?
  @Attribute(.externalStorage) var extras: [Data]?
  var itinerary: Data?
  var count: Int { plan?.ids.count ?? 3 }
  func install(_ value: Plan) throws {
    itinerary = try JSONEncoder().encode(value)
    if notes.count < count {
      notes += Array(repeating: "", count: count - notes.count)
      photos += Array(repeating: Data(), count: count - photos.count)
    }
  }
  func gallery(_ i: Int) -> [Data] {
    ([photos[i]] + Array((extras ?? []).dropFirst(i * 3).prefix(3))).filter { !$0.isEmpty }
  }
  func storePhotos(_ images: [Data], _ i: Int) {
    photos[i] = images.first ?? Data()
    var more = extras ?? Array(repeating: Data(), count: count * 3)
    for j in 0..<3 { more[i * 3 + j] = images.count > j + 1 ? images[j + 1] : Data() }
    extras = more
  }
  func title(_ l: Language) -> String {
    if let customTitle, !customTitle.isEmpty { return customTitle }
    if plan != nil { return l(route.city) + " · " + l(route.stops[0].name) }
    return l(route.title)
  }
  var cover: Data? {
    if let key = coverKey?.split(separator: "-").compactMap({ Int($0) }), key.count == 2,
      key[0] < count, gallery(key[0]).indices.contains(key[1])
    {
      return gallery(key[0])[key[1]]
    }
    return photos.first { !$0.isEmpty }
  }
  var plan: Plan? {
    guard let itinerary else { return nil }
    return try? JSONDecoder().decode(Plan.self, from: itinerary)
  }
  var route: Route {
    let r = Route.all[city]
    guard let plan else { return r }
    let pool = r.pool
    return Route(
      id: city, city: r.city, station: r.station,
      title: "城市漂流・" + Language.zh(r.city) + "|街歩き・" + Language.ja(r.city) + "|Drift through "
        + Language.en(r.city), detail: "", minutes: plan.minutes, stops: plan.ids.map { pool[$0] })
  }
  var finished: Bool { step >= route.stops.count }
  init(_ city: Int, owner: String) {
    self.city = city
    self.owner = owner
  }
}
