import Foundation
import SwiftUI
import CoreGraphics

class CircuitViewModel: ObservableObject {
    @Published private(set) var nodes: [LogicGateNode] = []
    @Published private(set) var selectedNodes: Set<UUID> = []
    @Published private(set) var recentlyAddedNodeId: UUID?
    
    private let connectionManager: DefaultConnectionManager
    private let calculationEngine: LogicCalculationEngine
    private let factory: LogicGateFactory
    
    var connections: [LogicGateConnection] {
        connectionManager.connections
    }
    
    init(
        connectionManager: DefaultConnectionManager = DefaultConnectionManager(),
        calculationEngine: LogicCalculationEngine = DefaultLogicCalculationEngine(),
        factory: LogicGateFactory = LogicGateFactoryRegistry.shared.factory()
    ) {
        self.connectionManager = connectionManager
        self.calculationEngine = calculationEngine
        self.factory = factory
    }
    
    // MARK: - Node Management
    
    func addNode(type: LogicGateType, at position: CGPoint) {
        let newNode = factory.createNode(type: type, at: position)
        nodes.append(newNode)
        calculateOutputs()
        
        // 新しく追加されたノードを一時的にハイライト
        recentlyAddedNodeId = newNode.id
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.recentlyAddedNodeId = nil
        }
    }
    
    func moveNode(id: UUID, to position: CGPoint) {
        if let index = nodes.firstIndex(where: { $0.id == id }) {
            nodes[index].position = position
        }
    }
    
    func deleteSelectedNodes() {
        let nodesToDelete = selectedNodes
        
        // 関連する接続を削除
        for nodeId in nodesToDelete {
            connectionManager.removeAllConnections(for: nodeId)
        }
        
        // ノードを削除
        nodes.removeAll { nodesToDelete.contains($0.id) }
        selectedNodes.removeAll()
        calculateOutputs()
    }
    
    func clearAll() {
        nodes.removeAll()
        connectionManager.clearAllConnections()
        selectedNodes.removeAll()
        recentlyAddedNodeId = nil
    }
    
    // MARK: - Node Selection
    
    func toggleNodeSelection(id: UUID) {
        if selectedNodes.contains(id) {
            selectedNodes.remove(id)
        } else {
            selectedNodes.insert(id)
        }
        
        updateNodeSelectionState()
    }
    
    func clearSelection() {
        selectedNodes.removeAll()
        updateNodeSelectionState()
    }
    
    private func updateNodeSelectionState() {
        for i in nodes.indices {
            nodes[i].isSelected = selectedNodes.contains(nodes[i].id)
        }
    }
    
    // MARK: - Node State Management
    
    func toggleInputState(nodeId: UUID) {
        if let index = nodes.firstIndex(where: { $0.id == nodeId && $0.type == .input }) {
            nodes[index].state.toggle()
            calculateOutputs()
        }
    }
    
    // MARK: - Circuit Calculation
    
    func calculateOutputs() {
        let nodeStates = calculationEngine.calculateOutputs(for: nodes, with: connections)
        
        var hasChanges = false
        
        for i in nodes.indices {
            if let newState = nodeStates[nodes[i].id] {
                if nodes[i].state != newState {
                    nodes[i].state = newState
                    hasChanges = true
                }
            } else if nodes[i].type != .input {
                if nodes[i].state != false {
                    nodes[i].state = false
                    hasChanges = true
                }
            }
        }
        
        if hasChanges {
            objectWillChange.send()
        }
    }
    
    func forceCalculation() {
        calculateOutputs()
    }
    
    // MARK: - Circuit Validation
    
    func validateCircuit() -> CircuitValidationResult {
        return calculationEngine.validateCircuit(nodes: nodes, connections: connections)
    }
    
    // MARK: - Data Access
    
    func getNode(by id: UUID) -> LogicGateNode? {
        return nodes.first { $0.id == id }
    }
    
    func getInputNodes() -> [LogicGateNode] {
        return nodes.filter { $0.type == .input }
    }
    
    func getOutputNodes() -> [LogicGateNode] {
        return nodes.filter { $0.type == .output }
    }
    
    // MARK: - Batch Operations
    
    func setNodes(_ newNodes: [LogicGateNode]) {
        nodes = newNodes
        selectedNodes.removeAll()
        calculateOutputs()
    }
    
    func setConnections(_ newConnections: [LogicGateConnection]) {
        connectionManager.setConnections(newConnections)
        calculateOutputs()
    }
    
    func setCircuitData(nodes: [LogicGateNode], connections: [LogicGateConnection]) {
        self.nodes = nodes
        connectionManager.setConnections(connections)
        selectedNodes.removeAll()
        calculateOutputs()
    }
}