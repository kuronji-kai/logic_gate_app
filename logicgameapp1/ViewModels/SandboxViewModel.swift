import Foundation
import SwiftUI
import Combine
import CoreGraphics

class SandboxViewModel: ObservableObject {
    // 分解されたViewModel群
    let circuitViewModel: CircuitViewModel
    let uiInteractionViewModel: UIInteractionViewModel
    let persistenceViewModel: PersistenceViewModel
    
    // 外部依存（チュートリアルとヒント）
    var tutorialProgress: TutorialProgress
    @Published var hintSystem = HintSystem()
    
    // 依存性注入用のイニシャライザ
    init(
        connectionManager: DefaultConnectionManager = DefaultConnectionManager(),
        calculationEngine: LogicCalculationEngine = DefaultLogicCalculationEngine(),
        factory: LogicGateFactory = DefaultLogicGateFactory(),
        repository: UserDefaultsSandboxRepository = UserDefaultsSandboxRepository(),
        tutorialProgress: TutorialProgress? = nil
    ) {
        self.circuitViewModel = CircuitViewModel(
            connectionManager: connectionManager,
            calculationEngine: calculationEngine,
            factory: factory
        )
        
        self.uiInteractionViewModel = UIInteractionViewModel(
            connectionManager: connectionManager
        )
        
        self.persistenceViewModel = PersistenceViewModel(repository: repository)
        
        self.tutorialProgress = tutorialProgress ?? TutorialProgress()
        
        // ViewModelの相互参照を設定
        self.uiInteractionViewModel.setCircuitViewModel(self.circuitViewModel)
        self.persistenceViewModel.setCircuitViewModel(self.circuitViewModel)
        
        // ヒントシステムの更新を監視
        observeCircuitChanges()
    }
    
    // MARK: - Legacy Compatibility Methods
    // 既存のViewが期待するプロパティとメソッドを提供
    
    var nodes: [LogicGateNode] {
        circuitViewModel.nodes
    }
    
    var connections: [LogicGateConnection] {
        circuitViewModel.connections
    }
    
    var selectedNodes: Set<UUID> {
        circuitViewModel.selectedNodes
    }
    
    var isConnecting: Bool {
        uiInteractionViewModel.isConnecting
    }
    
    var connectionStart: (nodeId: UUID, isOutput: Bool, inputIndex: Int?) {
        uiInteractionViewModel.connectionStart
    }
    
    var selectedConnectionForDeletion: UUID? {
        uiInteractionViewModel.selectedConnectionForDeletion
    }
    
    var recentlyAddedNodeId: UUID? {
        circuitViewModel.recentlyAddedNodeId
    }
    
    // MARK: - Node Management
    
    func addNode(type: LogicGateType, at position: CGPoint) {
        circuitViewModel.addNode(type: type, at: position)
    }
    
    func moveNode(id: UUID, to position: CGPoint) {
        circuitViewModel.moveNode(id: id, to: position)
    }

    func updateNodeName(id: UUID, name: String) {
        circuitViewModel.updateNodeName(id: id, name: name)
    }

    func toggleNodeSelection(id: UUID) {
        circuitViewModel.toggleNodeSelection(id: id)
    }
    
    func deleteSelectedNodes() {
        circuitViewModel.deleteSelectedNodes()
    }

    func connectSelectedNodes() -> Bool {
        return circuitViewModel.connectSelectedNodes()
    }

    func clearAll() {
        circuitViewModel.clearAll()
    }
    
    func toggleInputState(nodeId: UUID) {
        circuitViewModel.toggleInputState(nodeId: nodeId)
    }
    
    // MARK: - Connection Management
    
    func startConnection(fromNodeId: UUID, isOutput: Bool, inputIndex: Int? = nil) {
        uiInteractionViewModel.startConnection(fromNodeId: fromNodeId, isOutput: isOutput, inputIndex: inputIndex)
    }
    
    func finishConnection(toNodeId: UUID, isOutput: Bool, inputIndex: Int? = nil) {
        uiInteractionViewModel.finishConnection(toNodeId: toNodeId, isOutput: isOutput, inputIndex: inputIndex)
    }
    
    func cancelConnection() {
        uiInteractionViewModel.cancelConnection()
    }
    
    func deleteConnection(connectionId: UUID) {
        uiInteractionViewModel.deleteConnection(connectionId: connectionId)
    }
    
    func resetConnectionSelection() {
        uiInteractionViewModel.resetConnectionSelection()
    }
    
    // MARK: - Persistence
    
    func saveToSlot(_ slotNumber: Int) {
        persistenceViewModel.saveToSlot(slotNumber)
    }
    
    func loadFromSlot(_ slotNumber: Int) {
        persistenceViewModel.loadFromSlot(slotNumber)
    }
    
    func hasDataInSlot(_ slotNumber: Int) -> Bool {
        return persistenceViewModel.hasDataInSlot(slotNumber)
    }
    
    func clearSlot(_ slotNumber: Int) {
        persistenceViewModel.clearSlot(slotNumber)
    }
    
    // MARK: - Tutorial Integration
    
    func setTutorialProgress(_ tutorialProgress: TutorialProgress) {
        self.tutorialProgress = tutorialProgress
    }
    
    // MARK: - Calculation
    
    func calculateOutputs() {
        circuitViewModel.calculateOutputs()
    }
    
    func forceCalculation() {
        circuitViewModel.forceCalculation()
    }
    
    // MARK: - Private Methods
    
    private func observeCircuitChanges() {
        // CircuitViewModelの変更を監視してSandboxViewModelにも通知を転送
        circuitViewModel.objectWillChange.sink { [weak self] _ in
            guard let self = self else { return }
            DispatchQueue.main.async {
                // SandboxViewModelにも変更を通知
                self.objectWillChange.send()
                // ヒントシステムを更新
                self.hintSystem.analyzeCircuit(nodes: self.nodes, connections: self.connections)
            }
        }
        .store(in: &cancellables)
        
        // UIInteractionViewModelの変更も監視
        uiInteractionViewModel.objectWillChange.sink { [weak self] _ in
            guard let self = self else { return }
            DispatchQueue.main.async {
                self.objectWillChange.send()
            }
        }
        .store(in: &cancellables)
        
        // PersistenceViewModelの変更も監視
        persistenceViewModel.objectWillChange.sink { [weak self] _ in
            guard let self = self else { return }
            DispatchQueue.main.async {
                self.objectWillChange.send()
            }
        }
        .store(in: &cancellables)
    }
    
    private var cancellables = Set<AnyCancellable>()
}

// MARK: - Convenience Extensions

extension SandboxViewModel {
    // 真理値表の表示が可能かチェック
    var canShowTruthTable: Bool {
        uiInteractionViewModel.canShowTruthTable()
    }
    
    // 回路の検証
    func validateCircuit() -> CircuitValidationResult {
        return circuitViewModel.validateCircuit()
    }
    
    // エラーメッセージの取得
    var lastErrorMessage: String? {
        return persistenceViewModel.lastErrorMessage
    }
    
    // ローディング状態
    var isLoading: Bool {
        return persistenceViewModel.isLoading
    }
    
    var isSaving: Bool {
        return persistenceViewModel.isSaving
    }
}