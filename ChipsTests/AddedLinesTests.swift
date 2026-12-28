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

/// Older lists hold links on their own lines, with no "- " in front. Each one is a chip.
final class BareLinkLinesTests: XCTestCase {
    func testLinksOnTheirOwnLinesAreChips() {
        let text = "---\ntitle: Made up\n---\n\n# Videos\n\n[One](https://example.com/one)\n[Two](https://example.com/two)\n\n# Other\n\n[Three](https://example.com/three)\n- [Four](https://example.com/four)"
        let chips = MarkdownParser().parse(text).chips
        XCTAssertEqual(chips.map(\.title), ["One", "Two", "Three", "Four"])
        XCTAssertEqual(chips.map(\.sectionTitle), ["Videos", "Videos", "Other", "Other"])
        XCTAssertEqual(chips.first?.url?.absoluteString, "https://example.com/one")
    }
}
