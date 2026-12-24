import XCTest

@testable import LookAway

final class ScreenCoverTests: XCTestCase {
    @MainActor
    func testCoversEveryDisplay() throws {
        try XCTSkipIf(NSScreen.screens.isEmpty, "needs a display")
        let cover = ScreenCover()
        cover.show(opacity: 0)
        XCTAssertEqual(cover.panels.map(\.frame), NSScreen.screens.map(\.frame))
        XCTAssertTrue(cover.panels.allSatisfy { $0.isVisible && $0.level.rawValue >= Int(CGShieldingWindowLevel()) })
        cover.hide()
        XCTAssertFalse(cover.isVisible)
    }
}
