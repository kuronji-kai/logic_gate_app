import Foundation

class UserDefaultsSandboxRepository: SandboxPersistenceRepository {
    typealias DataType = SandboxSaveData
    
    private let userDefaults: UserDefaults
    private let maxSlots: Int
    
    init(userDefaults: UserDefaults = .standard, maxSlots: Int = 5) {
        self.userDefaults = userDefaults
        self.maxSlots = maxSlots
    }
    
    // MARK: - PersistenceRepository
    
    func save(_ data: SandboxSaveData, to key: String) throws {
        guard let encoded = try? JSONEncoder().encode(data) else {
            throw PersistenceError.encodingFailed
        }
        userDefaults.set(encoded, forKey: key)
    }
    
    func load(from key: String) throws -> SandboxSaveData {
        guard let data = userDefaults.data(forKey: key) else {
            throw PersistenceError.dataNotFound(key: key)
        }
        
        guard let decoded = try? JSONDecoder().decode(SandboxSaveData.self, from: data) else {
            throw PersistenceError.decodingFailed
        }
        
        return decoded
    }
    
    func delete(key: String) throws {
        userDefaults.removeObject(forKey: key)
    }
    
    func exists(key: String) -> Bool {
        return userDefaults.object(forKey: key) != nil
    }
    
    func listKeys() -> [String] {
        let allKeys = userDefaults.dictionaryRepresentation().keys
        return allKeys.filter { $0.hasPrefix("sandbox_") }
    }
    
    // MARK: - SandboxPersistenceRepository
    
    func saveToSlot(_ data: SandboxSaveData, slotNumber: Int) throws {
        guard isValidSlotNumber(slotNumber) else {
            throw PersistenceError.invalidSlotNumber(slotNumber)
        }
        
        let key = slotKey(for: slotNumber)
        try save(data, to: key)
    }
    
    func loadFromSlot(_ slotNumber: Int) throws -> SandboxSaveData {
        guard isValidSlotNumber(slotNumber) else {
            throw PersistenceError.invalidSlotNumber(slotNumber)
        }
        
        let key = slotKey(for: slotNumber)
        return try load(from: key)
    }
    
    func clearSlot(_ slotNumber: Int) throws {
        guard isValidSlotNumber(slotNumber) else {
            throw PersistenceError.invalidSlotNumber(slotNumber)
        }
        
        let key = slotKey(for: slotNumber)
        try delete(key: key)
    }
    
    func hasDataInSlot(_ slotNumber: Int) -> Bool {
        guard isValidSlotNumber(slotNumber) else {
            return false
        }
        
        let key = slotKey(for: slotNumber)
        return exists(key: key)
    }
    
    func saveWithName(_ data: SandboxSaveData, name: String) throws {
        let key = namedKey(for: name)
        
        if exists(key: key) {
            throw PersistenceError.nameAlreadyExists(name)
        }
        
        try save(data, to: key)
    }
    
    func loadByName(_ name: String) throws -> SandboxSaveData {
        let key = namedKey(for: name)
        return try load(from: key)
    }
    
    func listSavedNames() -> [String] {
        let allKeys = listKeys()
        let namedKeys = allKeys.filter { $0.hasPrefix("sandbox_named_") }
        return namedKeys.compactMap { key in
            let prefix = "sandbox_named_"
            guard key.hasPrefix(prefix) else { return nil }
            return String(key.dropFirst(prefix.count))
        }
    }
    
    // MARK: - Private Methods
    
    private func isValidSlotNumber(_ slotNumber: Int) -> Bool {
        return slotNumber >= 0 && slotNumber < maxSlots
    }
    
    private func slotKey(for slotNumber: Int) -> String {
        return "sandbox_slot_\(slotNumber)"
    }
    
    private func namedKey(for name: String) -> String {
        return "sandbox_named_\(name)"
    }
}

// MARK: - In-Memory Repository for Testing

class InMemorySandboxRepository: SandboxPersistenceRepository {
    typealias DataType = SandboxSaveData
    
    private var storage: [String: SandboxSaveData] = [:]
    private let maxSlots: Int
    
    init(maxSlots: Int = 5) {
        self.maxSlots = maxSlots
    }
    
    func save(_ data: SandboxSaveData, to key: String) throws {
        storage[key] = data
    }
    
    func load(from key: String) throws -> SandboxSaveData {
        guard let data = storage[key] else {
            throw PersistenceError.dataNotFound(key: key)
        }
        return data
    }
    
    func delete(key: String) throws {
        storage.removeValue(forKey: key)
    }
    
    func exists(key: String) -> Bool {
        return storage[key] != nil
    }
    
    func listKeys() -> [String] {
        return Array(storage.keys)
    }
    
    func saveToSlot(_ data: SandboxSaveData, slotNumber: Int) throws {
        guard slotNumber >= 0 && slotNumber < maxSlots else {
            throw PersistenceError.invalidSlotNumber(slotNumber)
        }
        
        let key = "slot_\(slotNumber)"
        try save(data, to: key)
    }
    
    func loadFromSlot(_ slotNumber: Int) throws -> SandboxSaveData {
        guard slotNumber >= 0 && slotNumber < maxSlots else {
            throw PersistenceError.invalidSlotNumber(slotNumber)
        }
        
        let key = "slot_\(slotNumber)"
        return try load(from: key)
    }
    
    func clearSlot(_ slotNumber: Int) throws {
        guard slotNumber >= 0 && slotNumber < maxSlots else {
            throw PersistenceError.invalidSlotNumber(slotNumber)
        }
        
        let key = "slot_\(slotNumber)"
        try delete(key: key)
    }
    
    func hasDataInSlot(_ slotNumber: Int) -> Bool {
        guard slotNumber >= 0 && slotNumber < maxSlots else {
            return false
        }
        
        let key = "slot_\(slotNumber)"
        return exists(key: key)
    }
    
    func saveWithName(_ data: SandboxSaveData, name: String) throws {
        let key = "named_\(name)"
        
        if exists(key: key) {
            throw PersistenceError.nameAlreadyExists(name)
        }
        
        try save(data, to: key)
    }
    
    func loadByName(_ name: String) throws -> SandboxSaveData {
        let key = "named_\(name)"
        return try load(from: key)
    }
    
    func listSavedNames() -> [String] {
        let allKeys = listKeys()
        return allKeys.compactMap { key in
            guard key.hasPrefix("named_") else { return nil }
            return String(key.dropFirst("named_".count))
        }
    }
}