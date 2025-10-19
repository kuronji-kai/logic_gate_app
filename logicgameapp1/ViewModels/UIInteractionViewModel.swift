import Foundation
import SwiftUI
import CoreGraphics

/**
 * UI操作とインタラクションを管理するViewModel
 *
 * 単一責任の原則に従い、UIの状態管理、接続操作、メニュー表示、
 * ジェスチャー処理などのUI関連の機能に特化しています。
 *
 * CircuitViewModelとの連携を通じて、ビジネスロジックとUIの分離を維持します。
 */
class UIInteractionViewModel: ObservableObject {
    /// ノード間接続の現在状態（接続中かどうかなど）
    @Published var connectionState = DefaultConnectionState()
    /// 削除対象として選択された接続のID
    @Published var selectedConnectionForDeletion: UUID?
    /// 接続削除メニューの表示状態
    @Published var showingConnectionDeleteMenu = false
    /// 真理値表メニューの表示状態
    @Published var showingTruthTable = false
    /// 名前付き保存メニューの表示状態
    @Published var showingNamedSave = false
    /// チュートリアル一覧メニューの表示状態
    @Published var showingTutorialList = false
    
    /// 接続管理を担当するマネージャー
    private let connectionManager: DefaultConnectionManager
    /// 回路管理を担当するViewModel（循環参照防止のためweak）
    private weak var circuitViewModel: CircuitViewModel?
    
    /**
     * UIInteractionViewModelの初期化
     *
     * 接続管理を担当するDefaultConnectionManagerを受け取ります。
     *
     * - Parameter connectionManager: 接続管理マネージャー
     */
    init(connectionManager: DefaultConnectionManager) {
        self.connectionManager = connectionManager
    }
    
    /**
     * 連携するCircuitViewModelを設定
     *
     * 循環参照を防ぐためにweak参照で保持します。
     *
     * - Parameter circuitViewModel: 連携する回路管理ViewModel
     */
    func setCircuitViewModel(_ circuitViewModel: CircuitViewModel) {
        self.circuitViewModel = circuitViewModel
    }
    
    // MARK: - Connection Management
    
    /**
     * 現在接続操作中かどうかを返す
     */
    var isConnecting: Bool {
        return connectionState.isConnecting
    }
    
    /**
     * 接続開始点の情報を取得
     */
    var connectionStart: (nodeId: UUID, isOutput: Bool, inputIndex: Int?) {
        return connectionState.connectionStart
    }
    
    /**
     * 接続操作を開始
     *
     * 指定されたノードからの接続を開始し、接続状態を更新します。
     *
     * - Parameters:
     *   - fromNodeId: 接続元ノードのID
     *   - isOutput: 出力スロットかどうか
     *   - inputIndex: 入力スロットのインデックス（オプショナル）
     */
    func startConnection(fromNodeId: UUID, isOutput: Bool, inputIndex: Int? = nil) {
        connectionState.startConnection(fromNodeId: fromNodeId, isOutput: isOutput, inputIndex: inputIndex)
    }
    
