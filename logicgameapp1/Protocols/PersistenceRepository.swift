import Foundation

protocol PersistenceRepository {
    associatedtype DataType: Codable
    
    func save(_ data: DataType, to key: String) throws
    func load(from key: String) throws -> DataType
    func delete(key: String) throws
    func exists(key: String) -> Bool
    func listKeys() -> [String]
}

protocol SandboxPersistenceRepository: PersistenceRepository where DataType == SandboxSaveData {
    func saveToSlot(_ data: SandboxSaveData, slotNumber: Int) throws
    func loadFromSlot(_ slotNumber: Int) throws -> SandboxSaveData
    func clearSlot(_ slotNumber: Int) throws
    func hasDataInSlot(_ slotNumber: Int) -> Bool
    func saveWithName(_ data: SandboxSaveData, name: String) throws
    func loadByName(_ name: String) throws -> SandboxSaveData
    func listSavedNames() -> [String]
}

enum PersistenceError: Error, LocalizedError {
    case dataNotFound(key: String)
    case encodingFailed
    case decodingFailed
    case invalidSlotNumber(Int)
    case nameAlreadyExists(String)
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

struct SandboxSaveData: Codable, Identifiable {
    let id: UUID
    let name: String?
    let nodes: [LogicGateNode]
    let connections: [LogicGateConnection]
    let createdAt: Date
    let modifiedAt: Date
    
    init(name: String? = nil, nodes: [LogicGateNode], connections: [LogicGateConnection]) {
        self.id = UUID()
        self.name = name
        self.nodes = nodes
        self.connections = connections
        self.createdAt = Date()
        self.modifiedAt = Date()
    }
}