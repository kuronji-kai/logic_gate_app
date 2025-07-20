import Foundation

protocol LogicCalculationEngine {
    func calculateOutputs(
        for nodes: [LogicGateNode],
        with connections: [LogicGateConnection]
    ) -> [UUID: Bool]
    
    func validateCircuit(
        nodes: [LogicGateNode],
        connections: [LogicGateConnection]
    ) -> CircuitValidationResult
    
    func getInputsForNode(
        _ nodeId: UUID,
        from connections: [LogicGateConnection],
        using nodeStates: [UUID: Bool]
    ) -> [Bool]
}

struct CircuitValidationResult {
    let isValid: Bool
    let errors: [CircuitError]
    let warnings: [CircuitWarning]
}

enum CircuitError: Error, LocalizedError {
    case cyclicDependency
    case disconnectedOutput
    case invalidConnection(fromNodeId: UUID, toNodeId: UUID)
    case exceededMaxIterations
    
    var errorDescription: String? {
        switch self {
        case .cyclicDependency:
            return "回路に循環依存が検出されました"
        case .disconnectedOutput:
            return "接続されていない出力ノードがあります"
        case .invalidConnection(let fromId, let toId):
            return "無効な接続が検出されました: \(fromId) -> \(toId)"
        case .exceededMaxIterations:
            return "計算の最大反復回数を超過しました"
        }
    }
}

enum CircuitWarning {
    case unusedInput(nodeId: UUID)
    case potentialOscillation
    case inefficientCircuit
    
    var message: String {
        switch self {
        case .unusedInput(let nodeId):
            return "未使用の入力ノードがあります: \(nodeId)"
        case .potentialOscillation:
            return "回路が振動する可能性があります"
        case .inefficientCircuit:
            return "回路設計が非効率的な可能性があります"
        }
    }
}