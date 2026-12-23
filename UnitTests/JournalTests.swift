import PDFKit
import SwiftData
import XCTest

@testable import Michikusa

final class JournalTests: XCTestCase {
  @MainActor func testStopScenes() {
    let stops = Route.all.flatMap { $0.pool }
    XCTAssertEqual(stops.count, 260)
    XCTAssertEqual(Set(stops.map { $0.coordinates }).count, stops.count)
    for r in Route.all {
      XCTAssertEqual(Set(r.pool.map { $0.id }).count, r.pool.count)
    }
  }

  @MainActor func testAlbumAndPages() throws {
    let db = try ModelContainer(
      for: Walk.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let w = Walk(0, owner: "testing")
    db.mainContext.insert(w)
    var p = Preferences()
    p.minutes = 180
    let r = Route.all[0]
    let plan = try XCTUnwrap(Planner.options(r, p, origin: r.origin, previous: nil, step: 0).first)
    try w.install(plan)
    XCTAssertEqual(w.count, 8)
    let images = try (0..<4).map { i in
      try Data(
        contentsOf: XCTUnwrap(Bundle.main.url(forResource: "city\(i)", withExtension: "jpg")))
    }
    w.storePhotos(images, 7)
    w.coverKey = "7-2"
    w.notes[7] = String(repeating: "在公園散步。青い空。A walk. ", count: 220) + "LastWord"
    w.step = 8
    try db.mainContext.save()
    let read = ModelContext(db)
    let saved = try XCTUnwrap(read.fetch(FetchDescriptor<Walk>()).first)
    XCTAssertEqual(saved.gallery(7).count, 4)
    XCTAssertEqual(saved.cover, images[2])
    let file = try JournalPDF.write(saved, .zh)
    defer { try? FileManager.default.removeItem(at: file) }
    let doc = try XCTUnwrap(PDFDocument(url: file))
    XCTAssertGreaterThan(doc.pageCount, 9)
    XCTAssertTrue(doc.string?.contains("LastWord") == true)
    let attachment = XCTAttachment(contentsOfFile: file)
    attachment.name = "Album.pdf"
    attachment.lifetime = .keepAlways
    add(attachment)
  }
  @MainActor func testLegacyAndNewRoutes() throws {
    let w = Walk(2, owner: "guest")
    w.itinerary = Data(
      #"{"prefs":{"minutes":90,"budget":0,"bike":false,"offline":true,"calm":true,"interest":0},"ids":[0,1,2],"legs":[{"meters":40,"minutes":1,"verified":true},{"meters":40,"minutes":1,"verified":true},{"meters":40,"minutes":1,"verified":true}],"ai":false}"#
        .utf8)
    XCTAssertNotNil(w.plan)
    XCTAssertEqual(w.route.stops.map(\.name), Route.all[2].stops.map(\.name))
    for r in Route.all {
      XCTAssertGreaterThanOrEqual(r.pool.count, 50)
      var p = Preferences()
      p.minutes = 180
      for count in 2...8 {
        p.count = count
        let route = try XCTUnwrap(
          Planner.options(r, p, origin: r.origin, previous: nil, step: 0).first)
        XCTAssertEqual(route.ids.count, count)
      }
      p.count = 3
      let old = try XCTUnwrap(Planner.options(r, p, origin: r.origin, previous: nil, step: 0).first)
      p.visited = old.ids
      let new = try XCTUnwrap(Planner.options(r, p, origin: r.origin, previous: nil, step: 0).first)
      XCTAssertNotEqual(Set(new.ids), Set(old.ids))
    }
  }
}
