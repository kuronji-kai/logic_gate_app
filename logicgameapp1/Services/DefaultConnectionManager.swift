import Foundation

class DefaultConnectionManager: ConnectionManager, ObservableObject {
    @Published private(set) var connections: [LogicGateConnection] = []
    
    func addConnection(_ connection: LogicGateConnection) throws {
        connections.append(connection)
    }
    
    func removeConnection(withId id: UUID) throws {
        connections.removeAll { $0.id == id }
    }
    
    func removeConnection(from fromNodeId: UUID, to toNodeId: UUID, inputIndex: Int) throws {
        connections.removeAll { connection in
            connection.fromNodeId == fromNodeId &&
            connection.toNodeId == toNodeId &&
            connection.toInputIndex == inputIndex
        }
    }
    
    func removeAllConnections(for nodeId: UUID) {
        connections.removeAll { connection in
            connection.fromNodeId == nodeId || connection.toNodeId == nodeId
        }
    }
    
    func canConnect(from fromNodeId: UUID, to toNodeId: UUID, inputIndex: Int) -> Bool {
        // 自分自身への接続は禁止
        if fromNodeId == toNodeId {
            return false
        }
        
        // 入力スロットが既に使用されているかチェック
        let isInputOccupied = connections.contains { connection in
            connection.toNodeId == toNodeId && connection.toInputIndex == inputIndex
        }
        
        return !isInputOccupied
    }
    
    func getConnectionsTo(nodeId: UUID) -> [LogicGateConnection] {
        return connections.filter { $0.toNodeId == nodeId }
    }
    
    func getConnectionsFrom(nodeId: UUID) -> [LogicGateConnection] {
        return connections.filter { $0.fromNodeId == nodeId }
    }
    
    func validateConnection(_ connection: LogicGateConnection, with nodes: [LogicGateNode]) -> ConnectionValidationResult {
        var errors: [ConnectionError] = []
        
        // ノードの存在確認
        guard let fromNode = nodes.first(where: { $0.id == connection.fromNodeId }) else {
            errors.append(.nodeNotFound(nodeId: connection.fromNodeId))
            return .invalid(with: errors)
        }
        
        guard let toNode = nodes.first(where: { $0.id == connection.toNodeId }) else {
            errors.append(.nodeNotFound(nodeId: connection.toNodeId))
            return .invalid(with: errors)
        }
        
        // 自己接続チェック
        if connection.fromNodeId == connection.toNodeId {
            errors.append(.selfConnection(nodeId: connection.fromNodeId))
        }
        
        // 出力サポートチェック
        if fromNode.type.outputCount == 0 {
            errors.append(.outputNotSupported(nodeId: connection.fromNodeId))
        }
        
        // 入力サポートチェック
        if toNode.type.inputCount == 0 {
            errors.append(.inputNotSupported(nodeId: connection.toNodeId))
        }
        
        // 入力インデックスの有効性チェック
        if connection.toInputIndex >= toNode.type.inputCount {
            errors.append(.invalidInputIndex(
                nodeId: connection.toNodeId,
                inputIndex: connection.toInputIndex,
                maxIndex: toNode.type.inputCount - 1
            ))
        }
        
        // 既存接続の重複チェック
        if connections.contains(where: { existingConnection in
            existingConnection.toNodeId == connection.toNodeId &&
            existingConnection.toInputIndex == connection.toInputIndex
        }) {
            errors.append(.inputAlreadyConnected(
                nodeId: connection.toNodeId,
                inputIndex: connection.toInputIndex
            ))
        }
        
        return errors.isEmpty ? .valid : .invalid(with: errors)
    }
    
    // MARK: - Batch Operations
    
    func setConnections(_ newConnections: [LogicGateConnection]) {
        connections = newConnections
    }
    
    func clearAllConnections() {
        connections.removeAll()
    }
    
    func addConnections(_ newConnections: [LogicGateConnection]) throws {
        for connection in newConnections {
            try addConnection(connection)
        }
    }
}

// MARK: - Connection State Management

struct DefaultConnectionState: ConnectionState {
    var isConnecting: Bool = false
    var connectionStart: (nodeId: UUID, isOutput: Bool, inputIndex: Int?) = (UUID(), false, nil)
    
    mutating func startConnection(fromNodeId: UUID, isOutput: Bool, inputIndex: Int?) {
        isConnecting = true
        connectionStart = (fromNodeId, isOutput, inputIndex)
    }
    
    mutating func cancelConnection() {
        resetConnectionState()
    }
    
    mutating func resetConnectionState() {
        isConnecting = false
        connectionStart = (UUID(), false, nil)
    }
}