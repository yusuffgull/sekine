import XCTest
@testable import Sekine

final class QiblaAlignmentTests: XCTestCase {
    func testOffsetWrapsAcrossNorth() {
        XCTAssertEqual(QiblaAlignment.offset(bearing: 2, heading: 358), 4, accuracy: 1e-9)
        XCTAssertEqual(QiblaAlignment.offset(bearing: 358, heading: 2), -4, accuracy: 1e-9)
        XCTAssertEqual(QiblaAlignment.offset(bearing: 151, heading: 151), 0, accuracy: 1e-9)
        XCTAssertEqual(abs(QiblaAlignment.offset(bearing: 0, heading: 180)), 180, accuracy: 1e-9)
    }

    func testFiresOnceOnEnteringAlignment() {
        var a = QiblaAlignment()
        XCTAssertFalse(a.update(bearing: 151, heading: 120))
        XCTAssertTrue(a.update(bearing: 151, heading: 148))   // 3° → hizalı, titreşim
        XCTAssertFalse(a.update(bearing: 151, heading: 151))  // hâlâ hizalı, tekrar yok
        XCTAssertTrue(a.isAligned)
    }

    func testHysteresisPreventsJitterBuzz() {
        var a = QiblaAlignment()
        XCTAssertTrue(a.update(bearing: 151, heading: 151))
        // 5–10° arasında gidip gelmek tekrar titreşim üretmez.
        for h in [144.0, 157, 143, 158] { XCTAssertFalse(a.update(bearing: 151, heading: h)) }
        XCTAssertTrue(a.isAligned)
        XCTAssertFalse(a.update(bearing: 151, heading: 139))  // 12° → çıktı
        XCTAssertFalse(a.isAligned)
        XCTAssertTrue(a.update(bearing: 151, heading: 152))   // yeniden giriş → titreşim
    }

    func testAlignmentAcrossNorthBoundary() {
        var a = QiblaAlignment()
        XCTAssertTrue(a.update(bearing: 2, heading: 359))
    }

    func testResetClearsState() {
        var a = QiblaAlignment()
        _ = a.update(bearing: 10, heading: 10)
        a.reset()
        XCTAssertFalse(a.isAligned)
        XCTAssertTrue(a.update(bearing: 10, heading: 10))
    }
}
