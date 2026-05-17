import SwiftUI

struct NamedSaveView: View {
    @ObservedObject var viewModel: SandboxViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var circuitName = ""
    @State private var circuitDescription = ""
    @State private var savedCircuits: [SavedCircuit] = []
    @State private var showingNameInput = false
    @State private var selectedCircuit: SavedCircuit?
    @State private var pendingLoadCircuit: SavedCircuit?
    @State private var pendingDeleteCircuit: SavedCircuit?
    @State private var showingLoadConfirmation = false
    @State private var showingDeleteConfirmation = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // 新規保存セクション
                VStack(spacing: 16) {
                    Text("現在の回路を保存")
                        .font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    VStack(spacing: 12) {
                        Button(action: {
                            showingNameInput = true
                        }) {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundColor(.blue)
                                Text("新しい回路として保存")
                                    .fontWeight(.medium)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.secondary)
                                    .font(.caption)
                            }
                            .padding()
                            .background(Color(.secondarySystemBackground))
                            .cornerRadius(10)
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        HStack {
                            Text("ノード数: \(viewModel.nodes.count)")
                            Spacer()
                            Text("接続数: \(viewModel.connections.count)")
                        }
                        .font(.caption)
                        .foregroundColor(.secondary)
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                
                Divider()
                
                // 保存済み回路一覧
                VStack(alignment: .leading, spacing: 12) {
                    Text("保存済み回路")
                        .font(.headline)
                        .padding(.horizontal)
                        .padding(.top)
                    
                    if savedCircuits.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "folder")
                                .font(.system(size: 40))
                                .foregroundColor(.gray)
                            Text("保存された回路がありません")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 8) {
                                ForEach(savedCircuits) { circuit in
                                    SavedCircuitRow(
                                        circuit: circuit,
                                        onLoad: {
                                            requestLoadCircuit(circuit)
                                        },
                                        onDelete: {
                                            pendingDeleteCircuit = circuit
                                            showingDeleteConfirmation = true
                                        }
                                    )
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
            }
            .navigationTitle("回路の保存・読み込み")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完了") {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            loadSavedCircuits()
        }
        .alert("回路に名前をつけて保存", isPresented: $showingNameInput) {
            TextField("回路名", text: $circuitName)
            TextField("説明（オプション）", text: $circuitDescription)
            Button("保存") {
                saveCircuit()
            }
            .disabled(circuitName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            Button("キャンセル", role: .cancel) {}
        } message: {
            Text("回路に分かりやすい名前をつけてください")
        }
        .confirmationDialog(
            "「\(pendingLoadCircuitName)」を読み込みますか？",
            isPresented: $showingLoadConfirmation,
            titleVisibility: .visible
        ) {
            Button("読み込む", role: .destructive) {
                if let circuit = pendingLoadCircuit {
                    loadCircuit(circuit)
                }
                pendingLoadCircuit = nil
            }
            Button("キャンセル", role: .cancel) {
                pendingLoadCircuit = nil
            }
        } message: {
            Text("現在の回路は読み込んだデータで置き換わります。必要なら先に保存してください。")
        }
        .confirmationDialog(
            "「\(pendingDeleteCircuitName)」を削除しますか？",
            isPresented: $showingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("削除", role: .destructive) {
                if let circuit = pendingDeleteCircuit {
                    deleteCircuit(circuit)
                }
                pendingDeleteCircuit = nil
            }
            Button("キャンセル", role: .cancel) {
                pendingDeleteCircuit = nil
            }
        } message: {
            Text("保存した回路データが削除されます。")
        }
    }
    
    private func saveCircuit() {
        let trimmedName = circuitName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        
        let newCircuit = SavedCircuit(
            id: UUID(),
            name: trimmedName,
            description: circuitDescription.trimmingCharacters(in: .whitespacesAndNewlines),
            nodes: viewModel.nodes,
            connections: viewModel.connections,
            nodeCount: viewModel.nodes.count,
            connectionCount: viewModel.connections.count,
            createdAt: Date()
        )
        
        var circuits = loadSavedCircuitsFromStorage()
        circuits.append(newCircuit)
        saveSavedCircuitsToStorage(circuits)
        
        savedCircuits = circuits
        circuitName = ""
        circuitDescription = ""
    }
    
    private func loadCircuit(_ circuit: SavedCircuit) {
        // 新しいアーキテクチャではsetCircuitDataメソッドを使用
        viewModel.circuitViewModel.setCircuitData(nodes: circuit.nodes, connections: circuit.connections)
        
        viewModel.calculateOutputs()
        dismiss()
    }
    
    private func requestLoadCircuit(_ circuit: SavedCircuit) {
        if currentCircuitIsEmpty {
            loadCircuit(circuit)
        } else {
            pendingLoadCircuit = circuit
            showingLoadConfirmation = true
        }
    }
    
    private func deleteCircuit(_ circuit: SavedCircuit) {
        var circuits = savedCircuits
        circuits.removeAll { $0.id == circuit.id }
        saveSavedCircuitsToStorage(circuits)
        savedCircuits = circuits
    }
    
    private func loadSavedCircuits() {
        savedCircuits = loadSavedCircuitsFromStorage()
    }
    
    private func loadSavedCircuitsFromStorage() -> [SavedCircuit] {
        guard let data = UserDefaults.standard.data(forKey: "SavedCircuits"),
              let circuits = try? JSONDecoder().decode([SavedCircuit].self, from: data) else {
            return []
        }
        return circuits.sorted { $0.createdAt > $1.createdAt }
    }
    
    private func saveSavedCircuitsToStorage(_ circuits: [SavedCircuit]) {
        guard let data = try? JSONEncoder().encode(circuits) else { return }
        UserDefaults.standard.set(data, forKey: "SavedCircuits")
    }
    
    private var currentCircuitIsEmpty: Bool {
        viewModel.nodes.isEmpty && viewModel.connections.isEmpty
    }
    
    private var pendingLoadCircuitName: String {
        pendingLoadCircuit?.name ?? ""
    }
    
    private var pendingDeleteCircuitName: String {
        pendingDeleteCircuit?.name ?? ""
    }
}

struct SavedCircuitRow: View {
    let circuit: SavedCircuit
    let onLoad: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(circuit.name)
                    .font(.headline)
                    .lineLimit(1)
                
                if !circuit.description.isEmpty {
                    Text(circuit.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                HStack {
                    Label("\(circuit.nodeCount)", systemImage: "circle")
                    Label("\(circuit.connectionCount)", systemImage: "link")
                    Spacer()
                    Text(formatDate(circuit.createdAt))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            
            Spacer()
            
            HStack(spacing: 8) {
                Button(action: onLoad) {
                    Image(systemName: "arrow.down.circle.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
                
                Button(action: onDelete) {
                    Image(systemName: "trash.circle.fill")
                        .font(.title2)
                        .foregroundColor(.red)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(10)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

// 保存された回路のデータ構造
struct SavedCircuit: Identifiable, Codable {
    let id: UUID
    let name: String
    let description: String
    let nodes: [LogicGateNode]
    let connections: [LogicGateConnection]
    let nodeCount: Int
    let connectionCount: Int
    let createdAt: Date
}

#Preview {
    NamedSaveView(viewModel: SandboxViewModel())
}
