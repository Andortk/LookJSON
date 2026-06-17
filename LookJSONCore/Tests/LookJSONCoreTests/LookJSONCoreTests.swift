import Foundation
import Testing
@testable import LookJSONCore

@Test func parseSimpleObject() {
    let result = JSONParser.parse(#"{"name":"LookJSON","count":3,"enabled":true}"#)
    guard case .success(let value) = result else {
        Issue.record("Expected success")
        return
    }
    guard case .object(let dict) = value else {
        Issue.record("Expected object")
        return
    }
    #expect(dict["name"] == .string("LookJSON"))
    #expect(dict["count"] == .integer(3))
    #expect(dict["enabled"] == .boolean(true))
}

@Test func parseInvalidJSONReturnsOffset() {
    let text = #"{"a":1"#
    let result = JSONParser.parse(text)
    guard case .failure(let error) = result else {
        Issue.record("Expected failure")
        return
    }
    #expect(error.byteOffset >= 0)
    let (line, column) = error.lineColumn(in: text)
    #expect(line >= 1)
    #expect(column >= 1)
}

@Test func formatScalarValuesForCopy() {
    #expect(JSONFormatter.format(.string("hello"), mode: .beautified) == "\"hello\"")
    #expect(JSONFormatter.format(.integer(42), mode: .beautified) == "42")
    #expect(JSONFormatter.format(.boolean(true), mode: .beautified) == "true")
    #expect(JSONFormatter.format(.null, mode: .beautified) == "null")
}

@Test func beautifyAndMinify() {
    let value: JSONValue = .object([
        "b": .integer(2),
        "a": .string("x"),
    ])
    let pretty = JSONFormatter.format(value, mode: .beautified)!
    #expect(pretty.contains("\n"))
    #expect(pretty.contains("\"a\""))

    let minified = JSONFormatter.format(value, mode: .minified)!
    #expect(!minified.contains("\n"))
    #expect(minified.contains("\"a\":\"x\""))
}

@Test func lazyRootNodesSkipWrapper() {
    let value: JSONValue = .object(["alpha": .integer(1), "beta": .integer(2)])
    let roots = JSONNode.rootNodes(from: value)
    #expect(roots.count == 2)
    #expect(roots.compactMap(\.key).sorted() == ["alpha", "beta"])
}

@Test func expansionControllerDepthAndChildren() {
    let value: JSONValue = .object([
        "users": .array([
            .object(["id": .integer(1), "meta": .object(["role": .string("admin")])]),
        ]),
    ])
    let roots = JSONNode.rootNodes(from: value)
    var controller = TreeExpansionController()

    controller.expandToDepth(1, from: roots)
    #expect(controller.expandedNodes.contains("users"))

    guard let users = roots.first else {
        Issue.record("Missing users node")
        return
    }
    controller.expandChildren(of: users)
    #expect(controller.expandedNodes.contains("users"))
    #expect(!controller.expandedNodes.contains("users[0]"))

    let flattened = controller.flattenedNodes(from: roots)
    #expect(flattened.count >= 2)
    #expect(flattened.contains { $0.id == "users[0]" })
}

@Test func parentKeyPathParsing() {
    #expect(JSONNode.parentKeyPath(for: "users[0].meta") == "users[0]")
    #expect(JSONNode.parentKeyPath(for: "users[0]") == "users")
    #expect(JSONNode.parentKeyPath(for: "users") == nil)
}

@Test func collapseClosestParentCollapsesParentNotChild() {
    let value: JSONValue = .object([
        "users": .array([
            .object(["id": .integer(1), "meta": .object(["role": .string("admin")])]),
        ]),
    ])
    let roots = JSONNode.rootNodes(from: value)
    var controller = TreeExpansionController()
    controller.expandAll(from: roots)

    guard let roleNode = controller.flattenedNodes(from: roots).first(where: { $0.keyPath == "users[0].meta.role" }),
          let metaParent = TreeExpansionController.closestCollapsibleParent(of: roleNode, roots: roots)
    else {
        Issue.record("Missing test nodes")
        return
    }

    #expect(metaParent.keyPath == "users[0].meta")
    _ = controller.collapseClosestParent(of: roleNode, roots: roots)
    #expect(!controller.expandedNodes.contains("users[0].meta"))
}

@Test func expandAllCountsNodes() {
    let value: JSONValue = .object([
        "a": .object(["b": .object(["c": .integer(1)])]),
    ])
    let roots = JSONNode.rootNodes(from: value)
    var controller = TreeExpansionController()
    let count = controller.expandAll(from: roots)
    #expect(count == 2)
}

@Test func fileLoaderReadsUTF8() throws {
    let temp = FileManager.default.temporaryDirectory.appendingPathComponent("lookjson-test.json")
    defer { try? FileManager.default.removeItem(at: temp) }
    let json = #"{"ok":true}"#
    try json.write(to: temp, atomically: true, encoding: .utf8)
    let payload = try JSONFileLoader.load(from: temp)
    #expect(payload.text == json)
    #expect(payload.byteCount > 0)
}

@Test func parsePerformanceUnder500msFor1MB() async {
    let chunk = #"{"id":12345,"name":"sample","tags":["a","b","c"],"active":true},"#
    var json = "["
    json.reserveCapacity(1_100_000)
    while json.utf8.count < 1_000_000 {
        json.append(chunk)
    }
    json.append("]")

    let start = ContinuousClock.now
    let result = JSONParser.parse(json)
    let elapsed = start.duration(to: .now)

    guard case .success = result else {
        Issue.record("Expected parse success")
        return
    }
    #expect(elapsed < .milliseconds(500))
}