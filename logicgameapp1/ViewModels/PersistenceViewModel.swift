import Foundation
import SwiftUI

class PersistenceViewModel: ObservableObject {
    @Published var lastSaveResult: Result<Void, PersistenceError>?
    @Published var lastLoadResult: Result<SandboxSaveData, PersistenceError>?
    @Published var isLoading = false
    @Published var isSaving = false
    
    private let repository: UserDefaultsSandboxRepository
    private weak var circuitViewModel: CircuitViewModel?
    
    init(repository: UserDefaultsSandboxRepository = UserDefaultsSandboxRepository()) {
        self.repository = repository
    }
    
    func setCircuitViewModel(_ circuitViewModel: CircuitViewModel) {
        self.circuitViewModel = circuitViewModel
    }
    
    // MARK: - Slot-based Persistence
    
    func saveToSlot(_ slotNumber: Int) {
        guard let circuitViewModel = circuitViewModel else { return }
        
        isSaving = true
        lastSaveResult = nil
        
        let saveData = SandboxSaveData(
            nodes: circuitViewModel.nodes,
            connections: circuitViewModel.connections
        )
        
        do {
            try repository.saveToSlot(saveData, slotNumber: slotNumber)
            lastSaveResult = .success(())
        } catch {
            if let persistenceError = error as? PersistenceError {
                lastSaveResult = .failure(persistenceError)
            } else {
                lastSaveResult = .failure(.encodingFailed)
            }
        }
        
        isSaving = false
    }
    
    func loadFromSlot(_ slotNumber: Int) {
        guard let circuitViewModel = circuitViewModel else { return }
        
        isLoading = true
        lastLoadResult = nil
        
        do {
            let saveData = try repository.loadFromSlot(slotNumber)
            circuitViewModel.setCircuitData(nodes: saveData.nodes, connections: saveData.connections)
            lastLoadResult = .success(saveData)
        } catch {
            if let persistenceError = error as? PersistenceError {
                lastLoadResult = .failure(persistenceError)
            } else {
                lastLoadResult = .failure(.decodingFailed)
            }
        }
        
        isLoading = false
    }
    
    func clearSlot(_ slotNumber: Int) {
        do {
            try repository.clearSlot(slotNumber)
        } catch {
            print("Failed to clear slot \(slotNumber): \(error)")
        }
    }
    
    func hasDataInSlot(_ slotNumber: Int) -> Bool {
        return repository.hasDataInSlot(slotNumber)
    }
    
    // MARK: - Named Persistence
    
    func saveWithName(_ name: String) {
        guard let circuitViewModel = circuitViewModel else { return }
        
        isSaving = true
        lastSaveResult = nil
        
        let saveData = SandboxSaveData(
            name: name,
            nodes: circuitViewModel.nodes,
            connections: circuitViewModel.connections
        )
        
        do {
            try repository.saveWithName(saveData, name: name)
            lastSaveResult = .success(())
        } catch {
            if let persistenceError = error as? PersistenceError {
                lastSaveResult = .failure(persistenceError)
            } else {
                lastSaveResult = .failure(.encodingFailed)
            }
        }
        
        isSaving = false
    }
    
    func loadByName(_ name: String) {
        guard let circuitViewModel = circuitViewModel else { return }
        
        isLoading = true
        lastLoadResult = nil
        
        do {
            let saveData = try repository.loadByName(name)
            circuitViewModel.setCircuitData(nodes: saveData.nodes, connections: saveData.connections)
            lastLoadResult = .success(saveData)
        } catch {
            if let persistenceError = error as? PersistenceError {
                lastLoadResult = .failure(persistenceError)
            } else {
                lastLoadResult = .failure(.decodingFailed)
            }
        }
        
        isLoading = false
    }
    
    func listSavedNames() -> [String] {
        return repository.listSavedNames()
    }
    
    // MARK: - Error Handling
    
    func clearLastResult() {
        lastSaveResult = nil
        lastLoadResult = nil
    }
    
    var lastErrorMessage: String? {
        if case .failure(let error) = lastSaveResult {
            return error.localizedDescription
        }
        if case .failure(let error) = lastLoadResult {
            return error.localizedDescription
        }
        return nil
    }
    
    var hasError: Bool {
        return lastErrorMessage != nil
    }
    
    // MARK: - Quick Save/Load Operations
    
    func quickSave(to slotNumber: Int = 0) {
        saveToSlot(slotNumber)
    }
    
    func quickLoad(from slotNumber: Int = 0) {
        if hasDataInSlot(slotNumber) {
            loadFromSlot(slotNumber)
        }
    }
    
    // MARK: - Backup and Export (Future Extension)
    
    func exportCircuit() -> SandboxSaveData? {
        guard let circuitViewModel = circuitViewModel else { return nil }
        
        return SandboxSaveData(
            nodes: circuitViewModel.nodes,
            connections: circuitViewModel.connections
        )
    }
    
    func importCircuit(_ saveData: SandboxSaveData) {
        circuitViewModel?.setCircuitData(nodes: saveData.nodes, connections: saveData.connections)
    }
    
    // MARK: - Validation
    
    func validateSaveData(_ saveData: SandboxSaveData) -> Bool {
        // 基本的な検証
        let nodeIds = Set(saveData.nodes.map { $0.id })
        
        for connection in saveData.connections {
            // 接続されているノードが存在するかチェック
            if !nodeIds.contains(connection.fromNodeId) || !nodeIds.contains(connection.toNodeId) {
                return false
            }
        }
        
        return true
    }
}