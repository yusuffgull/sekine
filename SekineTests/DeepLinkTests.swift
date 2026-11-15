import XCTest
@testable import Sekine

final class DeepLinkTests: XCTestCase {
    func testKnownTabHostSelectsThatTab() {
        XCTAssertEqual(MainTabView.tab(for: URL(string: "sekine://monthly")!), "monthly")
        XCTAssertEqual(MainTabView.tab(for: URL(string: "SEKINE://Home")!), "home")
    }

    func testUnknownOrForeignLinksFallBackToHome() {
        XCTAssertEqual(MainTabView.tab(for: URL(string: "sekine://")!), "home")
        XCTAssertEqual(MainTabView.tab(for: URL(string: "sekine://paywall")!), "home")
        XCTAssertEqual(MainTabView.tab(for: URL(string: "https://monthly")!), "home")
    }
}
