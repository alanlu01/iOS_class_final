import AuthenticationServices
import FoundationModels
import SwiftUI

struct Settings: View {
  @Binding var l: Language
  @Binding var owner: String
  @State private var failed = false
  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 18) {
        Text(l("設定", "設定", "Settings")).font(.largeTitle)
        Text("LANGUAGE").captionStyle()
        ForEach(Language.allCases, id: \.self) { item in
          Button {
            l = item
          } label: {
            HStack {
              Text(item.rawValue)
              Spacer()
              if l == item { Image(systemName: "checkmark") }
            }.frame(height: 38).contentShape(Rectangle())
          }.accessibilityIdentifier("lang" + item.locale.identifier)
        }
        Divider()
        Text(
          l(
            "手帳只存在這台裝置，訪客和登入帳號各自保存。", "手帳はこの端末にのみ、ゲストとアカウント別に保存します。",
            "Journals stay on this device, separately for guest and signed-in users."))
        if owner.isEmpty {
          SignInWithAppleButton(.signIn) { _ in
          } onCompletion: { result in
            if case .success(let auth) = result,
              let credential = auth.credential as? ASAuthorizationAppleIDCredential
            {
              owner = credential.user
              failed = false
            } else {
              failed = true
            }
          }.frame(height: 48).accessibilityIdentifier("appleLogin")
          if failed { Text(l("未登入，仍使用訪客模式。", "ゲストのままです。", "Continuing as a guest.")) }
        } else {
          Button(l("登出", "ログアウト", "Sign out")) { owner = "" }
        }
        Divider()
        Text("APPLE FOUNDATION MODELS").captionStyle()
        Text(
          available(l)
            ? l("可在裝置上整理筆記。", "端末上でメモを整理できます。", "On-device editing available.")
            : l(
              "此裝置或語言目前無法使用模型，可手動編輯。", "端末または言語が未対応です。手動で編集できます。",
              "Model unavailable for this device or language. Edit manually."))
        Divider()
        Text(l("封面攝影・縮圖", "表紙写真・縮小版", "Cover photos · resized")).captionStyle()
        ForEach(0..<5, id: \.self) { i in
          let info = credits[i]
          VStack(alignment: .leading) {
            Link(Language.en(Route.all[i].city) + " · " + info.0, destination: URL(string: info.1)!)
            Link(
              "CC " + info.2.uppercased().replacingOccurrences(of: "/", with: " "),
              destination: URL(string: "https://creativecommons.org/licenses/" + info.2 + "/")!)
          }
        }
      }.font(.subheadline).padding(22)
    }.page()
  }
}
func available(_ l: Language) -> Bool {
  SystemLanguageModel.default.isAvailable && SystemLanguageModel.default.supportsLocale(l.locale)
}
let credits = [
  (
    "Supanut Arunoprayote",
    "https://commons.wikimedia.org/wiki/File:Buildings_along_Dihua_Street_07.23_%286%29.jpg",
    "by/4.0"
  ),
  ("Anav Rin", "https://commons.wikimedia.org/wiki/File:Pier-2_Art_Center.jpg", "by/2.0"),
  ("Irina Gelbukh", "https://commons.wikimedia.org/wiki/File:Kiyosumi-1.JPG", "by-sa/3.0"),
  (
    "Mc681", "https://commons.wikimedia.org/wiki/File:Osaka_Central_Public_Hall_in_201409.JPG",
    "by-sa/4.0"
  ),
  ("Bariston", "https://commons.wikimedia.org/wiki/File:Nagoya_TV_Tower2.jpg", "by-sa/4.0"),
]
