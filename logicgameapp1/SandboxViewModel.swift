import Foundation
import SwiftUI

class SandboxViewModel: ObservableObject {
    @Published var nodes: [LogicGateNode] = []
    @Published var connections: [LogicGateConnection] = []
    @Published var selectedNodes: Set<UUID> = []
    @Published var isConnecting = false
    @Published var connectionStart: (nodeId: UUID, isOutput: Bool, inputIndex: Int?) = (UUID(), false, nil)
    @Published var selectedConnectionForDeletion: UUID? = nil
    @Published var recentlyAddedNodeId: UUID? = nil
    
    // チュートリアル機能
    var tutorialProgress: TutorialProgress
    
    // ヒントシステム
    @Published var hintSystem = HintSystem()
    
    private let maxSlots = 5
    
    init(tutorialProgress: TutorialProgress? = nil) {
        self.tutorialProgress = tutorialProgress ?? TutorialProgress()
    }
    
    func setTutorialProgress(_ tutorialProgress: TutorialProgress) {
        self.tutorialProgress = tutorialProgress
    }
    
    func addNode(type: LogicGateType, at position: CGPoint) {
        let newNode = LogicGateNode(type: type, position: position)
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
    
    func updateNodePosition(nodeId: UUID, position: CGPoint) {
        if let index = nodes.firstIndex(where: { $0.id == nodeId }) {
            nodes[index].position = position
        }
    }
    
    func toggleNodeSelection(id: UUID) {
        if selectedNodes.contains(id) {
            selectedNodes.remove(id)
        } else {
            selectedNodes.insert(id)
        }
        
        for i in nodes.indices {
            nodes[i].isSelected = selectedNodes.contains(nodes[i].id)
        }
    }
    
    func deleteSelectedNodes() {
        let nodesToDelete = selectedNodes
        connections.removeAll { connection in
            nodesToDelete.contains(connection.fromNodeId) || nodesToDelete.contains(connection.toNodeId)
        }
        nodes.removeAll { nodesToDelete.contains($0.id) }
        selectedNodes.removeAll()
        calculateOutputs()
    }
    
    func startConnection(fromNodeId: UUID, isOutput: Bool, inputIndex: Int? = nil, outputIndex: Int = 0) {
        isConnecting = true
        connectionStart = (fromNodeId, isOutput, inputIndex)
    }
    
    func finishConnection(toNodeId: UUID, isOutput: Bool, inputIndex: Int? = nil) {
        defer {
            isConnecting = false
            connectionStart = (UUID(), false, nil)
        }
        
        if connectionStart.isOutput && !isOutput {
            let targetInputIndex = inputIndex ?? 0
            
            // 接続先の入力が既に使用されているかチェック
            if !canConnectToInput(toNodeId: toNodeId, inputIndex: targetInputIndex) {
                return
            }
            
            let connection = LogicGateConnection(
                fromNodeId: connectionStart.nodeId,
                toNodeId: toNodeId,
                toInputIndex: targetInputIndex,
                fromOutputIndex: 0
            )
            
            connections.append(connection)
            calculateOutputs()
        }
    }
    
    func cancelConnection() {
        isConnecting = false
        connectionStart = (UUID(), false, nil)
    }
    
    func deleteConnection(connectionId: UUID) {
        connections.removeAll { $0.id == connectionId }
        calculateOutputs()
    }
    
    // 接続線をタップして削除する機能
    func deleteConnectionByLine(fromNodeId: UUID, toNodeId: UUID, toInputIndex: Int) {
        connections.removeAll { connection in
            connection.fromNodeId == fromNodeId &&
            connection.toNodeId == toNodeId &&
            connection.toInputIndex == toInputIndex
        }
        calculateOutputs()
    }
    
    // 1つの出力から複数の入力への接続を許可
    func canConnectFromOutput(fromNodeId: UUID) -> Bool {
        // 出力ノードからは複数接続可能
        return true
    }
    
    // 1つの入力には1つの接続のみ許可
    func canConnectToInput(toNodeId: UUID, inputIndex: Int) -> Bool {
        return !connections.contains { connection in
            connection.toNodeId == toNodeId && connection.toInputIndex == inputIndex
        }
    }
    
    
    // 接続選択をリセット
    func resetConnectionSelection() {
        selectedConnectionForDeletion = nil
    }
    
    func toggleInputState(nodeId: UUID) {
        if let index = nodes.firstIndex(where: { $0.id == nodeId && $0.type == .input }) {
            nodes[index].state.toggle()
            calculateOutputs()
        }
    }
    
    func calculateOutputs() {
        var nodeStates: [UUID: Bool] = [:]
        
        for node in nodes {
            if node.type == .input {
                nodeStates[node.id] = node.state
            }
        }
        
        var changed = true
        var iterations = 0
        let maxIterations = 100
        
        while changed && iterations < maxIterations {
            changed = false
            iterations += 1
            
            for node in nodes {
                if node.type != .input {
                    let inputs = getInputsForNode(node.id, nodeStates: nodeStates)
                    
                    if let newState = node.type.calculate(inputs: inputs) {
                        if nodeStates[node.id] != newState {
                            nodeStates[node.id] = newState
                            changed = true
                            
                        }
                    }
                }
            }
        }
        
        var hasChanges = false
        
        for i in nodes.indices {
            if let newState = nodeStates[nodes[i].id] {
                if nodes[i].state != newState {
                    nodes[i].state = newState
                    hasChanges = true
                }
            } else if nodes[i].type != .input {
                // 入力ノード以外で状態が設定されていない場合はfalseにする
                if nodes[i].state != false {
                    nodes[i].state = false
                    hasChanges = true
                }
            }
        }
        
        // 変更があった場合はSwiftUIに明示的に通知
        if hasChanges {
            objectWillChange.send()
        }
        
        // ヒント分析を実行
        hintSystem.analyzeCircuit(nodes: nodes, connections: connections)
    }
    
    private func getInputsForNode(_ nodeId: UUID, nodeStates: [UUID: Bool]? = nil) -> [Bool] {
        let nodeConnections = connections.filter { $0.toNodeId == nodeId }.sorted { $0.toInputIndex < $1.toInputIndex }
        
        guard let node = nodes.first(where: { $0.id == nodeId }) else { 
            return [] 
        }
        
        // 接続されている入力のみを返す（未接続スロットは含めない）
        var connectedInputs: [Bool] = []
        
        for connection in nodeConnections {
            if let fromNode = nodes.first(where: { $0.id == connection.fromNodeId }) {
                // nodeStatesが提供されている場合はそれを使用、そうでなければfromNode.stateを使用
                let fromNodeState = nodeStates?[connection.fromNodeId] ?? fromNode.state
                connectedInputs.append(fromNodeState)
                
            }
        }
        
        
        return connectedInputs
    }
    
    
    func saveToSlot(_ slotNumber: Int) {
        guard slotNumber >= 0 && slotNumber < maxSlots else { return }
        
        let saveData = SandboxSaveData(nodes: nodes, connections: connections)
        
        if let encoded = try? JSONEncoder().encode(saveData) {
            UserDefaults.standard.set(encoded, forKey: "sandbox_slot_\(slotNumber)")
        }
    }
    
    func loadFromSlot(_ slotNumber: Int) {
        guard slotNumber >= 0 && slotNumber < maxSlots else { return }
        
        if let data = UserDefaults.standard.data(forKey: "sandbox_slot_\(slotNumber)"),
           let saveData = try? JSONDecoder().decode(SandboxSaveData.self, from: data) {
            self.nodes = saveData.nodes
            self.connections = saveData.connections
            self.selectedNodes.removeAll()
            calculateOutputs()
        }
    }
    
    func hasDataInSlot(_ slotNumber: Int) -> Bool {
        guard slotNumber >= 0 && slotNumber < maxSlots else { return false }
        return UserDefaults.standard.data(forKey: "sandbox_slot_\(slotNumber)") != nil
    }
    
    func clearSlot(_ slotNumber: Int) {
        guard slotNumber >= 0 && slotNumber < maxSlots else { return }
        UserDefaults.standard.removeObject(forKey: "sandbox_slot_\(slotNumber)")
    }
    
    func clearAll() {
        nodes.removeAll()
        connections.removeAll()
        selectedNodes.removeAll()
    }
    
    func forceCalculation() {
        calculateOutputs()
    }
}

struct SandboxSaveData: Codable {
    let nodes: [LogicGateNode]
    let connections: [LogicGateConnection]
}
