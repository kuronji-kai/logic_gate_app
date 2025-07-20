import Foundation

/**
 * ConnectionManagerプロトコルのデフォルト実装
 *
 * ノード間の接続の作成、削除、検証を担当し、接続の整合性と制約条件の維持を責務とします。
 * ObservableObjectとしてSwiftUIとの連携を提供し、接続変更のUI更新を自動化します。
 *
 * 単一責任の原則に従い、接続管理のみに特化した設計です。
 */
class DefaultConnectionManager: ConnectionManager, ObservableObject {
    /// 管理されている接続の配列（UIから監視可能）
    @Published private(set) var connections: [LogicGateConnection] = []
    
    /**
     * 新しい接続を追加
     *
     * 接続の妥当性チェックは呼び出し側で実行されることを想定しています。
     *
     * - Parameter connection: 追加する接続
     * - Throws: 接続が無効な場合にConnectionErrorをスロー
     */
    func addConnection(_ connection: LogicGateConnection) throws {
        connections.append(connection)
    }
    
    /**
     * IDを指定して接続を削除
     *
     * - Parameter id: 削除する接続のID
     * - Throws: 接続が見つからない場合にエラーをスロー
     */
    func removeConnection(withId id: UUID) throws {
        connections.removeAll { $0.id == id }
    }
    
    /**
     * 送信元・受信先・入力インデックスを指定して接続を削除
     *
     * - Parameters:
     *   - fromNodeId: 送信元ノードのID
     *   - toNodeId: 受信先ノードのID
     *   - inputIndex: 受信先の入力インデックス
     * - Throws: 接続が見つからない場合にエラーをスロー
     */
    func removeConnection(from fromNodeId: UUID, to toNodeId: UUID, inputIndex: Int) throws {
        connections.removeAll { connection in
            connection.fromNodeId == fromNodeId &&
            connection.toNodeId == toNodeId &&
            connection.toInputIndex == inputIndex
        }
    }
    
    /**
     * 指定ノードに関連する全ての接続を削除
     *
     * ノード削除時に関連接続をクリーンアップするために使用します。
     * 送信元と受信先の両方の接続を削除します。
     *
     * - Parameter nodeId: 対象ノードのID
     */
    func removeAllConnections(for nodeId: UUID) {
        connections.removeAll { connection in
            connection.fromNodeId == nodeId || connection.toNodeId == nodeId
        }
    }
    
    /**
     * 指定された接続が作成可能かどうかを判定
     *
     * 基本的な制約（自己接続禁止、入力スロットの重複禁止）をチェックします。
     * より詳細な検証はvalidateConnectionメソッドで実行します。
     *
     * - Parameters:
     *   - fromNodeId: 送信元ノードのID
     *   - toNodeId: 受信先ノードのID
     *   - inputIndex: 受信先の入力インデックス
     * - Returns: 接続可能な場合true
     */
    func canConnect(from fromNodeId: UUID, to toNodeId: UUID, inputIndex: Int) -> Bool {
        // 自分自身への接続は禁止
        if fromNodeId == toNodeId {
            return false
        }
        
        // 入力スロットが既に使用されているかチェック
        let isInputOccupied = connections.contains { connection in
            connection.toNodeId == toNodeId && connection.toInputIndex == inputIndex
        }
        
        return !isInputOccupied
    }
    
    /**
     * 指定ノードへの入力接続を取得
     *
     * - Parameter nodeId: 対象ノードのID
     * - Returns: そのノードへの接続配列
     */
    func getConnectionsTo(nodeId: UUID) -> [LogicGateConnection] {
        return connections.filter { $0.toNodeId == nodeId }
    }
    
    /**
     * 指定ノードからの出力接続を取得
     *
     * - Parameter nodeId: 対象ノードのID
     * - Returns: そのノードからの接続配列
     */
    func getConnectionsFrom(nodeId: UUID) -> [LogicGateConnection] {
        return connections.filter { $0.fromNodeId == nodeId }
    }
    
