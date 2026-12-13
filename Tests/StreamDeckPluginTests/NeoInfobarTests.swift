//
//  NeoInfobarTests.swift
//
//
//  Created by SENTINELITE on 12/12/26.
//

import XCTest
@testable import StreamDeck

final class NeoInfobarTests: XCTestCase {

	struct InfobarAction: NeoInfobarAction {
		typealias Settings = NoSettings

		static var name: String = "Infobar"

		static var uuid: String = "com.elgato.example.neo-infobar"

		static var icon: String = "Icons/infobar"

		var context: String

		init(context: String, coordinates: Coordinates?) {
			self.context = context
		}
	}

	func testDecodeNeoController() throws {
		let controller = try JSONDecoder().decode(ControllerType.self, from: Data(#""Neo""#.utf8))

		XCTAssertEqual(controller, .neo)
	}

	func testDecodeWillAppearOnNeo() throws {
		let event = try JSONDecoder().decode(ActionEvent<AppearEvent<NoSettings>>.self, from: TestEvent.willAppearNeo)

		XCTAssertEqual(event.action, "com.elgato.example.neo-infobar")
		XCTAssertEqual(event.payload.controller, .neo)
	}

	func testDecodeInstanceAppearOnNeo() throws {
		let event = try JSONDecoder().decode(ActionEvent<InstanceAppearEvent>.self, from: TestEvent.willAppearNeo)

		XCTAssertEqual(event.payload.controller, .neo)
	}

	func testNeoInfobarActionDefaults() {
		XCTAssertEqual(InfobarAction.controllers, [.neo])
		XCTAssertNil(InfobarAction.encoder)
		XCTAssertNil(InfobarAction.states)
	}

	func testEncodeNeoInfobarAction() throws {
		let action = PluginAction(action: InfobarAction.self)
		let data = try ExportCommand.manifestEncoder.encode(action)
		let json = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])

		XCTAssertEqual(json["Controllers"] as? [String], ["Neo"])
		XCTAssertNil(json["Encoder"])
	}
}
