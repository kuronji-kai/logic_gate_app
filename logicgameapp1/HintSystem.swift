import SwiftUI

// ヒントシステムのメインクラス
class HintSystem: ObservableObject {
    @Published var currentHint: CircuitHint?
    @Published var showHint = false
    
    private var lastAnalysisTime: Date = Date()
    private let analysisInterval: TimeInterval = 3.0 // 3秒ごとに分析
    
    func analyzeCircuit(nodes: [LogicGateNode], connections: [LogicGateConnection]) {
        let now = Date()
        if now.timeIntervalSince(lastAnalysisTime) < analysisInterval {
            return
        }
        lastAnalysisTime = now
        
        let hints = generateHints(nodes: nodes, connections: connections)
        
        if let bestHint = hints.first {
            if currentHint?.id != bestHint.id {
                currentHint = bestHint
                showHint = true
            }
        } else {
            currentHint = nil
            showHint = false
        }
    }
    
    private func generateHints(nodes: [LogicGateNode], connections: [LogicGateConnection]) -> [CircuitHint] {
        var hints: [CircuitHint] = []
        
        // 1. 未接続の入力ノードを検出
        let inputNodes = nodes.filter { $0.type == .input }
        let connectedFromNodeIds = Set(connections.map { $0.fromNodeId })
        let unconnectedInputs = inputNodes.filter { !connectedFromNodeIds.contains($0.id) }
        
        if !unconnectedInputs.isEmpty {
            hints.append(CircuitHint(
                id: "unconnected_inputs",
                type: .suggestion,
                title: "未接続の入力ノード",
                message: "\(unconnectedInputs.count)個の入力ノードが接続されていません。これらを論理ゲートに接続してみましょう。",
                priority: .medium,
                icon: "link.badge.plus"
            ))
        }
        
        // 2. 出力ノードが無い場合
        let outputNodes = nodes.filter { $0.type == .output }
        if outputNodes.isEmpty && !nodes.isEmpty {
            hints.append(CircuitHint(
                id: "no_output",
                type: .warning,
                title: "出力ノードがありません",
                message: "回路の結果を確認するために出力ノードを追加しましょう。",
                priority: .high,
                icon: "lightbulb.circle"
            ))
        }
        
        // 3. 未接続の出力ノードを検出
        let connectedToNodeIds = Set(connections.map { $0.toNodeId })
        let unconnectedOutputs = outputNodes.filter { !connectedToNodeIds.contains($0.id) }
        
        if !unconnectedOutputs.isEmpty {
            hints.append(CircuitHint(
                id: "unconnected_outputs",
                type: .suggestion,
                title: "未接続の出力ノード",
                message: "出力ノードに論理ゲートからの信号を接続して結果を確認しましょう。",
                priority: .medium,
                icon: "arrow.right.circle"
            ))
        }
        
        // 4. 論理ゲートの推奨パターン
        hints.append(contentsOf: generateLogicPatternHints(nodes: nodes, connections: connections))
        
        // 5. 実用回路の提案
        hints.append(contentsOf: generatePracticalCircuitHints(nodes: nodes, connections: connections))
        
        return hints.sorted { $0.priority.rawValue > $1.priority.rawValue }
    }
    
    private func generateLogicPatternHints(nodes: [LogicGateNode], connections: [LogicGateConnection]) -> [CircuitHint] {
        var hints: [CircuitHint] = []
        
        let inputCount = nodes.filter { $0.type == .input }.count
        let andGates = nodes.filter { $0.type == .and }
        let orGates = nodes.filter { $0.type == .or }
        let notGates = nodes.filter { $0.type == .not }
        
        // 2入力でANDゲートがある場合、NOTゲートでNANDを作ることを提案
        if inputCount >= 2 && !andGates.isEmpty && notGates.isEmpty {
            hints.append(CircuitHint(
                id: "suggest_nand",
                type: .tip,
                title: "NANDゲートの作成",
                message: "ANDゲートの出力にNOTゲートを接続するとNANDゲートになります。NANDは論理回路の基本要素です。",
                priority: .low,
                icon: "link.circle"
            ))
        }
        
        // 複数の入力ノードがあるが論理ゲートが少ない場合
        if inputCount >= 3 && (andGates.count + orGates.count) < 2 {
            hints.append(CircuitHint(
                id: "suggest_combination",
                type: .suggestion,
                title: "複数入力の活用",
                message: "3つ以上の入力を使って、より複雑な論理回路を作ってみましょう。ANDとORを組み合わせると面白い結果が得られます。",
                priority: .low,
                icon: "plus.circle"
            ))
        }
        
        return hints
    }
    
    private func generatePracticalCircuitHints(nodes: [LogicGateNode], connections: [LogicGateConnection]) -> [CircuitHint] {
        var hints: [CircuitHint] = []
        
        let inputCount = nodes.filter { $0.type == .input }.count
        let hasAnd = nodes.contains { $0.type == .and }
        let hasXor = nodes.contains { $0.type == .xor }
        
        // 半加算器の提案
        if inputCount >= 2 && !hasXor && hasAnd {
            hints.append(CircuitHint(
                id: "suggest_half_adder",
                type: .suggestion,
                title: "半加算器を作ってみませんか？",
                message: "XORゲートとANDゲートを使って、2つの数の加算ができる半加算器を作ることができます。",
                priority: .low,
                icon: "plus.circle.fill"
            ))
        }
        
        // 多数決回路の提案
        if inputCount >= 3 {
            hints.append(CircuitHint(
                id: "suggest_majority",
                type: .suggestion,
                title: "多数決回路にチャレンジ",
                message: "3つの入力のうち、2つ以上がONの時にONになる多数決回路を作ってみましょう。",
                priority: .low,
                icon: "person.3.fill"
            ))
        }
        
        return hints
    }
    
    func dismissHint() {
        showHint = false
        currentHint = nil
    }
}

// ヒントの構造体
struct CircuitHint: Identifiable, Equatable {
    let id: String
    var type: HintType = .suggestion
    let title: String
    let message: String
    var priority: HintPriority = .medium
    let icon: String
    
    static func == (lhs: CircuitHint, rhs: CircuitHint) -> Bool {
        return lhs.id == rhs.id
    }
}

enum HintType {
    case tip
    case suggestion
    case warning
    case achievement
    
    var color: Color {
        switch self {
        case .tip: return .blue
        case .suggestion: return .green
        case .warning: return .orange
        case .achievement: return .purple
        }
    }
}

enum HintPriority: Int, CaseIterable {
    case low = 1
    case medium = 2
    case high = 3
}

// ヒント表示ビュー
struct HintView: View {
    let hint: CircuitHint
    let onDismiss: () -> Void
    
    @State private var isVisible = false
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: hint.icon)
                .font(.title2)
                .foregroundColor(hint.type.color)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(hint.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(hint.message)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            Spacer()
            
            Button(action: onDismiss) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title3)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemBackground))
                .shadow(color: hint.type.color.opacity(0.3), radius: 4, x: 0, y: 2)
        )
        .scaleEffect(isVisible ? 1.0 : 0.8)
        .opacity(isVisible ? 1.0 : 0.0)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                isVisible = true
            }
        }
    }
}