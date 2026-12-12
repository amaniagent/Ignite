//
// ScrollView.swift
// Ignite
// https://github.com/Ignite-Swift/Ignite
// See LICENSE for license information.
//

/// A keyboard-focusable scrolling container backed by native CSS overflow.
///
/// Give the container a constrained size, and make its content larger than that
/// size on the scrolling axis. A horizontal scroll view leaves the arrangement
/// of its children to your layout.
///
/// ```swift
/// ScrollView(.vertical, snap: .proximity) {
///     Text("First chapter").scrollSnapAlignment(.center)
///     Text("Second chapter").scrollSnapAlignment(.center)
/// }
/// .style(.height, "12rem")
/// .accessibilityLabel("Chapters")
/// ```
public struct ScrollView: HTML {
    /// How strongly the browser should prefer a nearby snap target.
    public enum Snapping: String, Sendable {
        /// Allow free scrolling.
        case none
        /// Snap only when scrolling ends near a target.
        case proximity
        /// Snap after every scroll. Use only if all content remains reachable.
        case mandatory
    }

    public var body: some HTML { self }
    public var attributes = CoreAttributes()
    public var isPrimitive: Bool { true }
    private let content: any BodyElement

    /// Creates a scroll view. Scrolling is vertical by default.
    /// - Parameters:
    ///   - axes: The axes that can scroll. Passing an empty set leaves content in normal flow.
    ///   - snap: An optional browser snap behavior for children with a snap alignment.
    ///   - content: The content to scroll.
    public init(
        _ axes: Axis = .vertical,
        snap: Snapping = .none,
        @HTMLBuilder content: () -> some BodyElement
    ) {
        self.content = content()
        let axes = axes.intersection(.all)
        guard !axes.isEmpty else { return }

        attributes.append(customAttributes: .init(name: "role", value: "group"), .init(name: "tabindex", value: "0"))
        attributes.append(style: .overflowX, value: axes.contains(.horizontal) ? "auto" : "hidden")
        attributes.append(style: .overflowY, value: axes.contains(.vertical) ? "auto" : "hidden")
        if snap != .none {
            let axis = switch axes {
            case .all: "both"
            case .horizontal: "x"
            default: "y"
            }
            attributes.append(style: .scrollSnapType, value: "\(axis) \(snap.rawValue)")
        }
    }

    public func markup() -> Markup {
        Markup("<div\(attributes)>\(content.markupString())</div>")
    }
}

/// The position of a child within a scrolling container when it snaps.
public enum ScrollSnapAlignment: String, Sendable {
    case start, center, end, none
}

public extension HTML {
    /// Marks this element as a snap target in its nearest snapping scroll container.
    func scrollSnapAlignment(_ alignment: ScrollSnapAlignment) -> some HTML {
        style(.scrollSnapAlign, alignment.rawValue)
    }
}
