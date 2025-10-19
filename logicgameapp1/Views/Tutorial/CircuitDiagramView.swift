import SwiftUI

/**
 * 回路図を表示するビューコンポーネント
 *
 * チュートリアルの答え合わせ用に、実際のノードと接続を使って
 * 回路の完成例を視覚的に表示します。
 */
struct CircuitDiagramView: View {
    let nodes: [LogicGateNode]
    let connections: [LogicGateConnection]

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // 背景
                Rectangle()
                    .fill(Color(.systemGray6))

                // 接続線
                ForEach(connections) { connection in
                    if let fromNode = nodes.first(where: { $0.id == connection.fromNodeId }),
                       let toNode = nodes.first(where: { $0.id == connection.toNodeId }) {

                        // 出力スロット位置を取得
                        let fromPosition = fromNode.outputSlotPosition ?? fromNode.position

                        // 入力スロット位置を取得
                        let toInputSlots = toNode.inputSlotPositions
                        let toPosition = connection.toInputIndex < toInputSlots.count ?
                            toInputSlots[connection.toInputIndex] :
                            toNode.position

                        Path { path in
                            path.move(to: fromPosition)
                            path.addLine(to: toPosition)
                        }
                        .stroke(Color.blue, lineWidth: 3)
                    }
                }

                // ノード
                ForEach(nodes) { node in
                    DiagramNodeView(node: node)
                }
            }
        }
        .frame(height: 250)
    }
}

/**
 * 回路図用のノードビュー（インタラクションなし）
 */
struct DiagramNodeView: View {
    let node: LogicGateNode

    var body: some View {
        ZStack {
            // ノードの背景
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.white)
                .stroke(Color.black, lineWidth: 2)
                .frame(width: 80, height: 60)

            VStack(spacing: 2) {
                // ノード名
                Text(node.name)
                    .font(.caption2)
                    .fontWeight(.medium)
                    .lineLimit(1)

                // ゲート種類
                Text(node.type.displayName)
                    .font(.caption2)
                    .foregroundColor(.secondary)

                // 状態表示（入力と出力のみ）
                if node.type == .input || node.type == .output {
                    Text(node.state ? "ON" : "OFF")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(width: 35, height: 16)
                        .background(node.state ? Color.green : Color.red)
                        .cornerRadius(8)
                }
            }

            // 入力スロット（視覚的表示）
            if node.type.inputCount > 0 {
                let inputCount = node.type.inputCount
                let spacing: CGFloat = inputCount <= 2 ? 20 : 15

                VStack(spacing: spacing) {
                    ForEach(0..<inputCount, id: \.self) { _ in
                        Circle()
                            .fill(Color.gray)
                            .frame(width: 8, height: 8)
                    }
                }
                .offset(x: -44, y: 0)
            }

            // 出力スロット（視覚的表示）
            if node.type.outputCount > 0 {
                Circle()
                    .fill(Color.blue)
                    .frame(width: 8, height: 8)
                    .offset(x: 44, y: 0)
            }
        }
        .position(node.position)
    }
}

/**
 * 回路データを保持する構造体
 */
struct CircuitDiagramData: Codable {
    let nodes: [LogicGateNode]
    let connections: [LogicGateConnection]

    init(nodes: [LogicGateNode], connections: [LogicGateConnection]) {
        self.nodes = nodes
        self.connections = connections
    }
}

#Preview {
    // ANDゲート回路のプレビュー
    let inputA = LogicGateNode(
        type: .input,
        position: CGPoint(x: 100, y: 80),
        state: true,
        name: "入力A"
    )

    let inputB = LogicGateNode(
        type: .input,
        position: CGPoint(x: 100, y: 140),
        state: true,
        name: "入力B"
    )

    let andGate = LogicGateNode(
        type: .and,
        position: CGPoint(x: 200, y: 110),
        name: "AND"
    )

    let output = LogicGateNode(
        type: .output,
        position: CGPoint(x: 300, y: 110),
        state: true,
        name: "出力"
    )

    let conn1 = LogicGateConnection(
        fromNodeId: inputA.id,
        toNodeId: andGate.id,
        toInputIndex: 0
    )

    let conn2 = LogicGateConnection(
        fromNodeId: inputB.id,
        toNodeId: andGate.id,
        toInputIndex: 1
    )

    let conn3 = LogicGateConnection(
        fromNodeId: andGate.id,
        toNodeId: output.id,
        toInputIndex: 0
    )

    return CircuitDiagramView(
        nodes: [inputA, inputB, andGate, output],
        connections: [conn1, conn2, conn3]
    )
    .frame(height: 250)
    .padding()
}
