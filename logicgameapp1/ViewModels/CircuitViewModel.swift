import Foundation
import SwiftUI
import CoreGraphics

/**
 * 論理回路の状態と操作を管理するViewModel
 *
 * 単一責任の原則に従い、論理回路の中核機能（ノード管理、状態計算、選択処理）
 * のみに特化して設計されています。
 *
 * MVVM アーキテクチャのViewModel層として、UIとビジネスロジックを分離し、
 * ObservableObject プロトコルにより SwiftUI との連携を提供します。
 */
class CircuitViewModel: ObservableObject {
    /// 回路内の論理ゲートノード配列（UIから監視可能）
    @Published private(set) var nodes: [LogicGateNode] = []
    /// 現在選択されているノードのID集合
    @Published private(set) var selectedNodes: Set<UUID> = []
    /// 最近追加されたノードのID（ハイライト表示用）
    @Published private(set) var recentlyAddedNodeId: UUID?
    
    /// ノード間接続の管理を担当するマネージャー
    private let connectionManager: DefaultConnectionManager
    /// 回路の論理計算を実行するエンジン
    private let calculationEngine: LogicCalculationEngine
    /// ノード生成を担当するファクトリー
    private let factory: LogicGateFactory
    
    /// 現在の接続情報（ConnectionManagerから取得）
    var connections: [LogicGateConnection] {
        connectionManager.connections
    }
    
    /**
     * CircuitViewModelの初期化
     *
     * 依存性注入により、接続管理、計算エンジン、ファクトリーを受け取ります。
     * テスト時にはモックオブジェクトを注入可能です。
     *
     * - Parameters:
     *   - connectionManager: 接続管理を担当するマネージャー
     *   - calculationEngine: 論理計算を実行するエンジン
     *   - factory: ノード生成を担当するファクトリー
     */
    init(
        connectionManager: DefaultConnectionManager = DefaultConnectionManager(),
        calculationEngine: LogicCalculationEngine = DefaultLogicCalculationEngine(),
        factory: LogicGateFactory = DefaultLogicGateFactory()
    ) {
        self.connectionManager = connectionManager
        self.calculationEngine = calculationEngine
        self.factory = factory
    }
    
    // MARK: - Node Management
    
    /**
     * 指定タイプのノードを指定位置に追加
     *
     * ファクトリーパターンを使用してノードを生成し、
     * 追加後に回路全体の状態を再計算します。
     *
     * - Parameters:
     *   - type: 追加する論理ゲートのタイプ
     *   - position: ノードの配置位置
     */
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
    
    /**
     * 指定ノードを新しい位置に移動
     *
     * - Parameters:
     *   - id: 移動対象ノードのID
     *   - position: 新しい位置座標
     */
    func moveNode(id: UUID, to position: CGPoint) {
        if let index = nodes.firstIndex(where: { $0.id == id }) {
            nodes[index].position = position
        }
    }

    /**
     * 指定ノードの名前を更新
     *
     * - Parameters:
     *   - id: 更新対象ノードのID
     *   - name: 新しい名前
     */
    func updateNodeName(id: UUID, name: String) {
        if let index = nodes.firstIndex(where: { $0.id == id }) {
            nodes[index].name = name
        }
    }
    
    /**
     * 選択中のノードを削除
     *
     * ノード削除時には関連する接続も自動的に削除し、
     * 回路の整合性を維持します。
     */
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

    /**
     * 選択された2つのノードを接続
     *
     * 選択されたノードが正確に2つの場合、自動的に接続方向を判定して接続します。
     * - 出力を持つノード → 入力を持つノード
     * - 入力ノード → 他のノード
     *
     * - Returns: 接続に成功した場合true、失敗した場合false
     */
    func connectSelectedNodes() -> Bool {
        guard selectedNodes.count == 2 else { return false }

        let selectedNodeArray = selectedNodes.compactMap { id in nodes.first { $0.id == id } }
        guard selectedNodeArray.count == 2 else { return false }

        let node1 = selectedNodeArray[0]
        let node2 = selectedNodeArray[1]

        // 接続方向を判定
        var fromNode: LogicGateNode?
        var toNode: LogicGateNode?

        // 出力を持つノードから入力を持つノードへ接続
        if node1.type.outputCount > 0 && node2.type.inputCount > 0 {
            fromNode = node1
            toNode = node2
        } else if node2.type.outputCount > 0 && node1.type.inputCount > 0 {
            fromNode = node2
            toNode = node1
        } else {
            // 接続できない組み合わせ
            return false
        }

        guard let from = fromNode, let to = toNode else { return false }

        // 空いている入力スロットを探す
        let usedSlots = connectionManager.connections.filter { $0.toNodeId == to.id }.map { $0.toInputIndex }
        guard let availableSlot = (0..<to.type.inputCount).first(where: { !usedSlots.contains($0) }) else {
            // 空きスロットがない
            return false
        }

        // 接続を作成
        let connection = LogicGateConnection(
            fromNodeId: from.id,
            toNodeId: to.id,
            toInputIndex: availableSlot
        )

        do {
            try connectionManager.addConnection(connection)
            calculateOutputs()
            selectedNodes.removeAll()
            updateNodeSelectionState()
            return true
        } catch {
            return false
        }
    }
    
