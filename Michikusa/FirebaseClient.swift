import FirebaseCore

// Public iOS client identifiers only. No admin credentials.
enum FirebaseClient {
  static func configure(emulated: Bool) {
    guard FirebaseApp.app() == nil else { return }
    let options = FirebaseOptions(
      googleAppID: emulated
        ? "1:123456789:ios:abcdef0123456789" : "1:336348053777:ios:638919df76f1a024698cb0",
      gcmSenderID: emulated ? "123456789" : "336348053777")
    options.projectID = emulated ? "demo-michikusa" : "michikusa-1a783"
    options.apiKey = emulated ? "demo-key" : "AIzaSyAVfSN8E8QTu1payjTHlCiyD4o_BRXHdxs"
    FirebaseApp.configure(options: options)
  }
}
