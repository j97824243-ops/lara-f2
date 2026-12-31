import XCTest
@testable import VisualTweaks

final class RateMathTests: XCTestCase {
    func testNormalSample() {
        XCTAssertEqual(RateMath.bitsPerSecond(previous: 0, current: 125_000, interval: 1), 1_000_000)
    }
    func testIdle() {
        XCTAssertEqual(RateMath.bitsPerSecond(previous: 42, current: 42, interval: 1), 0)
    }
    func testWraparound() {
        XCTAssertEqual(RateMath.bitsPerSecond(previous: UInt32.max - 9, current: 10, interval: 2), 80)
    }
    func testInvalidIntervals() {
        for value in [0.0, -1.0, 5.0, Double.nan, Double.infinity] {
            XCTAssertNil(RateMath.bitsPerSecond(previous: 0, current: 100, interval: value))
        }
    }
    func testLargeCounterReset() {
        XCTAssertNil(RateMath.bitsPerSecond(previous: 10_000, current: 5, interval: 1))
    }
}
