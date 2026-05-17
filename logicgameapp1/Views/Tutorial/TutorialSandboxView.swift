import SwiftUI

// 表示領域追跡のためのPreferenceKey
struct TutorialViewOffsetKey: PreferenceKey {
    typealias Value = CGPoint
    static var defaultValue = CGPoint.zero
    static func reduce(value: inout Value, nextValue: () -> Value) {
        value = nextValue()
    }
}

struct TutorialSandboxView: View {
    @ObservedObject var viewModel: SandboxViewModel
    @State private var dragOffset = CGSize.zero
    @State private var isDragging = false
    @State private var draggedNodeId: UUID?
    @State private var initialDragPosition: CGPoint = .zero
    @State private var showingConnectionDeleteMenu = false
    @State private var showingDeleteNodesConfirmation = false
    @State private var showingClearConfirmation = false
    @State private var zoomScale: CGFloat = 1.0
    @State private var visibleRect: CGRect = CGRect(x: 0, y: 0, width: 400, height: 600)
    
    var body: some View {
        VStack(spacing: 0) {
            // 上部コンパクトツールバー
            compactToolbar
            
            // メインサンドボックスエリア
            GeometryReader { geometry in
                ScrollView([.horizontal, .vertical], showsIndicators: true) {
                    ZStack {
                        // 大きな作業エリアを確保
                        Rectangle()
                            .fill(Color.gray.opacity(0.05))
                            .frame(width: max(2000, geometry.size.width), height: max(1200, geometry.size.height))
                            .background(
                                GeometryReader { proxy in
                                    Color.clear.preference(
                                        key: TutorialViewOffsetKey.self,
                                        value: CGPoint(
                                            x: -proxy.frame(in: .named("tutorialScroll")).origin.x,
                                            y: -proxy.frame(in: .named("tutorialScroll")).origin.y
                                        )
                                    )
                                }
                            )
                            .onTapGesture { location in
                                if viewModel.isConnecting {
                                    // 接続中の場合はキャンセル
                                    viewModel.cancelConnection()
                                } else {
                                    // 通常時は選択解除
                                    viewModel.circuitViewModel.clearSelection()
                                }
                            }
                        
                        // 接続線
                        connectionViews
                        
                        // ノード
                        nodeViews
                    }
                    .scaleEffect(zoomScale)
                    .gesture(
                        MagnificationGesture()
                            .onChanged { value in
                                zoomScale = value
                            }
                            .onEnded { value in
                                // ズーム範囲を制限
                                zoomScale = min(max(value, 0.5), 3.0)
                            }
                    )
                    .coordinateSpace(name: "tutorialScroll")
                    .onPreferenceChange(TutorialViewOffsetKey.self) { value in
                        let newVisibleRect = CGRect(
                            x: value.x,
                            y: value.y,
                            width: geometry.size.width / zoomScale,
                            height: geometry.size.height / zoomScale
                        )
                        visibleRect = newVisibleRect
                    }
                }
                
                // 接続状態インジケーター（ScrollView外に配置）
                if viewModel.isConnecting {
                    VStack {
                        Text("接続中...")
                            .font(.title)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(10)
                        
                        Spacer()
                    }
                    .padding()
                }
            }
        }
        .onAppear {
        }
        .sheet(isPresented: $showingConnectionDeleteMenu) {
            TutorialConnectionDeleteMenuView(viewModel: viewModel)
        }
        .confirmationDialog(
            "\(viewModel.selectedNodes.count)個のノードを削除しますか？",
            isPresented: $showingDeleteNodesConfirmation,
            titleVisibility: .visible
        ) {
            Button("削除", role: .destructive) {
                viewModel.deleteSelectedNodes()
            }
            Button("キャンセル", role: .cancel) {}
        } message: {
            Text("選択したノードと関連する接続線が削除されます。")
        }
        .confirmationDialog(
            "回路をクリアしますか？",
            isPresented: $showingClearConfirmation,
            titleVisibility: .visible
        ) {
            Button("クリア", role: .destructive) {
                viewModel.clearAll()
            }
            Button("キャンセル", role: .cancel) {}
        } message: {
            Text("配置したノードと接続線がすべて削除されます。")
        }
    }
    
    private var compactToolbar: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                // タイトル
                Text("回路作成エリア")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                Spacer()

