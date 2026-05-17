import SwiftUI

// 表示領域追跡のためのPreferenceKey
struct ViewOffsetKey: PreferenceKey {
    typealias Value = CGPoint
    static var defaultValue = CGPoint.zero
    static func reduce(value: inout Value, nextValue: () -> Value) {
        value = nextValue()
    }
}

struct SandboxModeView: View {
    @StateObject private var viewModel = SandboxViewModel()
    @State private var dragOffset = CGSize.zero
    @State private var isDragging = false
    @State private var draggedNodeId: UUID?
    @State private var showingSaveMenu = false
    @State private var showingLoadMenu = false
    @State private var showingTutorialList = false
    @State private var showingConnectionDeleteMenu = false
    @State private var showingTruthTable = false
    @State private var showingNamedSave = false
    @State private var showingOverwriteConfirmation = false
    @State private var showingLoadConfirmation = false
    @State private var showingDeleteNodesConfirmation = false
    @State private var showingClearConfirmation = false
    @State private var pendingSaveSlot: Int?
    @State private var pendingLoadSlot: Int?
    @State private var persistenceErrorMessage: String?
    @State private var showSignalAnimation = false
    @State private var zoomScale: CGFloat = 1.0
    @State private var visibleRect: CGRect = CGRect(x: 0, y: 0, width: 400, height: 600)
    
    let slotNumber: Int?
    
