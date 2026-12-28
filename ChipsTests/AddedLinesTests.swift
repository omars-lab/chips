import XCTest
@testable import Chips

/// The lines another tool (Glue's `chips-add`) appends to a list must read as chips. These are the
/// exact shapes it writes: `- [title](link)`, brackets in the title escaped, brackets in the link
/// percent-encoded, and a `## Section` it makes at the end when the list has none.
final class AddedLinesTests: XCTestCase {

    func testAnAddedLineIsAChipWithItsTitleAndLink() {
        let markdown = """
        # Soups

        - [Made-up soup](https://example.com/soup)

        A note under it.
        - [Lentil, made up](https://example.com/made-up-soup)
        """
        let chips = MarkdownParser().parse(markdown).chips
        XCTAssertEqual(chips.count, 2)
        XCTAssertEqual(chips[1].title, "Lentil, made up")
        XCTAssertEqual(chips[1].url?.absoluteString, "https://example.com/made-up-soup")
    }

    func testEscapedBracketsStayInTheTitleAndEncodedOnesInTheLink() {
        let chips = MarkdownParser().parse("- [x \\] \\[y](https://example.com/a_%28b%29)").chips
        XCTAssertEqual(chips.count, 1)
        XCTAssertEqual(chips[0].title, "x ] [y")
        XCTAssertEqual(chips[0].url?.absoluteString, "https://example.com/a_%28b%29")
    }

    func testAMadeSectionHoldsTheChip() {
        let markdown = """
        - [A](https://example.com/a)

        ## Winter soups

        - [C](https://example.com/made-up-soup)
        """
        let chips = MarkdownParser().parse(markdown).chips
        XCTAssertEqual(chips.count, 2)
        XCTAssertEqual(chips[1].sectionTitle, "Winter soups")
        XCTAssertEqual(chips[1].title, "C")
    }
}
