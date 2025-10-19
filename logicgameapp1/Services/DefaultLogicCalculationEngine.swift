import Foundation

/**
 * LogicCalculationEngineプロトコルのデフォルト実装
 *
 * 論理回路の状態計算、循環参照検出、構造的検証を実行します。
 * 反復計算により安定状態を求め、最大反復回数で無限ループを防止します。
 *
 * 策略パターンを使用してLogicGateFactoryと連携し、
 * 各論理ゲートの計算ロジックを抽象化しています。
 */
class DefaultLogicCalculationEngine: LogicCalculationEngine {
    /// 論理ゲートの策略を提供するファクトリー
    private let factory: LogicGateFactory
    /// 循環参照防止のための最大反復回数
    private let maxIterations: Int
    
    /**
     * DefaultLogicCalculationEngineの初期化
     *
     * - Parameters:
     *   - factory: 論理ゲートの計算戦略を提供するファクトリー
     *   - maxIterations: 循環参照防止のための最大反復回数
     */
    init(factory: LogicGateFactory = DefaultLogicGateFactory(),
         maxIterations: Int = 100) {
        self.factory = factory
        self.maxIterations = maxIterations
    }
    
    /**
     * 回路内の全ノードの出力状態を計算
     *
     * 入力ノードの状態を起点として、接続情報に基づいて全ての論理ゲートの出力を反復計算します。
     * 各反復で状態が変化しなくなるまで繰り返し、安定状態を求めます。
     * 最大反復回数に達した場合は循環参照とみなして計算を終了します。
     *
     * - Parameters:
     *   - nodes: 計算対象のノード配列
     *   - connections: ノード間の接続情報
     * - Returns: ノードIDと計算された状態のマッピング
     */
    func calculateOutputs(
        for nodes: [LogicGateNode],
        with connections: [LogicGateConnection]
    ) -> [UUID: Bool] {
        var nodeStates: [UUID: Bool] = [:]

        // 入力ノードの初期状態を設定
        for node in nodes where node.type == .input {
            nodeStates[node.id] = node.state
            #if DEBUG
            print("🔵 [初期化] 入力ノード '\(node.name)': \(node.state)")
            #endif
        }

        var changed = true
        var iterations = 0

        while changed && iterations < maxIterations {
            changed = false
            iterations += 1

            #if DEBUG
            print("🔄 [反復 \(iterations)] 回路計算開始")
            #endif

            for node in nodes where node.type != .input {
                let inputs = getInputsForNode(node.id, from: connections, using: nodeStates)

                #if DEBUG
                let inputStr = inputs.map { $0 ? "1" : "0" }.joined(separator: ", ")
                print("  📊 ノード '\(node.name)' (\(node.type.displayName)): 入力=[\(inputStr)]", terminator: "")
                #endif

                if let newState = node.type.calculate(inputs: inputs) {
                    let oldState = nodeStates[node.id]

                    if nodeStates[node.id] != newState {
                        nodeStates[node.id] = newState
                        changed = true

                        #if DEBUG
                        print(" → 出力: \(oldState?.description ?? "nil") → \(newState) ✨")
                        #endif
                    } else {
                        #if DEBUG
                        print(" → 出力: \(newState) (変化なし)")
                        #endif
                    }
                } else {
                    #if DEBUG
                    print(" → 出力: nil (計算不可)")
                    #endif
                }
            }
        }

        #if DEBUG
        if iterations >= maxIterations {
            print("⚠️ 最大反復回数に到達: 循環参照の可能性があります")
        } else {
            print("✅ 回路計算完了: \(iterations)回の反復で安定")
        }
        #endif

        // 未計算ノードの状態を設定
        for node in nodes where node.type != .input && nodeStates[node.id] == nil {
            nodeStates[node.id] = false
            #if DEBUG
            print("⚪️ 未接続ノード '\(node.name)': false (デフォルト)")
            #endif
        }

        return nodeStates
    }
    
    /**
     * 回路の構造的妥当性を検証
     *
     * 循環依存、未接続ノード、無効な接続などの構造的な問題を検出し、
     * 詳細なエラーと警告を含む検証結果を返します。
     *
     * エラー: 回路の動作を阻害する重大な問題
     * 警告: 動作に支障はないが改善の余地がある問題
     *
     * - Parameters:
     *   - nodes: 検証対象のノード配列
     *   - connections: 検証対象の接続配列
     * - Returns: エラーと警告を含む検証結果
     */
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
    
    /**
     * 指定ノードへの入力値を取得
     *
     * 接続情報と現在のノード状態から、特定のノードが受け取る入力値の配列を構築します。
     * 入力インデックスの順番でソートされた結果を返します。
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
    
    /**
     * 回路内の循環依存を検出
     *
     * 深さ優先探索（DFS）を使用して、回路グラフ内の循環を検出します。
     * 全てのノードを起点として探索を実行し、一つでも循環が見つかればtrueを返します。
     *
     * - Parameters:
     *   - nodes: 検索対象のノード配列
     *   - connections: ノード間の接続情報
     * - Returns: 循環依存が存在する場合true
     */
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
    
    /**
     * 深さ優先探索で循環依存を検出
     *
     * 指定されたノードから始まるDFSで循環を探索します。
     * 現在の再帰スタックに含まれるノードに到達した場合、循環ありと判定します。
     *
     * - Parameters:
     *   - nodeId: 探索開始ノードのID
     *   - connections: ノード間の接続情報
     *   - visited: 訪問済みノードの集合
     *   - recursionStack: 現在の再帰スタックにあるノードの集合
     * - Returns: 循環依存が発見された場合true
     */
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