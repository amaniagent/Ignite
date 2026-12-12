//
// ScrollView.swift
// Ignite
// https://github.com/Ignite-Swift/Ignite
// See LICENSE for license information.
//

import Testing
@testable import Ignite

@Suite("ScrollView Tests")
class ScrollViewTests: IgniteTestSuite {
    @Test("The default axis is vertical and snapping is opt-in", .publishingContext())
    func vertical() {
        let view = ScrollView {
            Text("One")
            Text("Two")
        }
        let output = view.markupString()
        #expect(output.contains("role=\"group\""))
        #expect(output.contains("tabindex=\"0\""))
        #expect(output.contains("overflow-x: hidden; overflow-y: auto"))
        #expect(!output.contains("scroll-snap"))
        #expect(output.hasSuffix("><p>One</p><p>Two</p></div>"))
    }

    @Test("Horizontal snapping preserves container and child modifiers", .publishingContext())
    func horizontal() {
        let view = ScrollView(.horizontal, snap: .proximity) {
            Text("One").scrollSnapAlignment(.center)
        }.class("chapters").accessibilityLabel("Chapters")
        let output = view.markupString()
        #expect(output.contains("class=\"chapters\""))
        #expect(output.contains("aria-label=\"Chapters\""))
        #expect(output.contains("overflow-x: auto; overflow-y: hidden; scroll-snap-type: x proximity"))
        #expect(output.hasSuffix("><p style=\"scroll-snap-align: center\">One</p></div>"))
    }

    @Test("Both axes and explicit mandatory snapping", .publishingContext())
    func both() {
        let output = ScrollView(.all, snap: .mandatory) { Text("Map") }.markupString()
        #expect(output.contains("overflow-x: auto; overflow-y: auto; scroll-snap-type: both mandatory"))
    }

    @Test("Empty axes do not create an extra tab stop", .publishingContext())
    func empty() {
        let output = ScrollView([], snap: .mandatory) { Text("Inline") }.markupString()
        #expect(output == "<div><p>Inline</p></div>")
    }

    @Test("A constrained scroll view containing a sequence", .publishingContext())
    func chapters() {
        let view = ScrollView(.vertical, snap: .proximity) {
            ForEach(1...12) { number in
                Text("Chapter \(number)").scrollSnapAlignment(.center)
            }
        }
        .style(.height, "12rem")
        .accessibilityLabel("Chapters")

        let output = view.markupString()
        #expect(output.contains("height: 12rem"))
        for number in 1...12 {
            #expect(output.contains("<p style=\"scroll-snap-align: center\">Chapter \(number)</p>"))
        }
    }

    @Test("Vertical snap targets line up at the start", .publishingContext())
    func start() {
        let output = ScrollView(snap: .proximity) {
            Text("One").scrollSnapAlignment(.start)
        }.markupString()
        #expect(output.contains("scroll-snap-type: y proximity"))
        #expect(output.contains("scroll-snap-align: start"))
    }
}
