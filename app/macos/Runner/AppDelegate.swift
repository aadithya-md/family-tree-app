import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate {
  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }

  /// Opens with room for the tree and a few generations, centred, the first time; after that
  /// the window comes back at whatever size it was left.
  override func applicationDidFinishLaunching(_ notification: Notification) {
    guard let window = mainFlutterWindow else { return }
    if !window.setFrameUsingName("FamilyTree") {
      let visible = window.screen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
      window.setContentSize(NSSize(width: min(1200, visible.width - 80), height: min(840, visible.height - 80)))
      window.center()
    }
    window.setFrameAutosaveName("FamilyTree")
  }
}
