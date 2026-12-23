import MapKit

@main struct Check {
  static func main() async throws {
    for r in Route.all {
      precondition(r.pool.count >= 50 && Set(r.pool.map(\.id)).count == r.pool.count)
      for point in [r.origin] + r.catalog.stations.map(\.point) {
        var settings = Preferences()
        settings.minutes = 180
        let list = Planner.options(r, settings, origin: point, previous: nil, step: 0)
        precondition(!list.isEmpty)
        precondition(Set(list.map { $0.ids.sorted() }).count == list.count)
        for plan in list { precondition(plan.ids.count == 8 && plan.minutes <= 180) }
      }
      var p = Preferences()
      for mins in [60, 90, 120, 180] {
        p.minutes = mins
        for bike in [true, false] {
          p.bike = bike
          for topic in 0...2 {
            p.interest = topic
            let options = Planner.options(r, p, origin: r.origin, previous: nil, step: 0)
            precondition(!options.isEmpty)
            for o in options {
              precondition(
                o.minutes <= mins && Set(o.ids).count == p.number
                  && o.ids.allSatisfy { r.allowance[$0] == 0 })
            }
            let first = options[0]
            for step in first.ids.indices {
              let origin = step == 0 ? r.origin.coordinate : r.pool[first.ids[step - 1]].location
              let new = Planner.options(
                r, p, origin: CLLocation(latitude: origin.latitude, longitude: origin.longitude),
                previous: first, step: step)
              for alt in new {
                precondition(
                  alt.ids.prefix(step) == first.ids.prefix(step)
                    && !alt.ids.contains(first.ids[step]))
              }
            }
          }
        }
      }
      let start = Preferences.Start(r.origin)
      p.start = start
      p.count = 3
      p.budget = r.id < 2 ? 500 : 1500
      p.calm = false
      let paid = Planner.options(r, p, origin: start.point, previous: nil, step: 0)
      precondition(!paid.isEmpty)
      let paidIndex = r.allowance.firstIndex(where: { $0 > 0 })!
      let target = r.pool[paidIndex].location
      var visit = p
      visit.count = 2
      visit.interest = r.tags[paidIndex]
      let nearby = Planner.options(
        r, visit, origin: CLLocation(latitude: target.latitude, longitude: target.longitude),
        previous: nil, step: 0)
      precondition(nearby.contains { $0.ids.contains(paidIndex) })
      for option in paid {
        precondition(option.ids.reduce(0) { $0 + r.allowance[$1] } <= p.budget)
        let saved = try JSONEncoder().encode(option)
        let decoded = try JSONDecoder().decode(Plan.self, from: saved)
        precondition(decoded.ids == option.ids && decoded.prefs.start?.lat == start.lat)
      }
      p.minutes = 1
      precondition(Planner.options(r, p, origin: r.origin, previous: nil, step: 0).isEmpty)
      print(r.roman, "OK")
    }
    guard CommandLine.arguments.contains("--live") else { return }
    let r = Route.all[0]
    let p = Preferences()
    let result = await Planner.make(r, p, origin: r.origin)
    print("Live", result as Any)
  }
}
