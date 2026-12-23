import UIKit

enum JournalPDF {
  static func write(_ w: Walk, _ l: Language) throws -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(
      "Michikusa-\(UUID().uuidString).pdf")
    let bounds = CGRect(x: 0, y: 0, width: 595, height: 842)
    let route = w.route
    try UIGraphicsPDFRenderer(bounds: bounds).writePDF(to: url) { ctx in
      let accent = UIColor(red: 0.51, green: 0.20, blue: 0.16, alpha: 1)
      var page = 0
      var y: CGFloat = 90
      func begin() {
        ctx.beginPage()
        page += 1
        y = 90
        UIColor(red: 0.98, green: 0.97, blue: 0.95, alpha: 1).setFill()
        UIRectFill(bounds)
        let attr: [NSAttributedString.Key: Any] = [
          .font: UIFont.monospacedSystemFont(ofSize: 12, weight: .medium), .foregroundColor: accent,
        ]
        ("MICHIKUSA   /   " + route.roman).draw(at: CGPoint(x: 44, y: 38), withAttributes: attr)
        String(format: "%02d", page).draw(at: CGPoint(x: 530, y: 38), withAttributes: attr)
        accent.setFill()
        UIRectFill(CGRect(x: 44, y: 65, width: 507, height: 0.6))
      }
      func paragraph(_ value: String, _ size: CGFloat) {
        guard !value.isEmpty else { return }
        let para = NSMutableParagraphStyle()
        para.lineSpacing = 6
        let storage = NSTextStorage(
          string: value,
          attributes: [
            .font: UIFont.systemFont(ofSize: size, weight: size > 20 ? .medium : .regular),
            .paragraphStyle: para, .foregroundColor: UIColor.darkGray,
          ])
        let layout = NSLayoutManager()
        storage.addLayoutManager(layout)
        var end = 0
        while end < layout.numberOfGlyphs {
          if y > 745 { begin() }
          let box = NSTextContainer(size: CGSize(width: 507, height: 792 - y))
          box.lineFragmentPadding = 0
          layout.addTextContainer(box)
          let range = layout.glyphRange(for: box)
          guard range.length > 0 else { break }
          layout.drawGlyphs(forGlyphRange: range, at: CGPoint(x: 44, y: y))
          y += layout.usedRect(for: box).height + 20
          end = NSMaxRange(range)
          if end < layout.numberOfGlyphs { begin() }
        }
      }
      func photo(_ data: Data, _ height: CGFloat) {
        guard let image = UIImage(data: data) else { return }
        let scale = min(507 / image.size.width, height / image.size.height)
        let h = image.size.height * scale
        if y + h > 792 { begin() }
        image.draw(in: CGRect(x: 44, y: y, width: image.size.width * scale, height: h))
        y += h + 16
      }
      begin()
      paragraph(w.title(l), 32)
      paragraph(w.date.formatted(.dateTime.year().month().day().locale(l.locale)), 14)
      if let cover = w.cover { photo(cover, 350) }
      paragraph(route.stops.map { l($0.name) }.joined(separator: "   ·   "), 17)
      paragraph(w.summary, 17)
      for i in route.stops.indices {
        begin()
        paragraph(String(format: "%02d   ", i + 1) + l(route.stops[i].name), 26)
        if let times = w.times, times.count == w.count {
          paragraph(times[i].formatted(date: .omitted, time: .shortened), 14)
        }
        let photos = w.gallery(i)
        if photos.isEmpty && w.notes[i].isEmpty { paragraph(l(route.stops[i].observation), 16) }
        for image in photos { photo(image, w.layout == 1 ? 460 : w.layout == 2 ? 150 : 265) }
        paragraph(w.notes[i], 17)
      }
    }
    return url
  }
}