                // 接続ボタン
                Button(action: {
                    let _ = viewModel.connectSelectedNodes()
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "link.circle")
                        Text("接続")
                    }
                    .font(.caption)
                    .foregroundColor(.blue)
                }
                .disabled(viewModel.selectedNodes.count != 2)

                // ノード削除ボタン
                Button(action: {
                    showingDeleteNodesConfirmation = true
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "trash.circle")
                        Text("削除")
                    }
                    .font(.caption)
                    .foregroundColor(.red)
                }
                .disabled(viewModel.selectedNodes.isEmpty)

                // 接続削除ボタン
                Button(action: {
                    showingConnectionDeleteMenu = true
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "link.badge.minus")
                        Text("接続削除")
                    }
                    .font(.caption)
                    .foregroundColor(.orange)
                }
                .disabled(viewModel.connections.isEmpty)

                // クリアボタン
                Button(action: {
                    showingClearConfirmation = true
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "trash")
                        Text("クリア")
                    }
                    .font(.caption)
                    .foregroundColor(.red)
                }
                .disabled(viewModel.nodes.isEmpty && viewModel.connections.isEmpty)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color(.secondarySystemBackground))
            
            // コンパクトなノード配置ツールバー
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    // 入力ノード
                    CompactNodeButton(
                        title: "入力",
                        systemImage: "circle.fill",
                        color: .blue,
                        action: {
                            addNodeAtRandomPosition(type: .input)
                        }
                    )
                    
                    // 論理ゲートボタン
                    CompactNodeButton(
                        title: "AND",
                        systemImage: "multiply.circle",
                        color: .green,
                        action: {
                            addNodeAtRandomPosition(type: .and)
                        }
                    )
                    
                    CompactNodeButton(
                        title: "OR",
                        systemImage: "plus.circle",
                        color: .orange,
                        action: {
                            addNodeAtRandomPosition(type: .or)
                        }
                    )
                    
                    CompactNodeButton(
                        title: "NOT",
                        systemImage: "exclamationmark.circle",
                        color: .red,
                        action: {
                            addNodeAtRandomPosition(type: .not)
                        }
                    )
                    
                    CompactNodeButton(
                        title: "NAND",
                        systemImage: "xmark.circle",
                        color: .purple,
                        action: {
                            addNodeAtRandomPosition(type: .nand)
                        }
                    )
                    
                    CompactNodeButton(
                        title: "NOR",
                        systemImage: "minus.circle",
                        color: .indigo,
                        action: {
                            addNodeAtRandomPosition(type: .nor)
                        }
                    )
                    
                    CompactNodeButton(
                        title: "XOR",
                        systemImage: "plusminus.circle",
                        color: .teal,
                        action: {
                            addNodeAtRandomPosition(type: .xor)
                        }
                    )
                    
                    // 出力ノード
                    CompactNodeButton(
                        title: "出力",
                        systemImage: "lightbulb.circle",
                        color: .yellow,
                        action: {
                            addNodeAtRandomPosition(type: .output)
                        }
                    )
                }
                .padding(.horizontal, 16)
            }
            .padding(.vertical, 8)
            .background(Color(.systemBackground))
            
            Divider()
        }
    }
    
    private var tutorialToolbar: some View {
        VStack(spacing: 0) {
            Divider()
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 20) {
                    // 入力ノード
                    TutorialNodeButton(
                        title: "入力",
                        systemImage: "circle.fill",
                        color: .blue,
                        action: {
                            addNodeAtCenter(type: .input)
                        }
                    )
                    
                    // 論理ゲートボタン
                    TutorialNodeButton(
                        title: "AND",
                        systemImage: "multiply.circle",
                        color: .green,
                        action: {
                            addNodeAtCenter(type: .and)
                        }
                    )
                    
                    TutorialNodeButton(
                        title: "OR",
                        systemImage: "plus.circle",
                        color: .orange,
                        action: {
                            addNodeAtCenter(type: .or)
                        }
                    )
                    
                    TutorialNodeButton(
                        title: "NOT",
                        systemImage: "exclamationmark.circle",
                        color: .red,
                        action: {
                            addNodeAtCenter(type: .not)
                        }
                    )
                    
                    TutorialNodeButton(
                        title: "NAND",
                        systemImage: "xmark.circle",
                        color: .purple,
                        action: {
                            addNodeAtCenter(type: .nand)
                        }
                    )
                    
                    TutorialNodeButton(
                        title: "NOR",
                        systemImage: "minus.circle",
                        color: .indigo,
                        action: {
                            addNodeAtCenter(type: .nor)
                        }
                    )
                    
                    TutorialNodeButton(
                        title: "XOR",
                        systemImage: "plusminus.circle",
                        color: .teal,
                        action: {
                            addNodeAtCenter(type: .xor)
                        }
                    )
                    
                    // 出力ノード
                    TutorialNodeButton(
                        title: "出力",
                        systemImage: "lightbulb.circle",
                        color: .yellow,
                        action: {
                            addNodeAtCenter(type: .output)
                        }
                    )
                }
                .padding(.horizontal, 20)
            }
            .padding(.vertical, 12)
            .background(Color(.systemBackground))
        }
    }
    
    private func addNodeAtCenter(type: LogicGateType) {
        // 現在表示されている画面の中央付近に配置
        let centerX = visibleRect.midX
        let centerY = visibleRect.midY
        let randomOffset = CGFloat.random(in: -50...50)
        let centerPosition = CGPoint(x: centerX + randomOffset, y: centerY + randomOffset)
        viewModel.addNode(type: type, at: centerPosition)
    }
    
    private func addNodeAtRandomPosition(type: LogicGateType) {
        // 現在表示されている画面内にランダム配置
        let x = CGFloat.random(in: visibleRect.minX + 50...visibleRect.maxX - 50)
        let y = CGFloat.random(in: visibleRect.minY + 50...visibleRect.maxY - 50)
        
        let position = CGPoint(x: x, y: y)
        viewModel.addNode(type: type, at: position)
    }
    
    
    @ViewBuilder
    private var connectionViews: some View {
        ForEach(viewModel.connections) { connection in
            TutorialConnectionLineView(
                connection: connection,
                nodes: viewModel.nodes,
                onDelete: { viewModel.deleteConnection(connectionId: connection.id) },
                viewModel: viewModel,
                showingConnectionDeleteMenu: $showingConnectionDeleteMenu
            )
        }
    }
    
    @ViewBuilder
    private var nodeViews: some View {
        ForEach(viewModel.nodes) { node in
            nodeView(for: node)
        }
    }
    
    private func nodeView(for node: LogicGateNode) -> some View {
        NodeView(
            node: node,
            isConnecting: viewModel.isConnecting,
            viewModel: viewModel,
            isDragging: isDragging && draggedNodeId == node.id,
            onTap: { viewModel.toggleNodeSelection(id: node.id) },
            onInputTap: { viewModel.toggleInputState(nodeId: node.id) },
            onSlotTap: { isOutput, inputIndex in
                handleSlotTap(node: node, isOutput: isOutput, inputIndex: inputIndex)
            }
        )
        .offset(draggedNodeId == node.id ? dragOffset : .zero)
        .gesture(viewModel.isConnecting ? nil : dragGesture(for: node))
    }
    
    private func handleSlotTap(node: LogicGateNode, isOutput: Bool, inputIndex: Int?) {
        if viewModel.isConnecting {
            viewModel.finishConnection(
                toNodeId: node.id,
                isOutput: isOutput,
                inputIndex: inputIndex
            )
        } else {
            viewModel.startConnection(
                fromNodeId: node.id,
                isOutput: isOutput,
                inputIndex: inputIndex
            )
        }
    }
    
    private func dragGesture(for node: LogicGateNode) -> some Gesture {
        DragGesture()
            .onChanged { value in
                if !isDragging {
                    isDragging = true
                    draggedNodeId = node.id
                }
                dragOffset = value.translation
            }
            .onEnded { value in
                if draggedNodeId == node.id {
                    let newPosition = CGPoint(
                        x: node.position.x + value.translation.width,
                        y: node.position.y + value.translation.height
                    )
                    viewModel.moveNode(id: node.id, to: newPosition)
                }
                isDragging = false
                draggedNodeId = nil
                dragOffset = .zero
            }
    }
}


