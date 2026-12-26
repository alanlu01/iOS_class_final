import FirebaseAuth
import SwiftUI

@MainActor final class FirebaseAccount: ObservableObject {
  enum Action { case login, register, reset }
  @Published private(set) var user: FirebaseAuth.User?
  private let auth: Auth
  private var listener: AuthStateDidChangeListenerHandle?
  private var testOwner: String?
  let emulator: Bool

  var owner: String {
    if let testOwner { return testOwner }
    guard let user else { return "" }
    return (emulator ? "emulator/" : "firebase/") + user.uid
  }

  init() {
    #if DEBUG && targetEnvironment(simulator)
      let args = ProcessInfo.processInfo.arguments
      emulator = args.contains("-authEmulator") || args.contains("-owner")
      if let i = args.firstIndex(of: "-owner"), i + 1 < args.count {
        testOwner = "test/" + args[i + 1]
      }
    #else
      emulator = false
    #endif
    FirebaseClient.configure(emulated: emulator)
    auth = Auth.auth()
    if emulator { auth.useEmulator(withHost: "127.0.0.1", port: 9099) }
    if testOwner != nil { try? auth.signOut() }
    user = auth.currentUser
    listener = auth.addStateDidChangeListener { [weak self] _, user in
      self?.user = user
    }
  }

  func logout() throws {
    try auth.signOut()
    user = nil
  }

  func submit(_ action: Action, email: String, password: String, language: Language) async throws {
    let address = email.trimmingCharacters(in: .whitespacesAndNewlines)
    auth.languageCode = language("zh-TW", "ja", "en")
    switch action {
    case .login:
      user = try await auth.signIn(withEmail: address, password: password).user
    case .register:
      user = try await auth.createUser(withEmail: address, password: password).user
    case .reset:
      do { try await auth.sendPasswordReset(withEmail: address) } catch
        where (error as NSError).code == AuthErrorCode.userNotFound.rawValue
      { return }
    }
  }
}

struct AccountPanel: View {
  @ObservedObject var account: FirebaseAccount
  let l: Language
  @State private var email = ""
  @State private var password = ""
  @State private var action = FirebaseAccount.Action.login
  @State private var busy = false
  @State private var message = ""
  @FocusState private var focused: Bool

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      if let user = account.user {
        Label(user.email ?? "", systemImage: "person.crop.circle").accessibilityIdentifier(
          "activeEmail")
        Button(l("登出", "ログアウト", "Sign out")) {
          do {
            try account.logout()
            message = ""
          } catch { message = l("登出失敗，請重試。", "もう一度お試しください。", "Could not sign out. Try again.") }
        }.accessibilityIdentifier("logout")
      } else {
        Picker(l("帳號", "アカウント", "Account"), selection: $action) {
          Text(l("登入", "ログイン", "Sign in")).tag(FirebaseAccount.Action.login)
          Text(l("註冊", "新規登録", "Register")).tag(FirebaseAccount.Action.register)
        }.pickerStyle(.segmented).onChange(of: action) {
          message = ""
          password = ""
        }
        TextField(l("電子郵件", "メールアドレス", "Email"), text: $email)
          .textContentType(.username).keyboardType(.emailAddress)
          .textInputAutocapitalization(
            .never
          )
          .autocorrectionDisabled().padding(12).background(.white).accessibilityIdentifier("email")
        SecureField(l("密碼（至少 6 個字元）", "パスワード（6文字以上）", "Password (6+ characters)"), text: $password)
          // Avoid the system password generator sheet during emulator tests.
          .textContentType(
            action == .register && !account.emulator ? .newPassword : .password
          )
          .padding(12).background(.white).accessibilityIdentifier("password")
          .onSubmit { submit(action) }
        Button {
          submit(action)
        } label: {
          if busy {
            ProgressView().frame(maxWidth: .infinity, minHeight: 48)
          } else {
            ActionRow(
              action == .register
                ? l("建立帳號", "アカウントを作成", "Create account")
                : l("登入手帳", "ログインする", "Sign in to journal")
            ).foregroundStyle(.white)
          }
        }.accessibilityIdentifier("authenticate")
        Button(l("忘記密碼？寄送重設信", "パスワードを再設定", "Send password reset email")) {
          submit(.reset)
        }.accessibilityIdentifier("resetPassword")
      }
      if !message.isEmpty {
        Text(message).foregroundStyle(rust).accessibilityIdentifier("authMessage")
      }
    }.focused($focused).disabled(busy).onDisappear {
      password = ""
      message = ""
    }
  }

  private func submit(_ mode: FirebaseAccount.Action) {
    guard !busy else { return }
    focused = false
    guard email.contains("@") else {
      message = l("請輸入電子郵件。", "メールアドレスを入力してください。", "Enter your email.")
      return
    }
    guard mode == .reset || password.count >= 6 else {
      message = l("密碼至少 6 個字元。", "パスワードは6文字以上です。", "Use at least six characters.")
      return
    }
    busy = true
    message = ""
    Task {
      defer { busy = false }
      do {
        try await account.submit(mode, email: email, password: password, language: l)
        password = ""
        if mode == .reset {
          message = l(
            "若信箱已註冊，請查收重設信。", "登録済みの場合、再設定メールをご確認ください。",
            "If registered, check your inbox for a reset link.")
        } else {
          email = ""
          action = .login
        }
      } catch {
        switch AuthErrorCode(rawValue: (error as NSError).code) {
        case .invalidEmail: message = l("請確認信箱格式。", "メールアドレスを確認してください。", "Check the email format.")
        case .networkError: message = l("請檢查網路連線。", "通信環境を確認してください。", "Check your connection.")
        case .tooManyRequests: message = l("請稍後再試。", "しばらくしてからお試しください。", "Try again later.")
        case .weakPassword:
          message = l("請使用更強的密碼。", "より強いパスワードを入力してください。", "Choose a stronger password.")
        case .emailAlreadyInUse:
          message = l(
            "無法註冊，請試著登入或重設密碼。", "ログインまたは再設定をお試しください。", "Try signing in or resetting your password.")
        case .invalidCredential, .wrongPassword, .userNotFound:
          message = l("請確認信箱和密碼。", "メールアドレスとパスワードを確認してください。", "Check your email and password.")
        default:
          message = l("操作失敗，請稍後再試。", "しばらくしてからお試しください。", "Unable to continue. Try again later.")
        }
      }
    }
  }
}