    /**
     * 回路全体をクリア
     *
     * 全てのノード、接続、選択状態をリセットし、
     * 初期状態に戻します。
     */
    func clearAll() {
        nodes.removeAll()
        connectionManager.clearAllConnections()
        selectedNodes.removeAll()
        recentlyAddedNodeId = nil
    }
    
    // MARK: - Node Selection
    
    /**
     * ノードの選択状態を切り替え
     *
     * 選択済みノードは選択解除、未選択ノードは選択状態にします。
     * マルチ選択に対応しています。
     *
     * - Parameter id: 対象ノードのID
     */
    func toggleNodeSelection(id: UUID) {
        if selectedNodes.contains(id) {
            selectedNodes.remove(id)
        } else {
            selectedNodes.insert(id)
        }
        
        updateNodeSelectionState()
    }
    
    /**
     * 全ノードの選択を解除
     */
    func clearSelection() {
        selectedNodes.removeAll()
        updateNodeSelectionState()
    }
    
    /**
     * ノードの選択状態を内部データに反映
     *
     * selectedNodes の状態を各ノードの isSelected プロパティに同期します。
     */
    private func updateNodeSelectionState() {
        for i in nodes.indices {
            nodes[i].isSelected = selectedNodes.contains(nodes[i].id)
        }
    }
    
    // MARK: - Node State Management
    
    /**
     * 入力ノードの状態を切り替え
     *
     * 入力ノードのON/OFF状態を反転し、回路全体の状態を再計算します。
     *
     * - Parameter nodeId: 対象入力ノードのID
     */
    func toggleInputState(nodeId: UUID) {
        if let index = nodes.firstIndex(where: { $0.id == nodeId && $0.type == .input }) {
            nodes[index].state.toggle()
            #if DEBUG
            print("🎛️ 入力ノード '\(nodes[index].name)' の状態変更: \(nodes[index].state)")
            #endif
            calculateOutputs()
        }
    }
    
    // MARK: - Circuit Calculation
    
    /**
     * 回路全体の状態を計算・更新
     *
     * 論理計算エンジンを使用して全ノードの出力状態を計算し、
     * 変更があった場合のみUIに更新通知を送信します。
     *
     * 入力ノードの状態は計算対象外として保持されます。
     */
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
    
    /**
     * 回路状態の強制再計算
     *
     * 通常の calculateOutputs() と同じ処理を実行します。
     * 外部から明示的に再計算を要求する際に使用。
     */
    func forceCalculation() {
        calculateOutputs()
    }
    
    // MARK: - Circuit Validation
    
    /**
     * 回路の構造的妥当性を検証
     *
     * 循環参照、未接続ノード、構造的問題を検出し、
     * 詳細な検証結果を返します。
     *
     * - Returns: エラーと警告を含む検証結果
     */
    func validateCircuit() -> CircuitValidationResult {
        return calculationEngine.validateCircuit(nodes: nodes, connections: connections)
    }
    
    // MARK: - Data Access
    
    /**
     * IDを指定してノードを取得
     *
     * - Parameter id: 取得対象ノードのID
     * - Returns: 見つかったノード、存在しない場合はnil
     */
    func getNode(by id: UUID) -> LogicGateNode? {
        return nodes.first { $0.id == id }
    }
    
    /**
     * 全ての入力ノードを取得
     *
     * - Returns: 入力タイプのノード配列
     */
    func getInputNodes() -> [LogicGateNode] {
        return nodes.filter { $0.type == .input }
    }
    
    /**
     * 全ての出力ノードを取得
     *
     * - Returns: 出力タイプのノード配列
     */
    func getOutputNodes() -> [LogicGateNode] {
        return nodes.filter { $0.type == .output }
    }
    
    // MARK: - Batch Operations
    
    /**
     * ノード配列を一括設定
     *
     * 既存のノードを全て置き換え、選択状態をクリアして再計算を実行します。
     * 主にデータロード時に使用されます。
     *
     * - Parameter newNodes: 新しいノード配列
     */
    func setNodes(_ newNodes: [LogicGateNode]) {
        nodes = newNodes
        selectedNodes.removeAll()
        calculateOutputs()
    }
    
    /**
     * 接続情報を一括設定
     *
     * ConnectionManagerを通じて接続情報を設定し、回路状態を再計算します。
     *
     * - Parameter newConnections: 新しい接続配列
     */
    func setConnections(_ newConnections: [LogicGateConnection]) {
        connectionManager.setConnections(newConnections)
        calculateOutputs()
    }
    
    /**
     * 回路データを一括設定
     *
     * ノードと接続情報を同時に設定し、完全な回路状態を復元します。
     * 保存データのロード時に使用されます。
     *
     * - Parameters:
     *   - nodes: 復元するノード配列
     *   - connections: 復元する接続配列
     */
    func setCircuitData(nodes: [LogicGateNode], connections: [LogicGateConnection]) {
        self.nodes = nodes
        connectionManager.setConnections(connections)
        selectedNodes.removeAll()
        calculateOutputs()
    }
}