import Foundation

/**
 * データの永続化を抽象化するリポジトリプロトコル
 *
 * 具体的な永続化実装（UserDefaults、Core Data、ファイルシステムなど）
 * から抽象化され、データの保存・読み込み・削除の基本操作を定義します。
 *
 * ジェネリクスを使用してタイプセーフな操作を保証します。
 */
protocol PersistenceRepository {
    /// 永続化するデータの型（Codableに準拠する必要あり）
    associatedtype DataType: Codable
    
    /**
     * データをキーと共に保存
     *
     * - Parameters:
     *   - data: 保存するデータ
     *   - key: データを識別するキー
     * - Throws: 保存に失敗した場合にPersistenceErrorをスロー
     */
    func save(_ data: DataType, to key: String) throws
    
    /**
     * キーを指定してデータを読み込み
     *
     * - Parameter key: データを識別するキー
     * - Returns: 読み込まれたデータ
     * - Throws: データが見つからない場合やデコードに失敗した場合にエラーをスロー
     */
    func load(from key: String) throws -> DataType
    
    /**
     * キーを指定してデータを削除
     *
     * - Parameter key: 削除するデータのキー
     * - Throws: 削除に失敗した場合にエラーをスロー
     */
    func delete(key: String) throws
    
    /**
     * 指定したキーのデータが存在するかチェック
     *
     * - Parameter key: 確認するキー
     * - Returns: データが存在する場合true
     */
    func exists(key: String) -> Bool
    
    /**
     * 保存されている全てのキーを取得
     *
     * - Returns: キーの配列
     */
    func listKeys() -> [String]
}

/**
 * サンドボックスデータ専用の永続化リポジトリプロトコル
 *
 * PersistenceRepositoryを特化し、サンドボックスの
 * 回路データの保存・読み込みに特化した操作を提供します。
 *
 * スロットベースの保存と名前付き保存の両方をサポートします。
 */
protocol SandboxPersistenceRepository: PersistenceRepository where DataType == SandboxSaveData {
    
    /**
     * 指定スロットにデータを保存
     *
     * - Parameters:
     *   - data: 保存するサンドボックスデータ
     *   - slotNumber: 保存先のスロット番号
     * - Throws: 無効なスロット番号または保存失敗時にエラーをスロー
     */
    func saveToSlot(_ data: SandboxSaveData, slotNumber: Int) throws
    
    /**
     * 指定スロットからデータを読み込み
     *
     * - Parameter slotNumber: 読み込み元のスロット番号
     * - Returns: 読み込まれたサンドボックスデータ
     * - Throws: データが見つからない場合やデコードに失敗した場合にエラーをスロー
     */
    func loadFromSlot(_ slotNumber: Int) throws -> SandboxSaveData
    
    /**
     * 指定スロットのデータをクリア
     *
     * - Parameter slotNumber: クリアするスロット番号
     * - Throws: 無効なスロット番号の場合にエラーをスロー
     */
    func clearSlot(_ slotNumber: Int) throws
    
    /**
     * 指定スロットにデータが存在するかチェック
     *
     * - Parameter slotNumber: 確認するスロット番号
     * - Returns: データが存在する場合true
     */
    func hasDataInSlot(_ slotNumber: Int) -> Bool
    
    /**
     * 名前を指定してデータを保存
     *
     * - Parameters:
     *   - data: 保存するサンドボックスデータ
     *   - name: データの名前
     * - Throws: 同名のデータが既に存在する場合や保存失敗時にエラーをスロー
     */
    func saveWithName(_ data: SandboxSaveData, name: String) throws
    
    /**
     * 名前を指定してデータを読み込み
     *
     * - Parameter name: データの名前
     * - Returns: 読み込まれたサンドボックスデータ
     * - Throws: データが見つからない場合やデコードに失敗した場合にエラーをスロー
     */
    func loadByName(_ name: String) throws -> SandboxSaveData
    
    /**
     * 保存されている全ての名前付きデータの名前を取得
     *
     * - Returns: 保存されているデータ名の配列
     */
    func listSavedNames() -> [String]
}

/**
 * 永続化操作で発生するエラータイプ
 *
 * データの保存・読み込み・削除操作で発生する
 * 様々なエラー状況を分類し、適切なエラーメッセージを提供します。
 */
enum PersistenceError: Error, LocalizedError {
    /// 指定されたキーのデータが見つからない場合
    case dataNotFound(key: String)
    /// データのエンコードに失敗した場合
    case encodingFailed
    /// データのデコードに失敗した場合
    case decodingFailed
    /// 無効なスロット番号が指定された場合
    case invalidSlotNumber(Int)
    /// 同名のデータが既に存在する場合
    case nameAlreadyExists(String)
    /// ストレージシステムが利用できない場合
    case storageUnavailable
    
    var errorDescription: String? {
        switch self {
        case .dataNotFound(let key):
            return "データが見つかりません: \(key)"
        case .encodingFailed:
            return "データのエンコードに失敗しました"
        case .decodingFailed:
            return "データのデコードに失敗しました"
        case .invalidSlotNumber(let slot):
            return "無効なスロット番号です: \(slot)"
        case .nameAlreadyExists(let name):
            return "同じ名前のデータが既に存在します: \(name)"
        case .storageUnavailable:
            return "ストレージが利用できません"
        }
    }
}

/**
 * サンドボックスモードの保存データを表現する構造体
 *
 * 論理回路のノード、接続、メタデータを含む
 * 完全なサンドボックス状態のスナップショットです。
 *
 * Codable: JSON等への変換・復元をサポート
 * Identifiable: SwiftUIでの一意識別に使用
 */
struct SandboxSaveData: Codable, Identifiable {
    /// 保存データの一意識別子
    let id: UUID
    /// ユーザーが指定した名前（オプショナル）
    let name: String?
    /// 回路内の論理ゲートノード配列
    let nodes: [LogicGateNode]
    /// ノード間の接続情報配列
    let connections: [LogicGateConnection]
    /// データ作成日時
    let createdAt: Date
    /// データ最終更新日時
    let modifiedAt: Date
    
    /**
     * サンドボックス保存データの初期化
     *
     * 新しい保存データインスタンスを作成し、
     * IDと日時を自動生成します。
     *
     * - Parameters:
     *   - name: データの名前（省略可能）
     *   - nodes: 保存する論理ゲートノード配列
     *   - connections: 保存する接続情報配列
     */
    init(name: String? = nil, nodes: [LogicGateNode], connections: [LogicGateConnection]) {
        self.id = UUID()
        self.name = name
        self.nodes = nodes
        self.connections = connections
        self.createdAt = Date()
        self.modifiedAt = Date()
    }
}