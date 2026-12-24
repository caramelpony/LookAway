import XCTest

@testable import LookAway

final class MediaControllerTests: XCTestCase {
    func testResumesOnlyWhatItPaused() {
        var scripts: [String] = []
        let playing = MediaController.players[0]
        let media = MediaController(
            isRunning: { _ in true },
            runScript: { script in
                scripts.append(script)
                return script == MediaController.pauseScript(for: playing) ? "paused" : ""
            })
        media.pause()
        media.waitUntilIdle()
        XCTAssertEqual(scripts, MediaController.players.map(MediaController.pauseScript))

        scripts = []
        media.resume()
        media.resume()
        media.waitUntilIdle()
        XCTAssertEqual(scripts, [MediaController.resumeScript(for: playing)])
    }

    func testLeavesClosedPlayersAlone() {
        var scripts: [String] = []
        let media = MediaController(
            isRunning: { _ in false },
            runScript: { script in
                scripts.append(script)
                return nil
            })
        media.pause()
        media.waitUntilIdle()
        XCTAssertTrue(scripts.isEmpty)
    }
}
