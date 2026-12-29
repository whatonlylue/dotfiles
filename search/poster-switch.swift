// Points Search's new-tab picture at the light or dark poster when macOS
// switches appearance. Search picks the change up while it runs.
//
//   poster-switch          stay running and follow macOS (the login item does this)
//   poster-switch light    set one now and quit (also: dark, auto)
//
// It only acts while Search shows one of the two posters: choose another
// picture in Settings > Themes and this leaves it alone.
import Foundation

let search = "com.officecommun.search" as CFString
let folder = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".config/search").path
let posters = ["dark": folder + "/poster-dark.svg", "light": folder + "/poster-light.svg"]

func system() -> String {
  CFPreferencesAppSynchronize(kCFPreferencesAnyApplication)
  let style = CFPreferencesCopyAppValue("AppleInterfaceStyle" as CFString, kCFPreferencesAnyApplication) as? String
  return style?.lowercased().contains("dark") == true ? "dark" : "light"
}

func apply(_ mode: String) {
  CFPreferencesAppSynchronize(search)
  let now = CFPreferencesCopyAppValue("home.theme.image" as CFString, search) as? String
  guard let now, posters.values.contains(now), let want = posters[mode], want != now,
        FileManager.default.fileExists(atPath: want) else { return }
  CFPreferencesSetAppValue("home.theme.image" as CFString, want as CFString, search)
  CFPreferencesAppSynchronize(search)
}

if let asked = CommandLine.arguments.dropFirst().first {
  guard ["light", "dark", "auto"].contains(asked) else {
    print("usage: poster-switch [light|dark|auto]"); exit(1)
  }
  apply(asked == "auto" ? system() : asked)
  exit(0)
}

apply(system())
DistributedNotificationCenter.default().addObserver(
  forName: Notification.Name("AppleInterfaceThemeChangedNotification"), object: nil, queue: .main
) { _ in
  // The new style can be written a moment after the notice.
  DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { apply(system()) }
}
RunLoop.main.run()
