import Foundation
import SwiftUI

/**
 * データの永続化操作を管理するViewModel
 *
 * 単一責任の原則に従い、サンドボックスデータの保存・読み込み・削除に特化しています。
 * スロットベースの保存と名前付き保存の両方をサポートします。
 *
 * Repositoryパターンを使用して具体的な永続化実装から抽象化されています。
 */
class PersistenceViewModel: ObservableObject {
    /// 最後の保存操作の結果（成功またはエラー）
    @Published var lastSaveResult: Result<Void, PersistenceError>?
    /// 最後の読み込み操作の結果（成功またはエラー）
    @Published var lastLoadResult: Result<SandboxSaveData, PersistenceError>?
    /// 現在読み込み中かどうか
    @Published var isLoading = false
    /// 現在保存中かどうか
    @Published var isSaving = false
    
    /// データ永続化を担当するリポジトリ
    private let repository: UserDefaultsSandboxRepository
    /// 連携する回路管理ViewModel（循環参照防止のためweak）
    private weak var circuitViewModel: CircuitViewModel?
    
    /**
     * PersistenceViewModelの初期化
     *
     * デフォルトでUserDefaultsベースのリポジトリを使用します。
     * テスト時はモックリポジトリを注入可能です。
     *
     * - Parameter repository: 使用するリポジトリ実装
     */
    init(repository: UserDefaultsSandboxRepository = UserDefaultsSandboxRepository()) {
        self.repository = repository
    }
    
    /**
     * 連携するCircuitViewModelを設定
     *
     * 保存・読み込み時のデータ取得と更新に使用します。
     *
     * - Parameter circuitViewModel: 連携する回路管理ViewModel
     */
    func setCircuitViewModel(_ circuitViewModel: CircuitViewModel) {
        self.circuitViewModel = circuitViewModel
    }
    
    // MARK: - Slot-based Persistence
    
    /**
     * 指定スロットに現在の回路データを保存
     *
     * 現在の回路状態（ノードと接続）を取得し、指定されたスロットに保存します。
     * 保存状態と結果はPublishedプロパティで監視可能です。
     *
     * - Parameter slotNumber: 保存先スロット番号
     */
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
    
    /**
     * 指定スロットから回路データを読み込み
     *
     * スロットからデータを読み込み、CircuitViewModelにデータを設定して回路を復元します。
     * 読み込み状態と結果はPublishedプロパティで監視可能です。
     *
     * - Parameter slotNumber: 読み込み元スロット番号
     */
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
    
    /**
     * 指定スロットのデータをクリア
     *
     * - Parameter slotNumber: クリア対象スロット番号
     */
    func clearSlot(_ slotNumber: Int) {
        lastSaveResult = nil
        
        do {
            try repository.clearSlot(slotNumber)
            lastSaveResult = .success(())
        } catch {
            if let persistenceError = error as? PersistenceError {
                lastSaveResult = .failure(persistenceError)
            } else {
                lastSaveResult = .failure(.encodingFailed)
            }
        }
    }
    
    /**
     * 指定スロットにデータが存在するかどうかを確認
     *
     * - Parameter slotNumber: 確認対象スロット番号
     * - Returns: データが存在する場合true
     */
    func hasDataInSlot(_ slotNumber: Int) -> Bool {
        return repository.hasDataInSlot(slotNumber)
    }
    
    // MARK: - Named Persistence
    
    /**
     * 現在の回路データを名前付きで保存
     *
     * ユーザーが指定した名前で回路データを保存します。
     * 同名のデータが既に存在する場合はエラーとなります。
     *
     * - Parameter name: 保存時に使用する名前
     */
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
    
    /**
     * 名前を指定して回路データを読み込み
     *
     * 指定された名前のデータを読み込み、回路を復元します。
     *
     * - Parameter name: 読み込み対象のデータ名
     */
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
    
    /**
     * 保存されている全ての名前付きデータの名前一覧を取得
     *
     * - Returns: 保存されているデータ名の配列
     */
    func listSavedNames() -> [String] {
        return repository.listSavedNames()
    }
    
    // MARK: - Error Handling
    
    /**
     * 最後の操作結果をクリア
     *
     * 保存・読み込み結果をリセットし、エラー表示を消去します。
     */
    func clearLastResult() {
        lastSaveResult = nil
        lastLoadResult = nil
    }
    
    /**
     * 最後に発生したエラーのメッセージを取得
     *
     * 保存または読み込み操作でエラーが発生した場合のメッセージを返します。
     *
     * - Returns: エラーメッセージ、エラーがない場合はnil
     */
    var lastErrorMessage: String? {
        if case .failure(let error) = lastSaveResult {
            return error.localizedDescription
        }
        if case .failure(let error) = lastLoadResult {
            return error.localizedDescription
        }
        return nil
    }
    
    /**
     * エラーが発生しているかどうかを返す
     */
    var hasError: Bool {
        return lastErrorMessage != nil
    }
    
    // MARK: - Quick Save/Load Operations
    
    /**
     * クイック保存
     *
     * デフォルトでスロット0に保存します。
     *
     * - Parameter slotNumber: 保存先スロット番号（デフォルト: 0）
     */
    func quickSave(to slotNumber: Int = 0) {
        saveToSlot(slotNumber)
    }
    
    /**
     * クイックロード
     *
     * デフォルトでスロット0から読み込みます。データが存在しない場合は何もしません。
     *
     * - Parameter slotNumber: 読み込み元スロット番号（デフォルト: 0）
     */
    func quickLoad(from slotNumber: Int = 0) {
        if hasDataInSlot(slotNumber) {
            loadFromSlot(slotNumber)
        }
    }
    
    // MARK: - Backup and Export (Future Extension)
    
    /**
     * 現在の回路データをエクスポート用に取得
     *
     * 将来の機能拡張用のメソッドで、ファイルエクスポート等に使用できます。
     *
     * - Returns: 現在の回路データ、CircuitViewModelが未設定の場合nil
     */
    func exportCircuit() -> SandboxSaveData? {
        guard let circuitViewModel = circuitViewModel else { return nil }
        
        return SandboxSaveData(
            nodes: circuitViewModel.nodes,
            connections: circuitViewModel.connections
        )
    }
    
    /**
     * 外部からの回路データをインポート
     *
     * 将来の機能拡張用のメソッドで、ファイルインポート等に使用できます。
     *
     * - Parameter saveData: インポートする回路データ
     */
    func importCircuit(_ saveData: SandboxSaveData) {
        circuitViewModel?.setCircuitData(nodes: saveData.nodes, connections: saveData.connections)
    }
    
    // MARK: - Validation
    
    /**
     * 保存データの妥当性を検証
     *
     * ノードと接続の整合性をチェックし、データが破損していないか確認します。
     * 存在しないノードへの接続がある場合はfalseを返します。
     *
     * - Parameter saveData: 検証対象の保存データ
     * - Returns: データが有効な場合true
     */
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
