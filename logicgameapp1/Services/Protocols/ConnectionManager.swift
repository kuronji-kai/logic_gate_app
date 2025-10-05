import Foundation

/**
 * ノード間の接続を管理するマネージャー
 *
 * 論理ゲートノード間の接続の作成、削除、検証を担当し、
 * 接続の整合性と制約条件の維持を責務とします。
 *
 * 単一責任の原則に従い、接続管理のみに特化した設計となっています。
 */
protocol ConnectionManager {
    /// 現在管理されている接続の配列
    var connections: [LogicGateConnection] { get }
    
    /**
     * 新しい接続を追加
     *
     * - Parameter connection: 追加する接続
     * - Throws: 接続が無効な場合にConnectionErrorをスロー
     */
    func addConnection(_ connection: LogicGateConnection) throws
    
    /**
     * IDを指定して接続を削除
     *
     * - Parameter id: 削除する接続のID
     * - Throws: 接続が見つからない場合にエラーをスロー
     */
    func removeConnection(withId id: UUID) throws
    
    /**
     * 送信元・受信先・入力インデックスを指定して接続を削除
     *
     * - Parameters:
     *   - fromNodeId: 送信元ノードのID
     *   - toNodeId: 受信先ノードのID
     *   - inputIndex: 受信先の入力インデックス
     * - Throws: 接続が見つからない場合にエラーをスロー
     */
    func removeConnection(from fromNodeId: UUID, to toNodeId: UUID, inputIndex: Int) throws
    
    /**
     * 指定ノードに関連する全ての接続を削除
     *
     * ノード削除時に関連接続をクリーンアップするために使用します。
     *
     * - Parameter nodeId: 対象ノードのID
     */
    func removeAllConnections(for nodeId: UUID)
    
    /**
     * 指定された接続が作成可能かどうかを判定
     *
     * - Parameters:
     *   - fromNodeId: 送信元ノードのID
     *   - toNodeId: 受信先ノードのID
     *   - inputIndex: 受信先の入力インデックス
     * - Returns: 接続可能な場合true
     */
    func canConnect(from fromNodeId: UUID, to toNodeId: UUID, inputIndex: Int) -> Bool
    
    /**
     * 指定ノードへの入力接続を取得
     *
     * - Parameter nodeId: 対象ノードのID
     * - Returns: そのノードへの接続配列
     */
    func getConnectionsTo(nodeId: UUID) -> [LogicGateConnection]
    
    /**
     * 指定ノードからの出力接続を取得
     *
     * - Parameter nodeId: 対象ノードのID
     * - Returns: そのノードからの接続配列
     */
    func getConnectionsFrom(nodeId: UUID) -> [LogicGateConnection]
    
    /**
     * 接続の妥当性を検証
     *
     * - Parameters:
     *   - connection: 検証する接続
     *   - nodes: 関連するノードの配列
     * - Returns: 検証結果
     */
    func validateConnection(_ connection: LogicGateConnection, with nodes: [LogicGateNode]) -> ConnectionValidationResult
}

/**
 * 接続検証の結果を表現する構造体
 *
 * 接続の妥当性チェックの結果として、
 * エラーの詳細情報を含みます。
 */
struct ConnectionValidationResult {
    /// 接続が有効かどうか（エラーがない場合true）
    let isValid: Bool
    /// 検出されたエラーの配列
    let errors: [ConnectionError]
    
    /// 有効な接続を表す静的インスタンス
    static let valid = ConnectionValidationResult(isValid: true, errors: [])
    
    /**
     * 無効な接続を表すインスタンスを生成
     *
     * - Parameter errors: エラーの配列
     * - Returns: 無効な接続を表すインスタンス
     */
    static func invalid(with errors: [ConnectionError]) -> ConnectionValidationResult {
        return ConnectionValidationResult(isValid: false, errors: errors)
    }
}

/**
 * 接続に関するエラータイプ
 *
 * 接続作成時の制約違反や無効な操作を
 * 分類し、適切なエラーメッセージを提供します。
 */
enum ConnectionError: Error, LocalizedError {
    /// 入力スロットが既に使用されている場合
    case inputAlreadyConnected(nodeId: UUID, inputIndex: Int)
    /// 無効な入力インデックスが指定された場合
    case invalidInputIndex(nodeId: UUID, inputIndex: Int, maxIndex: Int)
    /// 自分自身への接続が試行された場合
    case selfConnection(nodeId: UUID)
    /// 循環接続が検出された場合
    case cyclicConnection
    /// 指定されたノードが見つからない場合
    case nodeNotFound(nodeId: UUID)
    /// 出力をサポートしないノードからの接続が試行された場合
    case outputNotSupported(nodeId: UUID)
    /// 入力をサポートしないノードへの接続が試行された場合
    case inputNotSupported(nodeId: UUID)
    
    var errorDescription: String? {
        switch self {
        case .inputAlreadyConnected(let nodeId, let inputIndex):
            return "入力スロット\(inputIndex)は既に接続されています (ノード: \(nodeId))"
        case .invalidInputIndex(let nodeId, let inputIndex, let maxIndex):
            return "無効な入力インデックス\(inputIndex)です。最大値: \(maxIndex) (ノード: \(nodeId))"
        case .selfConnection(let nodeId):
            return "自分自身への接続はできません (ノード: \(nodeId))"
        case .cyclicConnection:
            return "循環接続は許可されていません"
        case .nodeNotFound(let nodeId):
            return "ノードが見つかりません: \(nodeId)"
        case .outputNotSupported(let nodeId):
            return "このノードは出力をサポートしていません: \(nodeId)"
        case .inputNotSupported(let nodeId):
            return "このノードは入力をサポートしていません: \(nodeId)"
        }
    }
}

protocol ConnectionState {
    var isConnecting: Bool { get }
    var connectionStart: (nodeId: UUID, isOutput: Bool, inputIndex: Int?) { get }
    
    mutating func startConnection(fromNodeId: UUID, isOutput: Bool, inputIndex: Int?)
    mutating func cancelConnection()
    mutating func resetConnectionState()
}