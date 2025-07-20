import Foundation
import SwiftUI
import CoreGraphics

class UIInteractionViewModel: ObservableObject {
    @Published var connectionState = DefaultConnectionState()
    @Published var selectedConnectionForDeletion: UUID?
    @Published var showingConnectionDeleteMenu = false
    @Published var showingTruthTable = false
    @Published var showingNamedSave = false
    @Published var showingTutorialList = false
    
    private let connectionManager: DefaultConnectionManager
    private weak var circuitViewModel: CircuitViewModel?
    
    init(connectionManager: DefaultConnectionManager) {
        self.connectionManager = connectionManager
    }
    
    func setCircuitViewModel(_ circuitViewModel: CircuitViewModel) {
        self.circuitViewModel = circuitViewModel
    }
    
    // MARK: - Connection Management
    
    var isConnecting: Bool {
        return connectionState.isConnecting
    }
    
    var connectionStart: (nodeId: UUID, isOutput: Bool, inputIndex: Int?) {
        return connectionState.connectionStart
    }
    
    func startConnection(fromNodeId: UUID, isOutput: Bool, inputIndex: Int? = nil) {
        connectionState.startConnection(fromNodeId: fromNodeId, isOutput: isOutput, inputIndex: inputIndex)
    }
    
    func finishConnection(toNodeId: UUID, isOutput: Bool, inputIndex: Int? = nil) {
        defer {
            connectionState.resetConnectionState()
        }
        
        guard connectionState.connectionStart.isOutput && !isOutput else {
            return
        }
        
        let targetInputIndex = inputIndex ?? 0
        
        // 接続可能性をチェック
        guard connectionManager.canConnect(
            from: connectionState.connectionStart.nodeId,
            to: toNodeId,
            inputIndex: targetInputIndex
        ) else {
            return
        }
        
        let connection = LogicGateConnection(
            fromNodeId: connectionState.connectionStart.nodeId,
            toNodeId: toNodeId,
            toInputIndex: targetInputIndex,
            fromOutputIndex: 0
        )
        
        do {
            try connectionManager.addConnection(connection)
            circuitViewModel?.calculateOutputs()
        } catch {
            print("Failed to add connection: \(error)")
        }
    }
    
    func cancelConnection() {
        connectionState.cancelConnection()
    }
    
    func deleteConnection(connectionId: UUID) {
        do {
            try connectionManager.removeConnection(withId: connectionId)
            circuitViewModel?.calculateOutputs()
        } catch {
            print("Failed to delete connection: \(error)")
        }
    }
    
    func resetConnectionSelection() {
        selectedConnectionForDeletion = nil
    }
    
    // MARK: - Menu State Management
    
    func showConnectionDeleteMenu() {
        showingConnectionDeleteMenu = true
    }
    
    func hideConnectionDeleteMenu() {
        showingConnectionDeleteMenu = false
    }
    
    func showTruthTable() {
        showingTruthTable = true
    }
    
    func hideTruthTable() {
        showingTruthTable = false
    }
    
    func showNamedSave() {
        showingNamedSave = true
    }
    
    func hideNamedSave() {
        showingNamedSave = false
    }
    
    func showTutorialList() {
        showingTutorialList = true
    }
    
    func hideTutorialList() {
        showingTutorialList = false
    }
    
    // MARK: - Truth Table Validation
    
    func canShowTruthTable() -> Bool {
        guard let circuitViewModel = circuitViewModel else { return false }
        
        let hasInputNodes = !circuitViewModel.getInputNodes().isEmpty
        let hasOutputNodes = !circuitViewModel.getOutputNodes().isEmpty
        
        return hasInputNodes && hasOutputNodes
    }
    
    // MARK: - Connection Validation Helpers
    
    func validateConnection(from fromNodeId: UUID, to toNodeId: UUID, inputIndex: Int) -> ConnectionValidationResult {
        let connection = LogicGateConnection(
            fromNodeId: fromNodeId,
            toNodeId: toNodeId,
            toInputIndex: inputIndex,
            fromOutputIndex: 0
        )
        
        guard let circuitViewModel = circuitViewModel else {
            return .invalid(with: [.nodeNotFound(nodeId: fromNodeId)])
        }
        
        return connectionManager.validateConnection(connection, with: circuitViewModel.nodes)
    }
    
    // MARK: - Gesture Handling Support
    
    func handleBackgroundTap() {
        if isConnecting {
            cancelConnection()
        } else {
            circuitViewModel?.clearSelection()
            resetConnectionSelection()
        }
    }
    
    func handleNodeTap(nodeId: UUID, location: CGPoint) {
        guard let circuitViewModel = circuitViewModel,
              let node = circuitViewModel.getNode(by: nodeId) else {
            return
        }
        
        resetConnectionSelection()
        
        if isConnecting {
            handleConnectingNodeTap(node: node)
        } else {
            handleNormalNodeTap(node: node)
        }
    }
    
    private func handleConnectingNodeTap(node: LogicGateNode) {
        if node.type.inputCount > 0 {
            let connections = connectionManager.getConnectionsTo(nodeId: node.id)
            let usedSlots = Set(connections.map { $0.toInputIndex })
            
            if let availableSlot = (0..<node.type.inputCount).first(where: { !usedSlots.contains($0) }) {
                finishConnection(toNodeId: node.id, isOutput: false, inputIndex: availableSlot)
            } else {
                cancelConnection()
            }
        } else {
            cancelConnection()
        }
    }
    
    private func handleNormalNodeTap(node: LogicGateNode) {
        if node.type == .input {
            if node.type.outputCount > 0 {
                startConnection(fromNodeId: node.id, isOutput: true)
            }
        } else if node.type.outputCount > 0 {
            startConnection(fromNodeId: node.id, isOutput: true)
        } else {
            circuitViewModel?.toggleNodeSelection(id: node.id)
        }
    }
    
    func handleSlotTap(node: LogicGateNode, isOutput: Bool, inputIndex: Int?) {
        if isConnecting {
            finishConnection(toNodeId: node.id, isOutput: isOutput, inputIndex: inputIndex)
        } else {
            startConnection(fromNodeId: node.id, isOutput: isOutput, inputIndex: inputIndex)
        }
    }
}