import AVFoundation
import SwiftUI

/// Đá Banh for Apple TV (tvOS). Shares the playlist engine with the iOS app
/// (Channel / M3UParser / LeagueClassifier / PlaylistStore); only the shell
/// and the views are tvOS-specific (focus navigation with the Siri Remote).
@main
struct DaBanhTVApp: App {
    @StateObject private var store = PlaylistStore()

    /// Playback session (owner log 2026-12-05: every good rung was
    /// failed by CoreMedia 'nope' (1852797029) seconds after start on
    /// tvOS 27.2.1, while iOS played the same hosts). The app never
    /// declared an audio session; a video app's session is .playback
    /// / .moviePlayback, activated once at launch.
    init() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .moviePlayback)
            try session.setActive(true)
            DiagLog.write("player", "audio session: playback/moviePlayback active")
        } catch {
            DiagLog.write("player", "audio session: setup failed \((error as NSError).domain)#\((error as NSError).code)")
        }
    }

    var body: some Scene {
        WindowGroup {
            TVContentView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }
}