    /**
     * 接続の妥当性を検証
     *
     * 指定された接続が制約条件を満たしているかを詳細にチェックします。
     * ノードの存在、入出力サポート、インデックスの有効性、重複接続などを確認します。
     *
     * - Parameters:
     *   - connection: 検証する接続
     *   - nodes: 関連するノードの配列
     * - Returns: 検証結果（エラーの詳細情報を含む）
     */
    func validateConnection(_ connection: LogicGateConnection, with nodes: [LogicGateNode]) -> ConnectionValidationResult {
        var errors: [ConnectionError] = []
        
        // ノードの存在確認
        guard let fromNode = nodes.first(where: { $0.id == connection.fromNodeId }) else {
            errors.append(.nodeNotFound(nodeId: connection.fromNodeId))
            return .invalid(with: errors)
        }
        
        guard let toNode = nodes.first(where: { $0.id == connection.toNodeId }) else {
            errors.append(.nodeNotFound(nodeId: connection.toNodeId))
            return .invalid(with: errors)
        }
        
        // 自己接続チェック
        if connection.fromNodeId == connection.toNodeId {
            errors.append(.selfConnection(nodeId: connection.fromNodeId))
        }
        
        // 出力サポートチェック
        if fromNode.type.outputCount == 0 {
            errors.append(.outputNotSupported(nodeId: connection.fromNodeId))
        }
        
        // 入力サポートチェック
        if toNode.type.inputCount == 0 {
            errors.append(.inputNotSupported(nodeId: connection.toNodeId))
        }
        
        // 入力インデックスの有効性チェック
        if connection.toInputIndex >= toNode.type.inputCount {
            errors.append(.invalidInputIndex(
                nodeId: connection.toNodeId,
                inputIndex: connection.toInputIndex,
                maxIndex: toNode.type.inputCount - 1
            ))
        }
        
        // 既存接続の重複チェック
        if connections.contains(where: { existingConnection in
            existingConnection.toNodeId == connection.toNodeId &&
            existingConnection.toInputIndex == connection.toInputIndex
        }) {
            errors.append(.inputAlreadyConnected(
                nodeId: connection.toNodeId,
                inputIndex: connection.toInputIndex
            ))
        }
        
        return errors.isEmpty ? .valid : .invalid(with: errors)
    }
    
    // MARK: - Batch Operations
    
    /**
     * 接続配列を一括設定
     *
     * 既存の接続を全て置き換え、新しい接続配列で置き換えます。
     * 主にデータロード時に使用されます。
     *
     * - Parameter newConnections: 新しい接続配列
     */
    func setConnections(_ newConnections: [LogicGateConnection]) {
        connections = newConnections
    }
    
    /**
     * 全ての接続をクリア
     */
    func clearAllConnections() {
        connections.removeAll()
    }
    
    /**
     * 複数の接続を一括追加
     *
     * 各接続に対してaddConnectionを実行します。
     * 一つでもエラーが発生した場合、その時点で処理を停止します。
     *
     * - Parameter newConnections: 追加する接続配列
     * - Throws: いずれかの接続追加に失敗した場合にエラーをスロー
     */
    func addConnections(_ newConnections: [LogicGateConnection]) throws {
        for connection in newConnections {
            try addConnection(connection)
        }
    }
}

// MARK: - Connection State Management

/**
 * 接続状態のデフォルト実装
 *
 * UIでの接続操作中の状態を管理します。
 * 接続開始から完了またはキャンセルまでの一連の操作を追跡します。
 */
struct DefaultConnectionState: ConnectionState {
    /// 現在接続操作中かどうか
    var isConnecting: Bool = false
    /// 接続開始点の情報（ノードID、出力かどうか、入力インデックス）
    var connectionStart: (nodeId: UUID, isOutput: Bool, inputIndex: Int?) = (UUID(), false, nil)
    
    /**
     * 接続操作を開始
     *
     * - Parameters:
     *   - fromNodeId: 接続元ノードのID
     *   - isOutput: 出力スロットかどうか
     *   - inputIndex: 入力スロットのインデックス（オプショナル）
     */
    mutating func startConnection(fromNodeId: UUID, isOutput: Bool, inputIndex: Int?) {
        isConnecting = true
        connectionStart = (fromNodeId, isOutput, inputIndex)
    }
    
    /**
     * 接続操作をキャンセル
     */
    mutating func cancelConnection() {
        resetConnectionState()
    }
    
    /**
     * 接続状態をリセット
     */
    mutating func resetConnectionState() {
        isConnecting = false
        connectionStart = (UUID(), false, nil)
    }
}