struct CompactNodeButton: View {
    let title: String
    let systemImage: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: systemImage)
                    .font(.caption)
                    .foregroundColor(color)
                
                Text(title)
                    .font(.caption2)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color(.secondarySystemBackground))
            .cornerRadius(6)
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(color.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct TutorialNodeButton: View {
    let title: String
    let systemImage: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: systemImage)
                    .font(.title2)
                    .foregroundColor(color)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
            }
            .frame(width: 60, height: 50)
            .background(Color(.systemBackground))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(color.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct TutorialConnectionLineView: View {
    let connection: LogicGateConnection
    let nodes: [LogicGateNode]
    let onDelete: () -> Void
    @ObservedObject var viewModel: SandboxViewModel
    @Binding var showingConnectionDeleteMenu: Bool
    
    var body: some View {
        Group {
            if let fromNode = nodes.first(where: { $0.id == connection.fromNodeId }),
               let toNode = nodes.first(where: { $0.id == connection.toNodeId }) {
                
                let fromPosition = CGPoint(x: fromNode.position.x + 40, y: fromNode.position.y)
                let toInputSlots = toNode.inputSlotPositions
                let toPosition = connection.toInputIndex < toInputSlots.count ? 
                    toInputSlots[connection.toInputIndex] : 
                    CGPoint(x: toNode.position.x - 40, y: toNode.position.y)
                
                let lineColor = fromNode.state ? Color.green : Color.red
                
                ZStack {
                    // メインの接続線
                    Path { path in
                        path.move(to: fromPosition)
                        path.addLine(to: toPosition)
                    }
                    .stroke(lineColor, lineWidth: 4)
                    
                    // タップ領域を拡大するための透明な太い線
                    Path { path in
                        path.move(to: fromPosition)
                        path.addLine(to: toPosition)
                    }
                    .stroke(Color.clear, lineWidth: 20)
                    .onTapGesture {
                        showingConnectionDeleteMenu = true
                    }
                }
            } else {
                EmptyView()
            }
        }
    }
}

struct TutorialConnectionDeleteMenuView: View {
    @ObservedObject var viewModel: SandboxViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("接続線の削除")
                    .font(.title2)
                    .fontWeight(.bold)
                    .padding(.top)
                
                if viewModel.connections.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "link.badge.plus")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        Text("削除する接続線がありません")
                            .font(.headline)
                            .foregroundColor(.gray)
                        Text("チュートリアルを進めて接続線を作成してください")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 50)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.connections) { connection in
                                TutorialConnectionItemView(
                                    connection: connection,
                                    nodes: viewModel.nodes,
                                    onDelete: {
                                        viewModel.deleteConnection(connectionId: connection.id)
                                    }
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                
                Spacer()
            }
            .navigationTitle("チュートリアル - 接続削除")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完了") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct TutorialConnectionItemView: View {
    let connection: LogicGateConnection
    let nodes: [LogicGateNode]
    let onDelete: () -> Void
    @State private var showingDeleteConfirmation = false
    
    var body: some View {
        HStack(spacing: 16) {
            // 接続元ノード情報
            VStack(alignment: .leading, spacing: 4) {
                if let fromNode = nodes.first(where: { $0.id == connection.fromNodeId }) {
                    Text("出力元")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    HStack(spacing: 8) {
                        Image(systemName: "circle.fill")
                            .foregroundColor(fromNode.state ? .green : .red)
                            .font(.caption)
                        Text(fromNode.type.displayName)
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                }
            }
            
            // 矢印
            Image(systemName: "arrow.right")
                .foregroundColor(.blue)
                .font(.title3)
            
            // 接続先ノード情報
            VStack(alignment: .leading, spacing: 4) {
                if let toNode = nodes.first(where: { $0.id == connection.toNodeId }) {
                    Text("入力先 (スロット \(connection.toInputIndex + 1))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    HStack(spacing: 8) {
                        Image(systemName: "circle")
                            .foregroundColor(.gray)
                            .font(.caption)
                        Text(toNode.type.displayName)
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                }
            }
            
            Spacer()
            
            // 削除ボタン
            Button(action: {
                showingDeleteConfirmation = true
            }) {
                Image(systemName: "trash.fill")
                    .foregroundColor(.white)
                    .font(.system(size: 16))
                    .frame(width: 36, height: 36)
                    .background(Color.red)
                    .clipShape(Circle())
            }
        }
        .confirmationDialog(
            "この接続線を削除しますか？",
            isPresented: $showingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("削除", role: .destructive) {
                onDelete()
            }
            Button("キャンセル", role: .cancel) {}
        } message: {
            Text("選択した接続線が削除されます。")
        }
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(.systemGray4), lineWidth: 1)
        )
    }
}


#Preview {
    TutorialSandboxView(viewModel: SandboxViewModel())
}
