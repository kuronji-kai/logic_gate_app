import Foundation

// チュートリアルステップの検証を行うクラス
class TutorialValidator {
    
    // ステップの検証を実行
    static func validateStep(
        _ step: TutorialStep,
        nodes: [LogicGateNode],
        connections: [LogicGateConnection]
    ) -> Bool {
        guard let criteria = step.validationCriteria else {
            // 検証条件がない場合は常にtrue
            return true
        }
        
        // 必要なノードの確認
        if let requiredNodes = criteria.requiredNodes {
            if !validateRequiredNodes(requiredNodes, in: nodes) {
                return false
            }
        }
        
        // 必要な接続数の確認
        if let requiredConnections = criteria.requiredConnections {
            if connections.count < requiredConnections {
                return false
            }
        }
        
        // 期待される出力の確認
        if let expectedOutput = criteria.expectedOutput {
            if !validateExpectedOutput(expectedOutput, nodes: nodes, connections: connections) {
                return false
            }
        }
        
        // カスタム検証
        if let customValidation = criteria.customValidation {
            return validateCustomCriteria(customValidation, nodes: nodes, connections: connections)
        }
        
        return true
    }
    
    // 必要なノードタイプが存在するかチェック
    private static func validateRequiredNodes(_ requiredNodes: [String], in nodes: [LogicGateNode]) -> Bool {
        var requiredCounts: [String: Int] = [:]
        
        // 必要なノードタイプの数をカウント
        for nodeType in requiredNodes {
            requiredCounts[nodeType, default: 0] += 1
        }
        
        // 実際のノードをカウント
        var actualCounts: [String: Int] = [:]
        for node in nodes {
            let typeString = node.type.rawValue.lowercased()
            actualCounts[typeString, default: 0] += 1
        }
        
        // 必要数を満たしているかチェック
        for (nodeType, requiredCount) in requiredCounts {
            let actualCount = actualCounts[nodeType.lowercased(), default: 0]
            if actualCount < requiredCount {
                return false
            }
        }
        
        return true
    }
    
    // 期待される出力が得られているかチェック
    private static func validateExpectedOutput(
        _ expectedOutput: Bool,
        nodes: [LogicGateNode],
        connections: [LogicGateConnection]
    ) -> Bool {
        // 出力ノードを探す
        let outputNodes = nodes.filter { $0.type == .output }
        
        // 少なくとも1つの出力ノードが期待された値を持っているかチェック
        return outputNodes.contains { $0.state == expectedOutput }
    }
    
    // カスタム検証条件のチェック
    private static func validateCustomCriteria(
        _ customValidation: String,
        nodes: [LogicGateNode],
        connections: [LogicGateConnection]
    ) -> Bool {
        switch customValidation {
        case "input_toggled":
            // 入力ノードが少なくとも1つ存在し、操作されている
            return nodes.contains { $0.type == .input }
            
        case "and_gate_working":
            // ANDゲート回路が正しく動作している
            return validateANDGateCircuit(nodes: nodes, connections: connections)
            
        case "or_gate_working":
            // ORゲート回路が正しく動作している
            return validateORGateCircuit(nodes: nodes, connections: connections)
            
        default:
            return true
        }
    }
    
    // ANDゲート回路の動作確認
    private static func validateANDGateCircuit(
        nodes: [LogicGateNode],
        connections: [LogicGateConnection]
    ) -> Bool {
        // 必要な構成要素をチェック
        let inputNodes = nodes.filter { $0.type == .input }
        let andGates = nodes.filter { $0.type == .and }
        let outputNodes = nodes.filter { $0.type == .output }
        
        guard inputNodes.count >= 2,
              andGates.count >= 1,
              outputNodes.count >= 1,
              connections.count >= 3 else {
            return false
        }
        
        // ANDゲートの動作テスト
        let andGate = andGates.first!
        let andGateConnections = connections.filter { $0.toNodeId == andGate.id }
        
        // ANDゲートに2つの入力が接続されているかチェック
        if andGateConnections.count < 2 {
            return false
        }
        
        // 出力ノードがANDゲートに接続されているかチェック
        let outputConnections = connections.filter { $0.fromNodeId == andGate.id }
        return outputConnections.count >= 1
    }
    
    // ORゲート回路の動作確認
    private static func validateORGateCircuit(
        nodes: [LogicGateNode],
        connections: [LogicGateConnection]
    ) -> Bool {
        // 必要な構成要素をチェック
        let inputNodes = nodes.filter { $0.type == .input }
        let orGates = nodes.filter { $0.type == .or }
        let outputNodes = nodes.filter { $0.type == .output }
        
        guard inputNodes.count >= 2,
              orGates.count >= 1,
              outputNodes.count >= 1,
              connections.count >= 3 else {
            return false
        }
        
        // ORゲートの動作テスト
        let orGate = orGates.first!
        let orGateConnections = connections.filter { $0.toNodeId == orGate.id }
        
        // ORゲートに2つの入力が接続されているかチェック
        if orGateConnections.count < 2 {
            return false
        }
        
        // 出力ノードがORゲートに接続されているかチェック
        let outputConnections = connections.filter { $0.fromNodeId == orGate.id }
        return outputConnections.count >= 1
    }
    
    // 特定のアクションが実行されたかチェック
    static func validateAction(
        _ action: String,
        nodes: [LogicGateNode],
        connections: [LogicGateConnection],
        lastAction: String?
    ) -> Bool {
        switch action {
        case "place_input":
            return nodes.contains { $0.type == .input }
            
        case "place_and":
            return nodes.contains { $0.type == .and }
            
        case "place_or":
            return nodes.contains { $0.type == .or }
            
        case "place_output":
            return nodes.contains { $0.type == .output }
            
        case "place_second_input":
            return nodes.filter { $0.type == .input }.count >= 2
            
        case "connect_first_input":
            return connections.count >= 1
            
        case "connect_second_input":
            return connections.count >= 2
            
        case "connect_output":
            return connections.count >= 3
            
        case "toggle_input":
            return lastAction == "input_toggled"
            
        case "create_or_circuit":
            let inputs = nodes.filter { $0.type == .input }.count
            let orGates = nodes.filter { $0.type == .or }.count
            let outputs = nodes.filter { $0.type == .output }.count
            return inputs >= 2 && orGates >= 1 && outputs >= 1 && connections.count >= 3
            
        default:
            return true
        }
    }
}