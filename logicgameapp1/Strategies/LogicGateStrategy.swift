import Foundation

protocol LogicGateStrategy {
    var gateType: LogicGateType { get }
    var inputCount: Int { get }
    var outputCount: Int { get }
    var displayName: String { get }
    
    func calculate(inputs: [Bool]) -> Bool?
    func validateInputs(_ inputs: [Bool]) -> Bool
}

// MARK: - 具象Strategy実装

struct InputGateStrategy: LogicGateStrategy {
    let gateType: LogicGateType = .input
    let inputCount: Int = 0
    let outputCount: Int = 1
    let displayName: String = "入力"
    
    func calculate(inputs: [Bool]) -> Bool? {
        return nil
    }
    
    func validateInputs(_ inputs: [Bool]) -> Bool {
        return inputs.isEmpty
    }
}

struct OutputGateStrategy: LogicGateStrategy {
    let gateType: LogicGateType = .output
    let inputCount: Int = 4
    let outputCount: Int = 0
    let displayName: String = "出力"
    
    func calculate(inputs: [Bool]) -> Bool? {
        return inputs.isEmpty ? false : inputs.contains(true)
    }
    
    func validateInputs(_ inputs: [Bool]) -> Bool {
        return inputs.count <= inputCount
    }
}

struct AndGateStrategy: LogicGateStrategy {
    let gateType: LogicGateType = .and
    let inputCount: Int = 4
    let outputCount: Int = 1
    let displayName: String = "AND"
    
    func calculate(inputs: [Bool]) -> Bool? {
        guard !inputs.isEmpty else { return false }
        return inputs.allSatisfy { $0 }
    }
    
    func validateInputs(_ inputs: [Bool]) -> Bool {
        return !inputs.isEmpty && inputs.count <= inputCount
    }
}

struct OrGateStrategy: LogicGateStrategy {
    let gateType: LogicGateType = .or
    let inputCount: Int = 4
    let outputCount: Int = 1
    let displayName: String = "OR"
    
    func calculate(inputs: [Bool]) -> Bool? {
        guard !inputs.isEmpty else { return false }
        return inputs.contains(true)
    }
    
    func validateInputs(_ inputs: [Bool]) -> Bool {
        return !inputs.isEmpty && inputs.count <= inputCount
    }
}

struct NotGateStrategy: LogicGateStrategy {
    let gateType: LogicGateType = .not
    let inputCount: Int = 1
    let outputCount: Int = 1
    let displayName: String = "NOT"
    
    func calculate(inputs: [Bool]) -> Bool? {
        guard inputs.count == 1 else { return false }
        return !inputs[0]
    }
    
    func validateInputs(_ inputs: [Bool]) -> Bool {
        return inputs.count == 1
    }
}

struct NandGateStrategy: LogicGateStrategy {
    let gateType: LogicGateType = .nand
    let inputCount: Int = 4
    let outputCount: Int = 1
    let displayName: String = "NAND"
    
    func calculate(inputs: [Bool]) -> Bool? {
        guard !inputs.isEmpty else { return true }
        return !inputs.allSatisfy { $0 }
    }
    
    func validateInputs(_ inputs: [Bool]) -> Bool {
        return !inputs.isEmpty && inputs.count <= inputCount
    }
}

struct NorGateStrategy: LogicGateStrategy {
    let gateType: LogicGateType = .nor
    let inputCount: Int = 4
    let outputCount: Int = 1
    let displayName: String = "NOR"
    
    func calculate(inputs: [Bool]) -> Bool? {
        guard !inputs.isEmpty else { return true }
        return !inputs.contains(true)
    }
    
    func validateInputs(_ inputs: [Bool]) -> Bool {
        return !inputs.isEmpty && inputs.count <= inputCount
    }
}

struct XorGateStrategy: LogicGateStrategy {
    let gateType: LogicGateType = .xor
    let inputCount: Int = 4
    let outputCount: Int = 1
    let displayName: String = "XOR"
    
    func calculate(inputs: [Bool]) -> Bool? {
        guard !inputs.isEmpty else { return false }
        return inputs.filter { $0 }.count % 2 == 1
    }
    
    func validateInputs(_ inputs: [Bool]) -> Bool {
        return !inputs.isEmpty && inputs.count <= inputCount
    }
}