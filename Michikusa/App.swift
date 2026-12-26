import MapKit
import SwiftData
import SwiftUI
import TipKit

let paper = Color(red: 0.977, green: 0.972, blue: 0.954)
let ink = Color(red: 0.19, green: 0.19, blue: 0.17)
let rust = Color(red: 0.51, green: 0.20, blue: 0.16)
extension View {
  func page() -> some View {
    self.frame(maxWidth: .infinity).background(paper.ignoresSafeArea()).foregroundStyle(ink)
  }
  func captionStyle() -> some View {
    self.font(.system(size: 11, weight: .medium, design: .monospaced)).tracking(1.3)
      .foregroundStyle(.secondary)
  }
}
struct Cover: View {
  let route: Route
  var height: CGFloat = 280
  var body: some View {
    GeometryReader { geo in
      Image(
        uiImage: UIImage(
          contentsOfFile: Bundle.main.bundleURL.appendingPathComponent(route.image).path)
          ?? UIImage()
      ).resizable().scaledToFill().frame(width: geo.size.width, height: height).saturation(0.77)
    }.frame(height: height).clipped().contentShape(Rectangle()).accessibilityHidden(true)
  }
}
struct ActionRow: View {
  let title: String
  init(_ title: String) { self.title = title }
  var body: some View {
    HStack {
      Text(title)
      Spacer()
      Image(systemName: "arrow.right")
    }
    .font(.body.weight(.medium)).padding(17).background(rust).foregroundStyle(.white).clipShape(
      .rect(cornerRadius: 3))
  }
}
@main struct MichikusaApp: App {
  init() { try? Tips.configure() }
  var body: some Scene {
    WindowGroup { Root().preferredColorScheme(.light).tint(rust) }
      .modelContainer(for: Walk.self)
  }
}
struct Root: View {
  @AppStorage("language") var l: Language = .zh
  @StateObject private var account = FirebaseAccount()
  var owner: String { account.owner }
  @AppStorage("city") var city = 0
  @Query(sort: \Walk.date, order: .reverse) var all: [Walk]
  @Environment(\.modelContext) var db
  @State var planning = false
  @State var pending: Walk?
  @State var selected: Walk?
  @State var tab = 0
  @State var showError = false
  var walks: [Walk] { all.filter { $0.owner == owner } }
  var current: Walk? { walks.first { !$0.finished && $0.city == city && $0.itinerary == nil } }
  var route: Route { Route.all[city] }
  var body: some View {
    TabView(selection: $tab) {
      Tab(l("散步", "散歩", "Walk"), systemImage: "figure.walk", value: 0) { home }
      Tab(l("地圖", "地図", "Map"), systemImage: "map", value: 1) {
        ScrollView {
          VStack(alignment: .leading, spacing: 18) {
            cities
            Text(l(route.title)).font(.title2)
            RouteMap(route: route, through: 2).frame(height: 320)
            Text(l(route.station)).foregroundStyle(rust)
            ForEach(route.stops) { s in
              Divider()
              Button {
                s.directions(l)
              } label: {
                HStack {
                  Text(l(s.name))
                  Spacer()
                  Image(systemName: "arrow.triangle.turn.up.right.diamond")
                }
              }
            }
            start
          }.padding(22)
        }.page()
      }
      Tab(l("手帳", "手帳", "Journal"), systemImage: "book.closed", value: 2) {
        ScrollView {
          LazyVStack(alignment: .leading, spacing: 24) {
            Text(l("散步手帳", "散歩の記録", "Journal")).font(.largeTitle)
            if walks.isEmpty {
              Text(l("走過的路，會收在這裡。", "散歩の記録がここに並びます。", "Your walks will appear here."))
                .foregroundStyle(.secondary)
              Button(l("選一條路線", "散歩を選ぶ", "Choose a walk")) { tab = 0 }
            }
            ForEach(walks) { w in
              Button {
                selected = w
              } label: {
                VStack(alignment: .leading, spacing: 9) {
                  PhotoCover(l: l, w: w, height: 172, thumbnail: true)
                  Text(w.title(l)).font(.title3)
                  HStack {
                    Text(w.date, format: .dateTime.year().month().day().hour().minute())
                    Spacer()
                    Text(w.finished ? l("已完成", "完了", "Complete") : "\(w.step) / \(w.count)")
                  }.font(.caption).foregroundStyle(.secondary)
                }
              }.buttonStyle(.plain).accessibilityIdentifier("journalItem")
            }
          }.frame(maxWidth: .infinity, alignment: .leading).padding(22)
        }.page()
      }
      Tab(l("我的", "設定", "Settings"), systemImage: "person", value: 3) {
        Settings(l: $l, account: account)
      }
    }
    .sheet(
      isPresented: $planning,
      onDismiss: {
        selected = pending
        pending = nil
      }
    ) {
      Drift(
        r: route, l: l,
        history: Array(
          Set(
            walks.filter { $0.city == city && $0.finished }.prefix(4).flatMap {
              $0.plan?.ids ?? [0, 1, 2]
            }))
      ) { plan in
        let w = Walk(city, owner: owner)
        do {
          try w.install(plan)
          db.insert(w)
          try db.save()
          pending = w
        } catch {
          db.rollback()
          showError = true
        }
        planning = false
      }
    }
    .fullScreenCover(item: $selected) { w in WalkPage(w: w, l: l) }
    .onChange(of: owner) {
      selected = nil
      pending = nil
      planning = false
    }
    .environment(\.locale, l.locale)
    .alert(l("無法儲存", "保存できません", "Could not save"), isPresented: $showError) { Button("OK") {} }
  }
  var cities: some View {
    HStack(spacing: 0) {
      ForEach(Route.all) { r in
        if r.id > 0 { Spacer(minLength: 2) }
        Button {
          city = r.id
        } label: {
          Text(l(r.city)).font(.subheadline).lineLimit(1).minimumScaleFactor(0.74)
            .foregroundStyle(city == r.id ? rust : ink).frame(height: 42)
            .overlay(alignment: .bottom) {
              if city == r.id { Rectangle().fill(rust).frame(height: 1.5) }
            }
        }.accessibilityIdentifier("city\(r.id)")
      }
    }
  }
  var home: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 0) {
        HStack(alignment: .firstTextBaseline) {
          Text("道 草").font(.custom("HiraMinProN-W6", size: 31))
          Text("MICHIKUSA").captionStyle()
          Spacer()
          Button {
            city = Route.all.filter { $0.id != city }.randomElement()!.id
          } label: {
            Image(systemName: "shuffle").frame(width: 44, height: 44)
          }.accessibilityLabel(l("隨機城市", "街をシャッフル", "Shuffle cities"))
        }.padding(.top, 12)
        cities.padding(.vertical, 12)
        Cover(route: route, height: 272).allowsHitTesting(false)
        HStack {
          Text(route.roman)
          Spacer()
          Text(String(format: "Nº  %02d / 05", city + 1))
        }.captionStyle().padding(.vertical, 18)
        Text(l(route.title)).font(.custom("HiraMinProN-W6", size: 27, relativeTo: .title)).tracking(
          1)
        Text(l(route.detail)).font(.subheadline).lineSpacing(5).foregroundStyle(.secondary).padding(
          .vertical, 12)
        Divider()
        HStack {
          Label(l(route.station), systemImage: "tram")
          Spacer()
          Text("\(route.minutes) " + l("分鐘", "分", "min") + "   ·   3 " + l("站", "か所", "stops"))
        }.font(.subheadline).padding(.vertical, 17)
        Button {
          planning = true
        } label: {
          ActionRow(l("隨興漂流", "気ままな散歩", "Plan a drift"))
        }.accessibilityIdentifier("drift")
        if let active = walks.first(where: {
          !$0.finished && $0.city == city && $0.itinerary != nil
        }) {
          Button(l("繼續上次漂流", "前回の散歩を続ける", "Resume drift")) { selected = active }.padding(.top, 14)
            .accessibilityIdentifier("resumeDrift")
        }
        start.padding(.top, 12)
      }.padding(.horizontal, 22).padding(.bottom, 24)
    }.page()
  }
  var start: some View {
    Button {
      if let current {
        selected = current
        return
      }
      let w = Walk(city, owner: owner)
      db.insert(w)
      do {
        try db.save()
        selected = w
      } catch {
        db.rollback()
        showError = true
      }
    } label: {
      Label(
        current == nil
          ? l("走精選路線", "定番コースを歩く", "Walk featured route")
          : l("繼續精選路線", "定番コースを続ける", "Resume featured walk"), systemImage: "book"
      ).frame(maxWidth: .infinity, minHeight: 44)
    }.accessibilityIdentifier("begin")
  }
}
struct RouteMap: View {
  @AppStorage("language") var l: Language = .zh
  let route: Route
  let through: Int
  var body: some View {
    Map {
      ForEach(route.stops.prefix(through + 1)) { s in
        Marker(l(s.name), coordinate: s.location).tint(rust)
      }
    }.id(route.stops[through].id).mapStyle(.standard(elevation: .flat, emphasis: .muted))
  }
}