    init(slotNumber: Int? = nil) {
        self.slotNumber = slotNumber
    }
    
    
    @ViewBuilder
    private var connectionViews: some View {
        ForEach(viewModel.connections) { connection in
            ConnectionLineView(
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
        .gesture(
            viewModel.isConnecting ? nil : 
            DragGesture(minimumDistance: 10) // 最小ドラッグ距離を設定してタップと区別
                .onChanged { value in
                    if !isDragging {
                        isDragging = true
                        draggedNodeId = node.id
                        // 接続選択をリセット（ドラッグ開始時）
                        viewModel.resetConnectionSelection()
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
        )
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
    
    
    
    var body: some View {
        GeometryReader { geometry in
            ScrollViewReader { scrollProxy in
                ScrollView([.horizontal, .vertical], showsIndicators: true) {
                    ZStack {
                        // 大きな作業エリアを確保
                        Rectangle()
                            .fill(Color.gray.opacity(0.05))
                            .frame(width: max(2000, geometry.size.width), height: max(1500, geometry.size.height))
                            .background(
                                GeometryReader { proxy in
                                    Color.clear.preference(
                                        key: ViewOffsetKey.self,
                                        value: CGPoint(
                                            x: -proxy.frame(in: .named("scroll")).origin.x,
                                            y: -proxy.frame(in: .named("scroll")).origin.y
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
                                // 背景タップで接続選択もリセット
                                viewModel.resetConnectionSelection()
                            }
                        }
                    
                    connectionViews
                    nodeViews
                }
                .coordinateSpace(name: "scroll")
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
                .onPreferenceChange(ViewOffsetKey.self) { value in
                    let newVisibleRect = CGRect(
                        x: value.x,
                        y: value.y,
                        width: geometry.size.width / zoomScale,
                        height: geometry.size.height / zoomScale
                    )
                    visibleRect = newVisibleRect
                }
                }
            }
            
            // 接続中のUI（ScrollView外に配置）
            if viewModel.isConnecting {
                VStack {
                    VStack(spacing: 16) {
                        HStack(spacing: 8) {
                            Image(systemName: "link")
                                .font(.title2)
                            Text("接続中...")
                                .font(.title2)
                                .fontWeight(.medium)
                        }
                        .foregroundColor(.white)
                        
                        Text("接続先をタップするか、キャンセルしてください")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.8))
                        
                        Button(action: {
                            viewModel.cancelConnection()
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: "xmark.circle.fill")
                                Text("キャンセル")
                            }
                            .font(.caption)
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.red.opacity(0.8))
                            .cornerRadius(8)
                        }
                    }
                    .padding(16)
                    .background(Color.blue.opacity(0.9))
                    .cornerRadius(12)
                    .shadow(radius: 4)
                    
                    Spacer()
                }
                .padding()
            }
                
            // チュートリアルオーバーレイ
            TutorialOverlayView(tutorialProgress: viewModel.tutorialProgress)
            
            // ヒント表示
            if viewModel.hintSystem.showHint, let hint = viewModel.hintSystem.currentHint {
                VStack {
                    Spacer()
                    HintView(hint: hint) {
                        viewModel.hintSystem.dismissHint()
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Menu("追加") {
                    ForEach(LogicGateType.allCases, id: \.self) { type in
                        Button(type.displayName) {
                            // 現在表示されている画面の中央付近にランダム配置
                            let centerX = visibleRect.midX
                            let centerY = visibleRect.midY
                            let randomOffset = CGFloat.random(in: -80...80)
                            let nodePosition = CGPoint(
                                x: centerX + randomOffset,
                                y: centerY + randomOffset
                            )
                            viewModel.addNode(type: type, at: nodePosition)
                        }
                    }
                }
                
                Menu("保存") {
                    Button("名前をつけて保存") {
                        showingNamedSave = true
                    }
                    
                    Divider()
                    
                    Section("クイック保存") {
                        ForEach(0..<5) { slot in
                            Button("スロット \(slot + 1)") {
                                if viewModel.hasDataInSlot(slot) {
                                    pendingSaveSlot = slot
                                    showingOverwriteConfirmation = true
                                } else {
                                    saveSlot(slot)
                                }
                            }
                        }
                    }
                }
                
                Menu("ロード") {
                    ForEach(0..<5) { slot in
                        Button("スロット \(slot + 1)") {
                            loadSlot(slot)
                        }
                        .disabled(!viewModel.hasDataInSlot(slot))
                    }
                }
                
                Button("接続") {
                    let _ = viewModel.connectSelectedNodes()
                }
                .disabled(viewModel.selectedNodes.count != 2)

                Button("削除") {
                    showingDeleteNodesConfirmation = true
                }
                .disabled(viewModel.selectedNodes.isEmpty)

                Button("接続削除") {
                    showingConnectionDeleteMenu = true
                }
                .disabled(viewModel.connections.isEmpty)
                
                Button("クリア") {
                    showingClearConfirmation = true
                }
                .disabled(viewModel.nodes.isEmpty && viewModel.connections.isEmpty)
                
                Button("真理値表") {
                    showingTruthTable = true
                }
                .disabled({
                    let hasInputNodes = !viewModel.nodes.filter { $0.type == .input }.isEmpty
                    let hasOutputNodes = !viewModel.nodes.filter { $0.type == .output }.isEmpty
                    return !hasInputNodes || !hasOutputNodes
                }())
                
                Button("チュートリアル") {
                    showingTutorialList = true
                }
            }
        }
        .navigationTitle("論理ゲート サンドボックス")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if let slot = slotNumber {
                performLoadFromSlot(slot)
            }
        }
        .sheet(isPresented: $showingTutorialList) {
            TutorialListView(tutorialProgress: viewModel.tutorialProgress)
        }
        .sheet(isPresented: $showingConnectionDeleteMenu) {
            ConnectionDeleteMenuView(viewModel: viewModel)
        }
        .sheet(isPresented: $showingTruthTable) {
            TruthTableView(viewModel: viewModel)
        }
        .sheet(isPresented: $showingNamedSave) {
            NamedSaveView(viewModel: viewModel)
        }
        .confirmationDialog(
            "スロット \(overwriteSlotDisplayName) に上書き保存しますか？",
            isPresented: $showingOverwriteConfirmation,
            titleVisibility: .visible
        ) {
            Button("上書き保存", role: .destructive) {
                if let slot = pendingSaveSlot {
                    saveSlot(slot)
                }
                pendingSaveSlot = nil
            }
            Button("キャンセル", role: .cancel) {
                pendingSaveSlot = nil
            }
        } message: {
            Text("このスロットの保存済みデータが現在の回路で置き換わります。")
        }
        .confirmationDialog(
            "スロット \(loadSlotDisplayName) をロードしますか？",
            isPresented: $showingLoadConfirmation,
            titleVisibility: .visible
        ) {
            Button("ロード", role: .destructive) {
                if let slot = pendingLoadSlot {
                    performLoadFromSlot(slot)
                }
                pendingLoadSlot = nil
            }
            Button("キャンセル", role: .cancel) {
                pendingLoadSlot = nil
            }
        } message: {
            Text("現在の回路は読み込んだデータで置き換わります。必要なら先に保存してください。")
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
        .alert(
            "保存・読み込みエラー",
            isPresented: Binding(
                get: { persistenceErrorMessage != nil },
                set: { isPresented in
                    if !isPresented {
                        persistenceErrorMessage = nil
                        viewModel.persistenceViewModel.clearLastResult()
                    }
                }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(persistenceErrorMessage ?? "")
        }
    }
    
    private var overwriteSlotDisplayName: String {
        guard let pendingSaveSlot else { return "" }
        return "\(pendingSaveSlot + 1)"
    }
    
    private var loadSlotDisplayName: String {
        guard let pendingLoadSlot else { return "" }
        return "\(pendingLoadSlot + 1)"
    }
    
    private var currentCircuitIsEmpty: Bool {
        viewModel.nodes.isEmpty && viewModel.connections.isEmpty
    }
    
    private func loadSlot(_ slot: Int) {
        if currentCircuitIsEmpty {
            performLoadFromSlot(slot)
        } else {
            pendingLoadSlot = slot
            showingLoadConfirmation = true
        }
    }
    
    private func saveSlot(_ slot: Int) {
        viewModel.saveToSlot(slot)
        updatePersistenceErrorMessage()
    }
    
    private func performLoadFromSlot(_ slot: Int) {
        viewModel.loadFromSlot(slot)
        updatePersistenceErrorMessage()
    }
    
    private func updatePersistenceErrorMessage() {
        persistenceErrorMessage = viewModel.lastErrorMessage
    }
}

struct NodeView: View {
    let node: LogicGateNode
    let isConnecting: Bool
    @ObservedObject var viewModel: SandboxViewModel
    let isDragging: Bool
    let onTap: () -> Void
    let onInputTap: () -> Void
    let onSlotTap: (Bool, Int?) -> Void

    @State private var showingNameEditor = false
    @State private var editedName = ""

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(node.isSelected ? Color.blue.opacity(0.3) : Color.white)
                .stroke(
                    viewModel.recentlyAddedNodeId == node.id ? Color.orange : Color.black,
                    lineWidth: viewModel.recentlyAddedNodeId == node.id ? 4 : 2
                )
                .frame(width: 80, height: 60)
                .shadow(
                    color: viewModel.recentlyAddedNodeId == node.id ? .orange : .clear,
                    radius: viewModel.recentlyAddedNodeId == node.id ? 8 : 0
                )

            VStack(spacing: 2) {
                // ノード名（長押しで編集可能）
                Text(node.name)
                    .font(.caption2)
                    .fontWeight(.medium)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .frame(maxWidth: 75)
                    .onLongPressGesture {
                        if !isConnecting && !isDragging {
                            editedName = node.name
                            showingNameEditor = true
                        }
                    }

                // ゲート種類
                Text(node.type.displayName)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                if node.type == .input {
                    Text(node.state ? "ON" : "OFF")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(width: 40, height: 20)
                        .background(node.state ? Color.green : Color.red)
                        .cornerRadius(10)
                        .onTapGesture {
                            // 接続中でない場合のみ状態切り替え
                            if !viewModel.isConnecting {
                                viewModel.toggleInputState(nodeId: node.id)
                            }
                        }
                } else if node.type == .output {
                    Text(node.state ? "ON" : "OFF")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(width: 50, height: 24)
                        .background(node.state ? Color.green : Color.red)
                        .cornerRadius(12)
                }
            }
            
            // 入力スロット：透明なタップ領域のみ（視覚的スロットは非表示）
            if node.type.inputCount > 0 {
                let inputCount = node.type.inputCount
                let spacing: CGFloat = inputCount <= 2 ? 20 : 15
                
                VStack(spacing: spacing) {
                    ForEach(0..<inputCount, id: \.self) { inputIndex in
                        // タップ領域のみ（視覚的要素なし）
                        Circle()
                            .fill(Color.clear)
                            .frame(width: 20, height: 20)
                            .onTapGesture {
                                if viewModel.isConnecting {
                                    viewModel.finishConnection(toNodeId: node.id, isOutput: false, inputIndex: inputIndex)
                                }
                            }
                    }
                }
                .offset(x: -25, y: 0)
            }
            
            // 出力スロット：透明なタップ領域のみ（視覚的スロットは非表示）
            if node.type.outputCount > 0 {
                Circle()
                    .fill(Color.clear)
                    .frame(width: 20, height: 20)
                    .onTapGesture {
                        if !viewModel.isConnecting {
                            viewModel.startConnection(fromNodeId: node.id, isOutput: true)
                        }
                    }
                    .offset(x: 46, y: 0)
            }
        }
        .position(node.position)
        .alert("ノード名を編集", isPresented: $showingNameEditor) {
            TextField("ノード名", text: $editedName)
            Button("キャンセル", role: .cancel) { }
            Button("保存") {
                viewModel.updateNodeName(id: node.id, name: editedName)
            }
        } message: {
            Text("このノードの名前を入力してください")
        }
        .onTapGesture {
            // ドラッグ中はタップ処理を無視
            if isDragging {
                return
            }

            // 入力ノードのON/OFF切り替え領域を除いて、通常タップは選択切り替え
            viewModel.toggleNodeSelection(id: node.id)
        }
    }
}

struct ConnectionLineView: View {
    let connection: LogicGateConnection
    let nodes: [LogicGateNode]
    let onDelete: () -> Void
    @ObservedObject var viewModel: SandboxViewModel
    @Binding var showingConnectionDeleteMenu: Bool
    
    @State private var animationOffset: CGFloat = 0
    @State private var showSignalFlow: Bool = false
    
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
                    
                    // 信号流れアニメーション
                    if fromNode.state && showSignalFlow {
                        Path { path in
                            path.move(to: fromPosition)
                            path.addLine(to: toPosition)
                        }
                        .trim(from: animationOffset, to: min(animationOffset + 0.3, 1.0))
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.8), Color.yellow.opacity(0.9), Color.white.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            style: StrokeStyle(lineWidth: 6, lineCap: .round)
                        )
                        .shadow(color: .yellow, radius: 4)
                    }
                    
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
                .onAppear {
                    showSignalFlow = true
                    startAnimation()
                }
                .onChange(of: fromNode.state) { oldValue, newValue in
                    if newValue {
                        startAnimation()
                    }
                }
            } else {
                EmptyView()
            }
        }
    }
    
    private func startAnimation() {
        animationOffset = 0
        withAnimation(.linear(duration: 1.0).repeatForever(autoreverses: false)) {
            animationOffset = 1.0
        }
    }
}

struct ConnectionDeleteMenuView: View {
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
                    }
                    .padding(.top, 50)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.connections) { connection in
                                ConnectionItemView(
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
            .navigationTitle("接続削除")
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

struct ConnectionItemView: View {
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
    NavigationView {
        SandboxModeView()
    }
}
