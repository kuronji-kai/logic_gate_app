import Foundation

class DefaultLogicCalculationEngine: LogicCalculationEngine {
    private let factory: LogicGateFactory
    private let maxIterations: Int
    
    init(factory: LogicGateFactory = LogicGateFactoryRegistry.shared.factory(), 
         maxIterations: Int = 100) {
        self.factory = factory
        self.maxIterations = maxIterations
    }
    
    func calculateOutputs(
        for nodes: [LogicGateNode],
        with connections: [LogicGateConnection]
    ) -> [UUID: Bool] {
        var nodeStates: [UUID: Bool] = [:]
        
        // 入力ノードの初期状態を設定
        for node in nodes where node.type == .input {
            nodeStates[node.id] = node.state
        }
        
        var changed = true
        var iterations = 0
        
        while changed && iterations < maxIterations {
            changed = false
            iterations += 1
            
            for node in nodes where node.type != .input {
                let inputs = getInputsForNode(node.id, from: connections, using: nodeStates)
                
                if let newState = node.type.calculate(inputs: inputs) {
                    if nodeStates[node.id] != newState {
                        nodeStates[node.id] = newState
                        changed = true
                    }
                }
            }
        }
        
        // 未計算ノードの状態を設定
        for node in nodes where node.type != .input && nodeStates[node.id] == nil {
            nodeStates[node.id] = false
        }
        
        return nodeStates
    }
    
    func validateCircuit(
        nodes: [LogicGateNode],
        connections: [LogicGateConnection]
    ) -> CircuitValidationResult {
        var errors: [CircuitError] = []
        var warnings: [CircuitWarning] = []
        
        // 循環参照の検出
        if hasCyclicDependency(nodes: nodes, connections: connections) {
            errors.append(.cyclicDependency)
        }
        
        // 未接続の出力ノードの検出
        let outputNodes = nodes.filter { $0.type == .output }
        let connectedToNodes = Set(connections.map { $0.toNodeId })
        
        for outputNode in outputNodes {
            if !connectedToNodes.contains(outputNode.id) {
                warnings.append(.unusedInput(nodeId: outputNode.id))
            }
        }
        
        // 未使用の入力ノードの検出
        let inputNodes = nodes.filter { $0.type == .input }
        let connectedFromNodes = Set(connections.map { $0.fromNodeId })
        
        for inputNode in inputNodes {
            if !connectedFromNodes.contains(inputNode.id) {
                warnings.append(.unusedInput(nodeId: inputNode.id))
            }
        }
        
        return CircuitValidationResult(
            isValid: errors.isEmpty,
            errors: errors,
            warnings: warnings
        )
    }
    
    func getInputsForNode(
        _ nodeId: UUID,
        from connections: [LogicGateConnection],
        using nodeStates: [UUID: Bool]
    ) -> [Bool] {
        let nodeConnections = connections
            .filter { $0.toNodeId == nodeId }
            .sorted { $0.toInputIndex < $1.toInputIndex }
        
        var inputs: [Bool] = []
        
        for connection in nodeConnections {
            let fromNodeState = nodeStates[connection.fromNodeId] ?? false
            inputs.append(fromNodeState)
        }
        
        return inputs
    }
    
    // MARK: - Private Methods
    
    private func hasCyclicDependency(
        nodes: [LogicGateNode],
        connections: [LogicGateConnection]
    ) -> Bool {
        var visited: Set<UUID> = []
        var recursionStack: Set<UUID> = []
        
        for node in nodes {
            if !visited.contains(node.id) {
                if hasCyclicDependencyDFS(
                    nodeId: node.id,
                    connections: connections,
                    visited: &visited,
                    recursionStack: &recursionStack
                ) {
                    return true
                }
            }
        }
        
        return false
    }
    
    private func hasCyclicDependencyDFS(
        nodeId: UUID,
        connections: [LogicGateConnection],
        visited: inout Set<UUID>,
        recursionStack: inout Set<UUID>
    ) -> Bool {
        visited.insert(nodeId)
        recursionStack.insert(nodeId)
        
        let outgoingConnections = connections.filter { $0.fromNodeId == nodeId }
        
        for connection in outgoingConnections {
            if !visited.contains(connection.toNodeId) {
                if hasCyclicDependencyDFS(
                    nodeId: connection.toNodeId,
                    connections: connections,
                    visited: &visited,
                    recursionStack: &recursionStack
                ) {
                    return true
                }
            } else if recursionStack.contains(connection.toNodeId) {
                return true
            }
        }
        
        recursionStack.remove(nodeId)
        return false
    }
}