import SwiftUI

struct TruthTableView: View {
    @ObservedObject var viewModel: SandboxViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var truthTable: TruthTableData?
    @State private var isGenerating = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                if isGenerating {
                    VStack(spacing: 16) {
                        ProgressView()
                            .scaleEffect(1.2)
                        Text("真理値表を生成中...")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let table = truthTable {
                    truthTableContent(table)
                } else {
                    emptyStateView
                }
            }
            .navigationTitle("真理値表")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarLeading) {
                    Button("閉じる") {
                        dismiss()
                    }
                }
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Button("生成") {
                        generateTruthTable()
                    }
                    .disabled(isGenerating || !canGenerateTable)
                }
            }
        }
        .onAppear {
            if canGenerateTable {
                generateTruthTable()
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Image(systemName: "table")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            VStack(spacing: 8) {
                Text("真理値表を生成できません")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text("入力ノードと出力ノードが必要です")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            VStack(spacing: 4) {
                Text("必要な条件:")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
                
                VStack(alignment: .leading, spacing: 2) {
                    Label("最低1つの入力ノード", systemImage: "circle.fill")
                    Label("最低1つの出力ノード", systemImage: "lightbulb.circle")
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
        }
        .padding(40)
    }
    
    private func truthTableContent(_ table: TruthTableData) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                // 回路情報
                VStack(spacing: 12) {
                    Text("回路の動作結果")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    HStack(spacing: 20) {
                        VStack(alignment: .leading, spacing: 6) {
                            Label("入力数: \(table.inputCount)", systemImage: "arrow.right.circle")
                                .font(.subheadline)
                                .foregroundColor(.blue)
                            Label("出力数: \(table.outputCount)", systemImage: "lightbulb.circle")
                                .font(.subheadline)
                                .foregroundColor(.orange)
                            Label("パターン数: \(table.rows.count)", systemImage: "number.circle")
                                .font(.subheadline)
                                .foregroundColor(.green)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 6) {
                            Label("ノード数: \(viewModel.nodes.count)", systemImage: "circle.grid.2x2")
                                .font(.subheadline)
                                .foregroundColor(.purple)
                            Label("接続数: \(viewModel.connections.count)", systemImage: "point.3.connected.trianglepath.dotted")
                                .font(.subheadline)
                                .foregroundColor(.red)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                // 真理値表
                VStack(spacing: 16) {
                    Text("真理値表")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    VStack(spacing: 2) {
                        // ヘッダー
                        HStack(spacing: 2) {
                            ForEach(0..<table.inputCount, id: \.self) { index in
                                VStack(spacing: 4) {
                                    Image(systemName: "arrow.right.circle.fill")
                                        .foregroundColor(.blue)
                                        .font(.caption)
                                    Text("入力\(index + 1)")
                                        .font(.caption)
                                        .fontWeight(.bold)
                                        .foregroundColor(.blue)
                                }
                                .frame(width: cellWidth(for: table), height: 50)
                                .background(Color.blue.opacity(0.15))
                                .cornerRadius(8)
                            }
                            
                            ForEach(0..<table.outputCount, id: \.self) { index in
                                VStack(spacing: 4) {
                                    Image(systemName: "lightbulb.circle.fill")
                                        .foregroundColor(.orange)
                                        .font(.caption)
                                    Text("出力\(index + 1)")
                                        .font(.caption)
                                        .fontWeight(.bold)
                                        .foregroundColor(.orange)
                                }
                                .frame(width: cellWidth(for: table), height: 50)
                                .background(Color.orange.opacity(0.15))
                                .cornerRadius(8)
                            }
                        }
                        
                        // データ行
                        ForEach(Array(table.rows.enumerated()), id: \.offset) { rowIndex, row in
                            HStack(spacing: 2) {
                                ForEach(Array(row.inputs.enumerated()), id: \.offset) { inputIndex, inputValue in
                                    VStack(spacing: 4) {
                                        Text(inputValue ? "ON" : "OFF")
                                            .font(.system(.caption, design: .monospaced))
                                            .fontWeight(.bold)
                                            .foregroundColor(.white)
                                        Text(inputValue ? "1" : "0")
                                            .font(.system(.title3, design: .monospaced))
                                            .fontWeight(.bold)
                                            .foregroundColor(.white)
                                    }
                                    .frame(width: cellWidth(for: table), height: 40)
                                    .background(inputValue ? Color.green : Color.red)
                                    .cornerRadius(8)
                                }
                                
                                ForEach(Array(row.outputs.enumerated()), id: \.offset) { outputIndex, outputValue in
                                    VStack(spacing: 4) {
                                        Text(outputValue ? "ON" : "OFF")
                                            .font(.system(.caption, design: .monospaced))
                                            .fontWeight(.bold)
                                            .foregroundColor(.white)
                                        Text(outputValue ? "1" : "0")
                                            .font(.system(.title3, design: .monospaced))
                                            .fontWeight(.bold)
                                            .foregroundColor(.white)
                                    }
                                    .frame(width: cellWidth(for: table), height: 40)
                                    .background(outputValue ? Color.green : Color.red)
                                    .cornerRadius(8)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(Color.orange, lineWidth: 2)
                                    )
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }
    
    private var canGenerateTable: Bool {
        let inputNodes = viewModel.nodes.filter { $0.type == .input }
        let outputNodes = viewModel.nodes.filter { $0.type == .output }
        return !inputNodes.isEmpty && !outputNodes.isEmpty
    }
    
    // セル幅を動的に計算
    private func cellWidth(for table: TruthTableData) -> CGFloat {
        let totalColumns = table.inputCount + table.outputCount
        let availableWidth = UIScreen.main.bounds.width - 64 // パディング分を引く
        let spacing = CGFloat(totalColumns - 1) * 2 // スペース分
        let cellWidth = (availableWidth - spacing) / CGFloat(totalColumns)
        return max(60, min(cellWidth, 80)) // 最小60、最大80
    }
    
    private func generateTruthTable() {
        isGenerating = true
        
        // 非同期で生成（UIをブロックしないため）
        DispatchQueue.global(qos: .userInitiated).async {
            let generator = TruthTableGenerator(viewModel: viewModel)
            let result = generator.generate()
            
            DispatchQueue.main.async {
                self.truthTable = result
                self.isGenerating = false
            }
        }
    }
}

// 真理値表のデータ構造
struct TruthTableData {
    let inputCount: Int
    let outputCount: Int
    let rows: [TruthTableRow]
}

struct TruthTableRow {
    let inputs: [Bool]
    let outputs: [Bool]
}

// 真理値表生成器
class TruthTableGenerator {
    private let viewModel: SandboxViewModel
    
    init(viewModel: SandboxViewModel) {
        self.viewModel = viewModel
    }
    
    func generate() -> TruthTableData {
        let inputNodes = viewModel.nodes.filter { $0.type == .input }
        let outputNodes = viewModel.nodes.filter { $0.type == .output }
        
        let inputCount = inputNodes.count
        let outputCount = outputNodes.count
        let totalPatterns = Int(pow(2.0, Double(inputCount)))
        
        var rows: [TruthTableRow] = []
        
        // 全ての入力パターンを試す
        for pattern in 0..<totalPatterns {
            var inputValues: [Bool] = []
            
            // パターンを2進数に変換
            for i in 0..<inputCount {
                let bitValue = (pattern >> i) & 1
                inputValues.append(bitValue == 1)
            }
            
            // 回路をシミュレート
            let outputs = simulateCircuit(with: inputValues, inputNodes: inputNodes, outputNodes: outputNodes)
            
            rows.append(TruthTableRow(inputs: inputValues, outputs: outputs))
        }
        
        return TruthTableData(inputCount: inputCount, outputCount: outputCount, rows: rows)
    }
    
    private func simulateCircuit(with inputs: [Bool], inputNodes: [LogicGateNode], outputNodes: [LogicGateNode]) -> [Bool] {
        // 一時的なノード状態を作成
        var nodeStates: [UUID: Bool] = [:]
        
        // 入力ノードの状態を設定
        for (index, inputNode) in inputNodes.enumerated() {
            if index < inputs.count {
                nodeStates[inputNode.id] = inputs[index]
            }
        }
        
        // 回路を計算（SandboxViewModelのロジックを再利用）
        var changed = true
        var iterations = 0
        let maxIterations = 100
        
        while changed && iterations < maxIterations {
            changed = false
            iterations += 1
            
            for node in viewModel.nodes {
                if node.type != .input {
                    let nodeInputs = getInputsForNode(node.id, nodeStates: nodeStates)
                    
                    if let newState = node.type.calculate(inputs: nodeInputs) {
                        if nodeStates[node.id] != newState {
                            nodeStates[node.id] = newState
                            changed = true
                        }
                    }
                }
            }
        }
        
        // 出力ノードの状態を取得
        return outputNodes.map { nodeStates[$0.id] ?? false }
    }
    
    private func getInputsForNode(_ nodeId: UUID, nodeStates: [UUID: Bool]) -> [Bool] {
        let nodeConnections = viewModel.connections.filter { $0.toNodeId == nodeId }
        var connectedInputs: [Bool] = []
        
        for connection in nodeConnections {
            if let fromNodeState = nodeStates[connection.fromNodeId] {
                connectedInputs.append(fromNodeState)
            }
        }
        
        return connectedInputs
    }
}

#Preview {
    TruthTableView(viewModel: SandboxViewModel())
}