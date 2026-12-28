import XCTest
@testable import Chips

final class ChipsLinkTests: XCTestCase {

    func testParsesAListLink() {
        let url = URL(string: "chips://list/Workouts/treadmill.md")!
        XCTAssertEqual(ChipsLink.parse(url), .list(path: "Workouts/treadmill.md"))
    }

    func testDecodesSpacesAndEmoji() {
        let url = ChipsLink.link(forListPath: "Made Up/🏃 Runs.md")!
        XCTAssertEqual(ChipsLink.parse(url), .list(path: "Made Up/🏃 Runs.md"))
    }

    func testRejectsOtherLinks() {
        XCTAssertNil(ChipsLink.parse(URL(string: "https://example.com/list/a.md")!))
        XCTAssertNil(ChipsLink.parse(URL(string: "chips://chip/a.md")!))
        XCTAssertNil(ChipsLink.parse(URL(string: "chips://list/")!))
    }

    func testMatchesExactThenOnlyTail() {
        let stored = ["/icloud/Chips/Workouts/treadmill.md", "/icloud/Chips/Recipes/soups.md"]
        XCTAssertEqual(ChipsLink.match("Workouts/treadmill.md", in: stored), stored[0])
        XCTAssertEqual(ChipsLink.match("/icloud/Chips/Recipes/soups.md", in: stored), stored[1])
        XCTAssertNil(ChipsLink.match("missing.md", in: stored))
    }

    func testTwoTailsMatchOpensNothing() {
        let stored = ["/a/Workouts/treadmill.md", "/b/Workouts/treadmill.md"]
        XCTAssertNil(ChipsLink.match("treadmill.md", in: stored))
        XCTAssertEqual(ChipsLink.match("a/Workouts/treadmill.md", in: stored), stored[0])
    }

    func testLinkRoundTrips() {
        let url = ChipsLink.link(forListPath: "/Workouts/treadmill.md")!
        XCTAssertEqual(url.absoluteString, "chips://list/Workouts/treadmill.md")
    }
}
