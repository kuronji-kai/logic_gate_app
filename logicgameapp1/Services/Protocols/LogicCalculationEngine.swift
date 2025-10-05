import Foundation

/**
 * 論理回路の計算と検証を担当するエンジン
 *
 * 論理ゲートで構成された回路の状態計算、循環参照の検出、
 * 接続の妥当性チェックなどを行い、回路シミュレーションの
 * 中核機能を提供します。
 *
 * SOLID原則の依存性逆転の原則に従い、具象実装から抽象化されています。
 */
protocol LogicCalculationEngine {
    
    /**
     * 回路内の全ノードの出力状態を計算
     *
     * 入力ノードの状態を起点として、接続情報に基づいて
     * 全ての論理ゲートの出力を反復計算します。
     *
     * - Parameters:
     *   - nodes: 計算対象のノード配列
     *   - connections: ノード間の接続情報
     * - Returns: ノードIDと計算された状態のマッピング
     * - Note: 循環参照防止のため最大反復回数が制限されています
     */
    func calculateOutputs(
        for nodes: [LogicGateNode],
        with connections: [LogicGateConnection]
    ) -> [UUID: Bool]
    
    /**
     * 回路の構造的妥当性を検証
     *
     * 循環依存、未接続ノード、無効な接続などの
     * 構造的な問題を検出し、警告とエラーを報告します。
     *
     * - Parameters:
     *   - nodes: 検証対象のノード配列
     *   - connections: 検証対象の接続配列
     * - Returns: 検証結果（エラー・警告を含む）
     */
    func validateCircuit(
        nodes: [LogicGateNode],
        connections: [LogicGateConnection]
    ) -> CircuitValidationResult
    
    /**
     * 指定ノードへの入力値を取得
     *
     * 接続情報と現在のノード状態から、特定のノードが
     * 受け取る入力値の配列を構築します。
     *
     * - Parameters:
     *   - nodeId: 対象ノードのID
     *   - connections: 接続情報配列
     *   - nodeStates: 現在のノード状態
     * - Returns: 入力値の配列（接続順序に従う）
     */
    func getInputsForNode(
        _ nodeId: UUID,
        from connections: [LogicGateConnection],
        using nodeStates: [UUID: Bool]
    ) -> [Bool]
}

/**
 * 回路検証の結果を表現する構造体
 *
 * 回路の構造的妥当性チェックの結果として、
 * エラーと警告の詳細情報を含みます。
 */
struct CircuitValidationResult {
    /// 回路が有効かどうか（エラーがない場合true）
    let isValid: Bool
    /// 検出されたエラーの配列
    let errors: [CircuitError]
    /// 検出された警告の配列
    let warnings: [CircuitWarning]
}

/**
 * 回路構造に関するエラータイプ
 *
 * 回路の構造的な問題を分類し、
 * 適切なエラーメッセージを提供します。
 */
enum CircuitError: Error, LocalizedError {
    /// 循環依存が検出された場合
    case cyclicDependency
    /// 未接続の出力ノードが存在する場合
    case disconnectedOutput
    /// 無効な接続が発見された場合
    case invalidConnection(fromNodeId: UUID, toNodeId: UUID)
    /// 計算の最大反復回数を超過した場合
    case exceededMaxIterations
    
    var errorDescription: String? {
        switch self {
        case .cyclicDependency:
            return "回路に循環依存が検出されました"
        case .disconnectedOutput:
            return "接続されていない出力ノードがあります"
        case .invalidConnection(let fromId, let toId):
            return "無効な接続が検出されました: \(fromId) -> \(toId)"
        case .exceededMaxIterations:
            return "計算の最大反復回数を超過しました"
        }
    }
}

/**
 * 回路構造に関する警告タイプ
 *
 * エラーではないが、回路設計の改善点や
 * 潜在的な問題を示す警告を分類します。
 */
enum CircuitWarning {
    /// 未使用の入力ノードがある場合
    case unusedInput(nodeId: UUID)
    /// 回路が振動する可能性がある場合
    case potentialOscillation
    /// 非効率的な回路設計の場合
    case inefficientCircuit
    
    var message: String {
        switch self {
        case .unusedInput(let nodeId):
            return "未使用の入力ノードがあります: \(nodeId)"
        case .potentialOscillation:
            return "回路が振動する可能性があります"
        case .inefficientCircuit:
            return "回路設計が非効率的な可能性があります"
        }
    }
}