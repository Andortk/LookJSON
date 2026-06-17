import Foundation

public struct TreeExpansionController: Sendable {
    public private(set) var expandedNodes: Set<String>

    public init(expandedNodes: Set<String> = []) {
        self.expandedNodes = expandedNodes
    }

    public mutating func toggle(_ nodeID: String) {
        if expandedNodes.contains(nodeID) {
            expandedNodes.remove(nodeID)
        } else {
            expandedNodes.insert(nodeID)
        }
    }

    public mutating func expandAll(from roots: [JSONNode]) -> Int {
        let all = collectExpandableNodes(from: roots)
        expandedNodes = all
        return all.count
    }

    public mutating func collapseAll() {
        expandedNodes.removeAll()
    }

    public mutating func expandToDepth(_ depth: Int, from roots: [JSONNode]) {
        expandedNodes = nodesUpToLevel(depth, from: roots)
    }

    /// Expands only the selected node so its immediate children become visible.
    public mutating func expandChildren(of node: JSONNode) {
        guard node.hasChildren else { return }
        expandedNodes.insert(node.id)
    }

    /// Collapses the nearest parent container of `node`, or `node` itself when top-level.
    public mutating func collapseClosestParent(of node: JSONNode, roots: [JSONNode]) -> Bool {
        let target = Self.closestCollapsibleParent(of: node, roots: roots)
        guard let target else { return false }
        collapseChildren(of: target)
        return true
    }

    public static func closestCollapsibleParent(of node: JSONNode, roots: [JSONNode]) -> JSONNode? {
        if let parentPath = JSONNode.parentKeyPath(for: node.keyPath),
           let parent = findNode(keyPath: parentPath, roots: roots) {
            return parent.hasChildren ? parent : nil
        }
        return node.hasChildren ? node : nil
    }

    public static func findNode(keyPath: String, roots: [JSONNode]) -> JSONNode? {
        for root in roots {
            if let found = findNode(keyPath: keyPath, under: root) {
                return found
            }
        }
        return nil
    }

    private static func findNode(keyPath: String, under node: JSONNode) -> JSONNode? {
        if node.keyPath == keyPath { return node }
        guard node.hasChildren else { return nil }
        for child in JSONNode.lazyChildren(of: node) {
            if let found = findNode(keyPath: keyPath, under: child) {
                return found
            }
        }
        return nil
    }

    public mutating func collapseChildren(of node: JSONNode) {
        expandedNodes.remove(node.id)
        removeDescendants(of: node)
    }

    public func flattenedNodes(from roots: [JSONNode]) -> [JSONNode] {
        var result: [JSONNode] = []
        func flatten(_ nodes: [JSONNode]) {
            for node in nodes {
                result.append(node)
                if expandedNodes.contains(node.id), node.hasChildren {
                    flatten(JSONNode.lazyChildren(of: node))
                }
            }
        }
        flatten(roots)
        return result
    }

    public func countExpandableNodes(from roots: [JSONNode]) -> Int {
        collectExpandableNodes(from: roots).count
    }

    private func collectExpandableNodes(from nodes: [JSONNode]) -> Set<String> {
        var result = Set<String>()
        func traverse(_ nodes: [JSONNode]) {
            for node in nodes where node.hasChildren {
                result.insert(node.id)
                traverse(JSONNode.lazyChildren(of: node))
            }
        }
        traverse(nodes)
        return result
    }

    private func nodesUpToLevel(_ maxLevel: Int, from nodes: [JSONNode]) -> Set<String> {
        var result = Set<String>()
        func traverse(_ nodes: [JSONNode]) {
            for node in nodes where node.hasChildren && node.level < maxLevel {
                result.insert(node.id)
                traverse(JSONNode.lazyChildren(of: node))
            }
        }
        traverse(nodes)
        return result
    }

    private mutating func removeDescendants(of node: JSONNode) {
        for child in JSONNode.lazyChildren(of: node) {
            expandedNodes.remove(child.id)
            if child.hasChildren {
                removeDescendants(of: child)
            }
        }
    }
}