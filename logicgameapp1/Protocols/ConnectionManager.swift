import Foundation

protocol ConnectionManager {
    var connections: [LogicGateConnection] { get }
    
    func addConnection(_ connection: LogicGateConnection) throws
    func removeConnection(withId id: UUID) throws
    func removeConnection(from fromNodeId: UUID, to toNodeId: UUID, inputIndex: Int) throws
    func removeAllConnections(for nodeId: UUID)
    func canConnect(from fromNodeId: UUID, to toNodeId: UUID, inputIndex: Int) -> Bool
    func getConnectionsTo(nodeId: UUID) -> [LogicGateConnection]
    func getConnectionsFrom(nodeId: UUID) -> [LogicGateConnection]
    func validateConnection(_ connection: LogicGateConnection, with nodes: [LogicGateNode]) -> ConnectionValidationResult
}

struct ConnectionValidationResult {
    let isValid: Bool
    let errors: [ConnectionError]
    
    static let valid = ConnectionValidationResult(isValid: true, errors: [])
    
    static func invalid(with errors: [ConnectionError]) -> ConnectionValidationResult {
        return ConnectionValidationResult(isValid: false, errors: errors)
    }
}

enum ConnectionError: Error, LocalizedError {
    case inputAlreadyConnected(nodeId: UUID, inputIndex: Int)
    case invalidInputIndex(nodeId: UUID, inputIndex: Int, maxIndex: Int)
    case selfConnection(nodeId: UUID)
    case cyclicConnection
    case nodeNotFound(nodeId: UUID)
    case outputNotSupported(nodeId: UUID)
    case inputNotSupported(nodeId: UUID)
    
    var errorDescription: String? {
        switch self {
        case .inputAlreadyConnected(let nodeId, let inputIndex):
            return "入力スロット\(inputIndex)は既に接続されています (ノード: \(nodeId))"
        case .invalidInputIndex(let nodeId, let inputIndex, let maxIndex):
            return "無効な入力インデックス\(inputIndex)です。最大値: \(maxIndex) (ノード: \(nodeId))"
        case .selfConnection(let nodeId):
            return "自分自身への接続はできません (ノード: \(nodeId))"
        case .cyclicConnection:
            return "循環接続は許可されていません"
        case .nodeNotFound(let nodeId):
            return "ノードが見つかりません: \(nodeId)"
        case .outputNotSupported(let nodeId):
            return "このノードは出力をサポートしていません: \(nodeId)"
        case .inputNotSupported(let nodeId):
            return "このノードは入力をサポートしていません: \(nodeId)"
        }
    }
}

protocol ConnectionState {
    var isConnecting: Bool { get }
    var connectionStart: (nodeId: UUID, isOutput: Bool, inputIndex: Int?) { get }
    
    mutating func startConnection(fromNodeId: UUID, isOutput: Bool, inputIndex: Int?)
    mutating func cancelConnection()
    mutating func resetConnectionState()
}