    /**
     * 接続操作を完了
     *
     * 接続先ノードを指定して接続を完成します。
     * 接続条件（出力→入力）と接続可能性をチェックし、
     * 問題なければ接続を追加します。
     *
     * - Parameters:
     *   - toNodeId: 接続先ノードのID
     *   - isOutput: 出力スロットかどうか
     *   - inputIndex: 入力スロットのインデックス（オプショナル）
     */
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
            #if DEBUG
            print("🔗 接続追加: \(connectionState.connectionStart.nodeId) → \(toNodeId) (入力\(targetInputIndex))")
            #endif
            circuitViewModel?.calculateOutputs()
        } catch {
            print("❌ 接続追加失敗: \(error)")
        }
    }
    
    /**
     * 接続操作をキャンセル
     */
    func cancelConnection() {
        connectionState.cancelConnection()
    }
    
    /**
     * 指定された接続を削除
     *
     * - Parameter connectionId: 削除対象接続のID
     */
    func deleteConnection(connectionId: UUID) {
        do {
            try connectionManager.removeConnection(withId: connectionId)
            circuitViewModel?.calculateOutputs()
        } catch {
            print("Failed to delete connection: \(error)")
        }
    }
    
    /**
     * 接続選択状態をリセット
     */
    func resetConnectionSelection() {
        selectedConnectionForDeletion = nil
    }
    
    // MARK: - Menu State Management
    
    /**
     * 接続削除メニューを表示
     */
    func showConnectionDeleteMenu() {
        showingConnectionDeleteMenu = true
    }
    
    /**
     * 接続削除メニューを非表示
     */
    func hideConnectionDeleteMenu() {
        showingConnectionDeleteMenu = false
    }
    
    /**
     * 真理値表メニューを表示
     */
    func showTruthTable() {
        showingTruthTable = true
    }
    
    /**
     * 真理値表メニューを非表示
     */
    func hideTruthTable() {
        showingTruthTable = false
    }
    
    /**
     * 名前付き保存メニューを表示
     */
    func showNamedSave() {
        showingNamedSave = true
    }
    
    /**
     * 名前付き保存メニューを非表示
     */
    func hideNamedSave() {
        showingNamedSave = false
    }
    
    /**
     * チュートリアル一覧メニューを表示
     */
    func showTutorialList() {
        showingTutorialList = true
    }
    
    /**
     * チュートリアル一覧メニューを非表示
     */
    func hideTutorialList() {
        showingTutorialList = false
    }
    
    // MARK: - Truth Table Validation
    
    /**
     * 真理値表を表示可能かどうかを判定
     *
     * 入力ノードと出力ノードの両方が存在する場合のみ真理値表を表示できます。
     *
     * - Returns: 表示可能な場合true
     */
    func canShowTruthTable() -> Bool {
        guard let circuitViewModel = circuitViewModel else { return false }
        
        let hasInputNodes = !circuitViewModel.getInputNodes().isEmpty
        let hasOutputNodes = !circuitViewModel.getOutputNodes().isEmpty
        
        return hasInputNodes && hasOutputNodes
    }
    
    // MARK: - Connection Validation Helpers
    
    /**
     * 接続の妥当性を検証
     *
     * 指定されたノード間の接続が可能かどうかをチェックし、
     * 詳細な検証結果を返します。
     *
     * - Parameters:
     *   - fromNodeId: 接続元ノードのID
     *   - toNodeId: 接続先ノードのID
     *   - inputIndex: 入力スロットのインデックス
     * - Returns: 検証結果
     */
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
    
    /**
     * 背景タップを処理
     *
     * 接続中の場合は接続をキャンセルし、
     * 通常時は選択状態をクリアします。
     */
    func handleBackgroundTap() {
        if isConnecting {
            cancelConnection()
        } else {
            circuitViewModel?.clearSelection()
            resetConnectionSelection()
        }
    }
    
    /**
     * ノードタップを処理
     *
     * 接続中か通常時かによって異なる処理を実行します。
     *
     * - Parameters:
     *   - nodeId: タップされたノードのID
     *   - location: タップ位置
     */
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
    
    /**
     * 接続中のノードタップを処理
     *
     * 入力スロットがあるノードの場合、空いているスロットを探して接続を完了します。
     *
     * - Parameter node: タップされたノード
     */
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
    
    /**
     * 通常時のノードタップを処理
     *
     * ノードタイプに応じて接続開始または選択切り替えを実行します。
     *
     * - Parameter node: タップされたノード
     */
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
    
    /**
     * スロットタップを処理
     *
     * 接続中の場合は接続完了、通常時は接続開始を実行します。
     *
     * - Parameters:
     *   - node: タップされたノード
     *   - isOutput: 出力スロットかどうか
     *   - inputIndex: 入力スロットのインデックス（オプショナル）
     */
    func handleSlotTap(node: LogicGateNode, isOutput: Bool, inputIndex: Int?) {
        if isConnecting {
            finishConnection(toNodeId: node.id, isOutput: isOutput, inputIndex: inputIndex)
        } else {
            startConnection(fromNodeId: node.id, isOutput: isOutput, inputIndex: inputIndex)
        }
    }
}