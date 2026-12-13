//
//  Layout.swift
//  
//
//  Created by Emory Dunn on 1/22/24.
//

import Foundation

public struct Layout: Identifiable, Encodable {

	enum CodingKeys: String, CodingKey {
		case controller
		case id
		case items
	}

	/// The controller a layout is intended for.
	public enum Controller: String, Encodable, Sendable {
		/// The Stream Deck + touch display, 200 × 100 px.
		case encoder = "Encoder"

		/// The Stream Deck Neo Infobar, 232 × 50 px.
		///
		/// - Note: Available from Stream Deck 7.6.
		case neo = "Neo"
	}

	public let id: LayoutName

	/// The controller the layout is intended for.
	public let controller: Controller?

	var items: [any LayoutItem]

	public init(id: LayoutName, controller: Controller? = nil, @ItemBuilder items: () -> [any LayoutItem]) {
		self.id = id
		self.controller = controller
		self.items = items()
	}

	public func encode(to encoder: Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)

		try container.encodeIfPresent(controller, forKey: .controller)
		try container.encode(id.id, forKey: .id)

		var itemContainer = container.nestedUnkeyedContainer(forKey: .items)

		for item in items {
			try itemContainer.encode(ModifiedItem(item))
		}
	}
}

@resultBuilder
public struct ItemBuilder {

	public static func buildBlock() -> [any LayoutItem] {
		return []
	}

	public static func buildBlock(_ components: any LayoutItem...) -> [any LayoutItem] {

		// Place each item on a separate layer unless zIndex is specified.
		// This will prevent items overlapping and not being displayed
		// With the caveat that the auto-ordering could collide with an
		// explicitly set index 
		components.enumerated().map { index, item in
			ModifiedItem(modifying: item) { copy in
				if copy.zOrder == nil {
					copy.zOrder = index
				}
			}
		}
	}
}

@resultBuilder
public struct LayoutBuilder {

	public static func buildBlock() -> [Layout] {
		return []
	}

	public static func buildBlock(_ components: Layout...) -> [Layout] {
		components
	}
}
