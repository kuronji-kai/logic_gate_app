import Foundation
import CoreGraphics

// チュートリアルコンテンツの定義
struct TutorialContent {

    // MARK: - 回路図データ生成ヘルパー

    /// ANDゲート回路の完成例データを生成
    static func createANDCircuitDiagram() -> CircuitDiagramData {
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

        return CircuitDiagramData(
            nodes: [inputA, inputB, andGate, output],
            connections: [conn1, conn2, conn3]
        )
    }

    /// ORゲート回路の完成例データを生成
    static func createORCircuitDiagram() -> CircuitDiagramData {
        let inputA = LogicGateNode(
            type: .input,
            position: CGPoint(x: 100, y: 80),
            state: true,
            name: "入力A"
        )

        let inputB = LogicGateNode(
            type: .input,
            position: CGPoint(x: 100, y: 140),
            state: false,
            name: "入力B"
        )

        let orGate = LogicGateNode(
            type: .or,
            position: CGPoint(x: 200, y: 110),
            name: "OR"
        )

        let output = LogicGateNode(
            type: .output,
            position: CGPoint(x: 300, y: 110),
            state: true,
            name: "出力"
        )

        let conn1 = LogicGateConnection(
            fromNodeId: inputA.id,
            toNodeId: orGate.id,
            toInputIndex: 0
        )

        let conn2 = LogicGateConnection(
            fromNodeId: inputB.id,
            toNodeId: orGate.id,
            toInputIndex: 1
        )

        let conn3 = LogicGateConnection(
            fromNodeId: orGate.id,
            toNodeId: output.id,
            toInputIndex: 0
        )

        return CircuitDiagramData(
            nodes: [inputA, inputB, orGate, output],
            connections: [conn1, conn2, conn3]
        )
    }

    /// NOTゲート回路の完成例データを生成
    static func createNOTCircuitDiagram() -> CircuitDiagramData {
        let input = LogicGateNode(
            type: .input,
            position: CGPoint(x: 100, y: 110),
            state: false,
            name: "入力"
        )

        let notGate = LogicGateNode(
            type: .not,
            position: CGPoint(x: 200, y: 110),
            name: "NOT"
        )

        let output = LogicGateNode(
            type: .output,
            position: CGPoint(x: 300, y: 110),
            state: true,
            name: "出力"
        )

        let conn1 = LogicGateConnection(
            fromNodeId: input.id,
            toNodeId: notGate.id,
            toInputIndex: 0
        )

        let conn2 = LogicGateConnection(
            fromNodeId: notGate.id,
            toNodeId: output.id,
            toInputIndex: 0
        )

        return CircuitDiagramData(
            nodes: [input, notGate, output],
            connections: [conn1, conn2]
        )
    }

    /// XORゲート回路の完成例データを生成
    static func createXORCircuitDiagram() -> CircuitDiagramData {
        let inputA = LogicGateNode(
            type: .input,
            position: CGPoint(x: 100, y: 80),
            state: true,
            name: "入力A"
        )

        let inputB = LogicGateNode(
            type: .input,
            position: CGPoint(x: 100, y: 140),
            state: false,
            name: "入力B"
        )

        let xorGate = LogicGateNode(
            type: .xor,
            position: CGPoint(x: 200, y: 110),
            name: "XOR"
        )

        let output = LogicGateNode(
            type: .output,
            position: CGPoint(x: 300, y: 110),
            state: true,
            name: "出力"
        )

        let conn1 = LogicGateConnection(
            fromNodeId: inputA.id,
            toNodeId: xorGate.id,
            toInputIndex: 0
        )

        let conn2 = LogicGateConnection(
            fromNodeId: inputB.id,
            toNodeId: xorGate.id,
            toInputIndex: 1
        )

        let conn3 = LogicGateConnection(
            fromNodeId: xorGate.id,
            toNodeId: output.id,
            toInputIndex: 0
        )

        return CircuitDiagramData(
            nodes: [inputA, inputB, xorGate, output],
            connections: [conn1, conn2, conn3]
        )
    }

    /// NANDゲート回路の完成例データを生成
    static func createNANDCircuitDiagram() -> CircuitDiagramData {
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

        let nandGate = LogicGateNode(
            type: .nand,
            position: CGPoint(x: 200, y: 110),
            name: "NAND"
        )

        let output = LogicGateNode(
            type: .output,
            position: CGPoint(x: 300, y: 110),
            state: false,
            name: "出力"
        )

        let conn1 = LogicGateConnection(
            fromNodeId: inputA.id,
            toNodeId: nandGate.id,
            toInputIndex: 0
        )

        let conn2 = LogicGateConnection(
            fromNodeId: inputB.id,
            toNodeId: nandGate.id,
            toInputIndex: 1
        )

        let conn3 = LogicGateConnection(
            fromNodeId: nandGate.id,
            toNodeId: output.id,
            toInputIndex: 0
        )

        return CircuitDiagramData(
            nodes: [inputA, inputB, nandGate, output],
            connections: [conn1, conn2, conn3]
        )
    }

    /// NORゲート回路の完成例データを生成
    static func createNORCircuitDiagram() -> CircuitDiagramData {
        let inputA = LogicGateNode(
            type: .input,
            position: CGPoint(x: 100, y: 80),
            state: false,
            name: "入力A"
        )

        let inputB = LogicGateNode(
            type: .input,
            position: CGPoint(x: 100, y: 140),
            state: false,
            name: "入力B"
        )

        let norGate = LogicGateNode(
            type: .nor,
            position: CGPoint(x: 200, y: 110),
            name: "NOR"
        )

        let output = LogicGateNode(
            type: .output,
            position: CGPoint(x: 300, y: 110),
            state: true,
            name: "出力"
        )

        let conn1 = LogicGateConnection(
            fromNodeId: inputA.id,
            toNodeId: norGate.id,
            toInputIndex: 0
        )

        let conn2 = LogicGateConnection(
            fromNodeId: inputB.id,
            toNodeId: norGate.id,
            toInputIndex: 1
        )

        let conn3 = LogicGateConnection(
            fromNodeId: norGate.id,
            toNodeId: output.id,
            toInputIndex: 0
        )

        return CircuitDiagramData(
            nodes: [inputA, inputB, norGate, output],
            connections: [conn1, conn2, conn3]
        )
    }

    /// 半加算器回路の完成例データを生成
    static func createHalfAdderCircuitDiagram() -> CircuitDiagramData {
        let inputA = LogicGateNode(
            type: .input,
            position: CGPoint(x: 80, y: 100),
            state: true,
            name: "入力A"
        )

        let inputB = LogicGateNode(
            type: .input,
            position: CGPoint(x: 80, y: 160),
            state: true,
            name: "入力B"
        )

        let xorGate = LogicGateNode(
            type: .xor,
            position: CGPoint(x: 200, y: 100),
            name: "XOR"
        )

        let andGate = LogicGateNode(
            type: .and,
            position: CGPoint(x: 200, y: 160),
            name: "AND"
        )

        let sumOutput = LogicGateNode(
            type: .output,
            position: CGPoint(x: 320, y: 100),
            state: false,
            name: "Sum"
        )

        let carryOutput = LogicGateNode(
            type: .output,
            position: CGPoint(x: 320, y: 160),
            state: true,
            name: "Carry"
        )

        // XORゲートへの接続
        let conn1 = LogicGateConnection(
            fromNodeId: inputA.id,
            toNodeId: xorGate.id,
            toInputIndex: 0
        )

        let conn2 = LogicGateConnection(
            fromNodeId: inputB.id,
            toNodeId: xorGate.id,
            toInputIndex: 1
        )

        // ANDゲートへの接続
        let conn3 = LogicGateConnection(
            fromNodeId: inputA.id,
            toNodeId: andGate.id,
            toInputIndex: 0
        )

        let conn4 = LogicGateConnection(
            fromNodeId: inputB.id,
            toNodeId: andGate.id,
            toInputIndex: 1
        )

        // 出力への接続
        let conn5 = LogicGateConnection(
            fromNodeId: xorGate.id,
            toNodeId: sumOutput.id,
            toInputIndex: 0
        )

        let conn6 = LogicGateConnection(
            fromNodeId: andGate.id,
            toNodeId: carryOutput.id,
            toInputIndex: 0
        )

        return CircuitDiagramData(
            nodes: [inputA, inputB, xorGate, andGate, sumOutput, carryOutput],
            connections: [conn1, conn2, conn3, conn4, conn5, conn6]
        )
    }

    /// 2ビット比較器回路の完成例データを生成（簡略版）
    static func createComparatorCircuitDiagram() -> CircuitDiagramData {
        let a1 = LogicGateNode(
            type: .input,
            position: CGPoint(x: 60, y: 70),
            state: true,
            name: "A1"
        )

        let a0 = LogicGateNode(
            type: .input,
            position: CGPoint(x: 60, y: 110),
            state: false,
            name: "A0"
        )

        let b1 = LogicGateNode(
            type: .input,
            position: CGPoint(x: 60, y: 150),
            state: false,
            name: "B1"
        )

        let b0 = LogicGateNode(
            type: .input,
            position: CGPoint(x: 60, y: 190),
            state: true,
            name: "B0"
        )

        let xorGate = LogicGateNode(
            type: .xor,
            position: CGPoint(x: 180, y: 130),
            name: "XOR"
        )

        let outputGreater = LogicGateNode(
            type: .output,
            position: CGPoint(x: 300, y: 100),
            state: true,
            name: "A>B"
        )

        let outputEqual = LogicGateNode(
            type: .output,
            position: CGPoint(x: 300, y: 140),
            state: false,
            name: "A=B"
        )

        let outputLess = LogicGateNode(
            type: .output,
            position: CGPoint(x: 300, y: 180),
            state: false,
            name: "A<B"
        )

        let conn1 = LogicGateConnection(
            fromNodeId: a1.id,
            toNodeId: xorGate.id,
            toInputIndex: 0
        )

        let conn2 = LogicGateConnection(
            fromNodeId: b1.id,
            toNodeId: xorGate.id,
            toInputIndex: 1
        )

        return CircuitDiagramData(
            nodes: [a1, a0, b1, b0, xorGate, outputGreater, outputEqual, outputLess],
            connections: [conn1, conn2]
        )
    }

    /// SRラッチ回路の完成例データを生成
    static func createSRLatchCircuitDiagram() -> CircuitDiagramData {
        let inputS = LogicGateNode(
            type: .input,
            position: CGPoint(x: 80, y: 100),
            state: false,
            name: "S (Set)"
        )

        let inputR = LogicGateNode(
            type: .input,
            position: CGPoint(x: 80, y: 180),
            state: false,
            name: "R (Reset)"
        )

        let norGate1 = LogicGateNode(
            type: .nor,
            position: CGPoint(x: 200, y: 100),
            name: "NOR1"
        )

        let norGate2 = LogicGateNode(
            type: .nor,
            position: CGPoint(x: 200, y: 180),
            name: "NOR2"
        )

        let outputQ = LogicGateNode(
            type: .output,
            position: CGPoint(x: 320, y: 100),
            state: false,
            name: "Q"
        )

        let outputQbar = LogicGateNode(
            type: .output,
            position: CGPoint(x: 320, y: 180),
            state: true,
            name: "Q̄"
        )

        // S → NOR1
        let conn1 = LogicGateConnection(
            fromNodeId: inputS.id,
            toNodeId: norGate1.id,
            toInputIndex: 0
        )

        // R → NOR2
        let conn2 = LogicGateConnection(
            fromNodeId: inputR.id,
            toNodeId: norGate2.id,
            toInputIndex: 0
        )

        // NOR1 → Q
        let conn3 = LogicGateConnection(
            fromNodeId: norGate1.id,
            toNodeId: outputQ.id,
            toInputIndex: 0
        )

        // NOR2 → Q̄
        let conn4 = LogicGateConnection(
            fromNodeId: norGate2.id,
            toNodeId: outputQbar.id,
            toInputIndex: 0
        )

        return CircuitDiagramData(
            nodes: [inputS, inputR, norGate1, norGate2, outputQ, outputQbar],
            connections: [conn1, conn2, conn3, conn4]
        )
    }

    /// パリティチェッカー回路の完成例データを生成
    static func createParityCheckerCircuitDiagram() -> CircuitDiagramData {
        let input1 = LogicGateNode(
            type: .input,
            position: CGPoint(x: 80, y: 80),
            state: true,
            name: "D0"
        )

        let input2 = LogicGateNode(
            type: .input,
            position: CGPoint(x: 80, y: 120),
            state: false,
            name: "D1"
        )

        let input3 = LogicGateNode(
            type: .input,
            position: CGPoint(x: 80, y: 160),
            state: true,
            name: "D2"
        )

        let xorGate1 = LogicGateNode(
            type: .xor,
            position: CGPoint(x: 200, y: 100),
            name: "XOR1"
        )

        let xorGate2 = LogicGateNode(
            type: .xor,
            position: CGPoint(x: 300, y: 130),
            name: "XOR2"
        )

        let output = LogicGateNode(
            type: .output,
            position: CGPoint(x: 380, y: 130),
            state: false,
            name: "Parity"
        )

        let conn1 = LogicGateConnection(
            fromNodeId: input1.id,
            toNodeId: xorGate1.id,
            toInputIndex: 0
        )

        let conn2 = LogicGateConnection(
            fromNodeId: input2.id,
            toNodeId: xorGate1.id,
            toInputIndex: 1
        )

        let conn3 = LogicGateConnection(
            fromNodeId: xorGate1.id,
            toNodeId: xorGate2.id,
            toInputIndex: 0
        )

        let conn4 = LogicGateConnection(
            fromNodeId: input3.id,
            toNodeId: xorGate2.id,
            toInputIndex: 1
        )

        let conn5 = LogicGateConnection(
            fromNodeId: xorGate2.id,
            toNodeId: output.id,
            toInputIndex: 0
        )

        return CircuitDiagramData(
            nodes: [input1, input2, input3, xorGate1, xorGate2, output],
            connections: [conn1, conn2, conn3, conn4, conn5]
        )
    }

    /// 4ビット加算器回路の完成例データを生成（簡略版）
    static func createFourBitAdderCircuitDiagram() -> CircuitDiagramData {
        // 1ビット目
        let a0 = LogicGateNode(
            type: .input,
            position: CGPoint(x: 60, y: 80),
            state: true,
            name: "A0"
        )

        let b0 = LogicGateNode(
            type: .input,
            position: CGPoint(x: 60, y: 120),
            state: false,
            name: "B0"
        )

        let xor0 = LogicGateNode(
            type: .xor,
            position: CGPoint(x: 160, y: 100),
            name: "XOR0"
        )

        let and0 = LogicGateNode(
            type: .and,
            position: CGPoint(x: 160, y: 140),
            name: "AND0"
        )

        let s0 = LogicGateNode(
            type: .output,
            position: CGPoint(x: 260, y: 100),
            state: true,
            name: "S0"
        )

        // 2ビット目（簡略化）
        let a1 = LogicGateNode(
            type: .input,
            position: CGPoint(x: 60, y: 180),
            state: true,
            name: "A1"
        )

        let s1 = LogicGateNode(
            type: .output,
            position: CGPoint(x: 260, y: 180),
            state: false,
            name: "S1"
        )

        let conn1 = LogicGateConnection(
            fromNodeId: a0.id,
            toNodeId: xor0.id,
            toInputIndex: 0
        )

        let conn2 = LogicGateConnection(
            fromNodeId: b0.id,
            toNodeId: xor0.id,
            toInputIndex: 1
        )

        let conn3 = LogicGateConnection(
            fromNodeId: a0.id,
            toNodeId: and0.id,
            toInputIndex: 0
        )

        let conn4 = LogicGateConnection(
            fromNodeId: b0.id,
            toNodeId: and0.id,
            toInputIndex: 1
        )

        let conn5 = LogicGateConnection(
            fromNodeId: xor0.id,
            toNodeId: s0.id,
            toInputIndex: 0
        )

        return CircuitDiagramData(
            nodes: [a0, b0, a1, xor0, and0, s0, s1],
            connections: [conn1, conn2, conn3, conn4, conn5]
        )
    }

    
    // 基本的な論理ゲート入門チュートリアル
    static let basicLogicGatesTutorial = Tutorial(
        title: "論理ゲート入門",
        description: "基本的な論理ゲートの使い方を学び、簡単な回路を作成します",
        difficulty: .beginner,
        estimatedTime: 10,
        steps: [
            // ステップ1: 基本説明
            TutorialStep(
                title: "論理ゲートとは？",
                description: "論理ゲートは、デジタル回路の基本的な構成要素です。入力信号を受け取り、論理演算を行って出力信号を生成します。\n\n最も基本的なゲートから始めましょう。",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil
            ),
            
            // 4入力対応の説明ステップ
            TutorialStep(
                title: "4入力対応について",
                description: "このアプリの論理ゲートは**4入力対応**です！\n\n• AND、OR、NAND、NOR、XORゲート：最大4つの入力\n• 出力ノード：最大4つの信号を受信可能\n• NOTゲート：1入力（論理的に正しい）\n\n複雑な回路や実用的な回路を作成できます。空いている入力スロットは自動的にfalse（OFF）として扱われます。",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil
            ),
            
            // ステップ2: 入力ノード配置
            TutorialStep(
                title: "入力ノードを配置",
                description: "まず、入力ノードを配置しましょう。下部のツールバーから「入力」ボタンをタップして、画面に配置してください。\n\n入力ノードは回路への信号の入り口です。",
                type: .interactive,
                targetAction: "place_input",
                highlightElements: ["input_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["input"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                ),
                hints: [
                    "画面下部のツールバーを確認してください",
                    "青い円のアイコンが「入力」ボタンです",
                    "「入力」ボタンをタップしてから、画面の空いている場所をタップしてください"
                ],
                detailedGuidance: "入力ノードの配置方法：\n\n1. 画面下部のツールバーを見つけてください\n2. 青い円のアイコンの「入力」ボタンをタップします\n3. 画面の空いている場所（中央付近がおすすめ）をタップします\n4. 入力ノードが配置されたら成功です\n\n入力ノードは論理回路の出発点となる重要な要素です。",
                autoDemo: true
            ),
            
            // ステップ3: 入力ノードの操作
            TutorialStep(
                title: "入力ノードをタップ",
                description: "配置した入力ノードをタップしてみましょう。状態がON/OFFに切り替わります。\n\n入力ノードをタップして、状態を変更してください。",
                type: .interactive,
                targetAction: "toggle_input",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: "input_toggled"
                ),
                hints: [
                    "先ほど配置した入力ノード（四角い枠）を直接タップしてください",
                    "ノードの下部にある「ON/OFF」表示の部分をタップしてみてください",
                    "正しくタップされると、色が赤（OFF）から緑（ON）に変わります"
                ],
                detailedGuidance: "入力ノードの操作方法：\n\n1. 配置した入力ノードを見つけてください\n2. ノードの下部にある「OFF」（赤色）の表示をタップします\n3. 正しく操作されると「ON」（緑色）に変わります\n4. 再度タップすると「OFF」に戻ります\n\nこれが論理回路の入力信号の制御方法です。"
            ),
            
            // ステップ4: ANDゲート配置
            TutorialStep(
                title: "ANDゲートを配置",
                description: "次に、ANDゲートを配置します。ANDゲートは、すべての入力がONの時のみ出力がONになります。\n\nツールバーから「AND」ボタンをタップして配置してください。",
                type: .interactive,
                targetAction: "place_and",
                highlightElements: ["and_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["and"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            // ステップ5: 2つ目の入力ノード配置
            TutorialStep(
                title: "2つ目の入力ノードを配置",
                description: "ANDゲートには2つの入力が必要です。もう1つ入力ノードを配置しましょう。",
                type: .interactive,
                targetAction: "place_second_input",
                highlightElements: ["input_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["input", "input"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            // ステップ6: 出力ノード配置
            TutorialStep(
                title: "出力ノードを配置",
                description: "回路の結果を表示するために、出力ノードを配置します。出力ノードは結果を視覚的に表示します。\n\nツールバーから「出力」ボタンをタップして配置してください。",
                type: .interactive,
                targetAction: "place_output",
                highlightElements: ["output_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["output"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            // ステップ7: 接続の説明
            TutorialStep(
                title: "ノードを接続する方法",
                description: "ノード同士を接続して回路を完成させましょう。\n\n接続方法：\n1. 出力元ノードの青い丸をタップ\n2. 接続先ノードの灰色の丸をタップ\n\nまず、1つ目の入力ノードをANDゲートに接続してください。",
                type: .interactive,
                targetAction: "connect_first_input",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: 1,
                    expectedOutput: nil,
                    customValidation: nil
                ),
                hints: [
                    "入力ノードの右側にある青い小さな丸を最初にタップしてください",
                    "次にANDゲートの左側にある灰色の小さな丸をタップしてください", 
                    "正しく接続されると、青い線が表示されます"
                ],
                detailedGuidance: "ノード接続の詳細手順：\n\n1. 入力ノードを見つけてください（「入力」と書かれた四角いノード）\n2. そのノードの右端にある青い小さな丸（出力スロット）をタップします\n3. 次にANDゲートを見つけてください（「AND」と書かれたノード）\n4. ANDゲートの左側にある灰色の小さな丸（入力スロット）をタップします\n5. 成功すると青い線で接続されます\n\n重要：必ず「出力→入力」の順番でタップしてください。",
                visualGuides: [
                    "出力スロット：青い丸",
                    "入力スロット：灰色の丸", 
                    "接続線：青い線で表示"
                ]
            ),
            
            // 接続線削除機能の説明ステップ
            TutorialStep(
                title: "接続線の削除方法",
                description: "間違った接続を修正するために、接続線を削除する方法を覚えましょう。\n\n削除方法：\n• 接続線をタップして削除メニューを開く\n• 上部ツールバーの「接続削除」ボタンを使用\n\n削除メニューでは、各接続の詳細情報を確認してから安全に削除できます。",
                type: .explanation,
                targetAction: nil,
                highlightElements: ["connection_delete_button"],
                validationCriteria: nil,
                hints: [
                    "接続線（青い線）を直接タップすると削除メニューが開きます",
                    "上部の「接続削除」ボタンからもアクセスできます",
                    "削除する前に接続の詳細を確認できます"
                ],
                detailedGuidance: "接続線削除の詳細手順：\n\n【方法1：接続線から直接】\n1. 削除したい接続線（青い線）をタップします\n2. 削除メニューが開きます\n3. 該当する接続の赤いゴミ箱ボタンをタップします\n\n【方法2：ツールバーから】\n1. 上部ツールバーの「接続削除」ボタンをタップします\n2. 全ての接続線のリストが表示されます\n3. 削除したい接続の赤いゴミ箱ボタンをタップします\n\nどちらの方法でも安全に接続を削除できます。"
            ),
            
            // ステップ8: 2つ目の接続
            TutorialStep(
                title: "2つ目の入力を接続",
                description: "2つ目の入力ノードもANDゲートに接続してください。\n\nANDゲートの上下2つの入力スロットを使って接続します。",
                type: .interactive,
                targetAction: "connect_second_input",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: 2,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            // ステップ9: 出力を接続
            TutorialStep(
                title: "出力ノードを接続",
                description: "最後に、ANDゲートの出力を出力ノードに接続して回路を完成させましょう。",
                type: .interactive,
                targetAction: "connect_output",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: 3,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            // ステップ10: 動作確認
            TutorialStep(
                title: "ANDゲートの動作確認",
                description: "素晴らしい！ANDゲート回路が完成しました。\n\n入力ノードをタップして、ANDゲートの動作を確認してみましょう：\n• 両方の入力がONの時のみ出力がON\n• どちらか一方でもOFFなら出力はOFF",
                type: .validation,
                targetAction: "test_and_gate",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: nil,
                    expectedOutput: true,
                    customValidation: "and_gate_working"
                )
            ),
            
            // ステップ11: 完了
            TutorialStep(
                title: "チュートリアル完了！",
                description: "おめでとうございます！基本的な論理ゲート回路を作成できました。\n\nこれで以下のことを学びました：\n• 入力ノードの配置と操作\n• ANDゲートの動作原理\n• ノード間の接続方法\n• 出力ノードでの結果確認\n\n次のチュートリアルで、他の論理ゲートも学習してみましょう！",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil
            ),
            
            // ステップ12: 成功例の回路図
            TutorialStep(
                title: "成功例の回路図",
                description: "完成したANDゲート回路の例をご覧ください。\n\n• 入力ノード2つがANDゲートに接続されています\n• ANDゲートの出力が出力ノードに接続されています\n• この構成により、両方の入力がONの時のみ出力がONになります\n\n下の回路図を参考に、自分の回路と比較してみましょう。",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil,
                solutionCircuit: createANDCircuitDiagram()
            )
        ],
        prerequisites: [],
        learningObjectives: [
            "基本的な論理ゲートの概念を理解する",
            "入力ノードと出力ノードの使い方を覚える",
            "ANDゲートの真理値表を理解する",
            "ノード間の接続方法をマスターする"
        ]
    )
    
    // ORゲート学習チュートリアル
    static let orGateTutorial = Tutorial(
        title: "ORゲートを学ぼう",
        description: "ORゲートの動作原理を学び、ANDゲートとの違いを理解します",
        difficulty: .beginner,
        estimatedTime: 8,
        steps: [
            TutorialStep(
                title: "ORゲートとは？",
                description: "ORゲートは、いずれかの入力がONの時に出力がONになる論理ゲートです。\n\nANDゲートとは異なり、すべての入力がONである必要はありません。",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil
            ),
            
            TutorialStep(
                title: "ORゲート回路を作成",
                description: "入力ノード2つ、ORゲート1つ、出力ノード1つを配置して、ORゲート回路を作成してください。\n\n前回学んだ手順を思い出しながら作成しましょう。",
                type: .interactive,
                targetAction: "create_or_circuit",
                highlightElements: ["or_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["input", "input", "or", "output"],
                    requiredConnections: 3,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "ORゲートの動作確認",
                description: "ORゲートの動作を確認しましょう：\n• 少なくとも1つの入力がONなら出力がON\n• 両方の入力がOFFの時のみ出力がOFF\n\n様々な入力パターンを試してみてください。",
                type: .validation,
                targetAction: "test_or_gate",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: "or_gate_working"
                )
            ),
            
            // ORゲート成功例の回路図
            TutorialStep(
                title: "ORゲート回路図",
                description: "完成したORゲート回路の例をご覧ください。\n\n• いずれかの入力がONの時に出力がONになります\n• ORゲートは『少なくとも1つ』の条件で動作します\n• ANDゲートとの違いを理解しましたか？\n\n下の回路図を参考に、自分の回路と比較してみましょう。",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil,
                solutionCircuit: createORCircuitDiagram()
            )
        ],
        prerequisites: ["基本的な論理ゲート入門"],
        learningObjectives: [
            "ORゲートの動作原理を理解する",
            "ANDゲートとORゲートの違いを把握する",
            "ORゲートの真理値表を理解する"
        ]
    )
    
    // NOTゲート学習チュートリアル
    static let notGateTutorial = Tutorial(
        title: "NOTゲートを学ぼう",
        description: "NOTゲート（インバーター）の動作原理を学び、信号の反転について理解します",
        difficulty: .beginner,
        estimatedTime: 6,
        steps: [
            TutorialStep(
                title: "NOTゲートとは？",
                description: "NOTゲート（インバーター）は、入力信号を反転させる論理ゲートです。\n\n• 入力がONの時、出力はOFF\n• 入力がOFFの時、出力はON\n\n他のゲートと異なり、入力は1つだけです。",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil
            ),
            
            TutorialStep(
                title: "NOTゲート回路を作成",
                description: "入力ノード1つ、NOTゲート1つ、出力ノード1つを配置して、NOTゲート回路を作成してください。\n\nNOTゲートは入力が1つだけなので、接続も簡単です。",
                type: .interactive,
                targetAction: "create_not_circuit",
                highlightElements: ["not_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["input", "not", "output"],
                    requiredConnections: 2,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "NOTゲートの動作確認",
                description: "NOTゲートの動作を確認しましょう：\n• 入力がOFFの時 → 出力がON\n• 入力がONの時 → 出力がOFF\n\n入力ノードをタップして、出力の変化を観察してください。",
                type: .validation,
                targetAction: "test_not_gate",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: "not_gate_working"
                )
            ),
            
            // NOTゲート成功例の回路図
            TutorialStep(
                title: "NOTゲート回路図",
                description: "完成したNOTゲート回路の例をご覧ください。\n\n• NOTゲートは入力を1つだけ持ちます\n• 入力信号を反転させて出力します\n• インバーター（反転器）とも呼ばれます\n\nシンプルですが重要な論理演算です！\n\n下の回路図を参考に、自分の回路と比較してみましょう。",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil,
                solutionCircuit: createNOTCircuitDiagram()
            )
        ],
        prerequisites: ["基本的な論理ゲート入門"],
        learningObjectives: [
            "NOTゲートの動作原理を理解する",
            "信号の反転という概念を学ぶ",
            "NOTゲートの真理値表を理解する"
        ]
    )
    
    // NANDゲート学習チュートリアル
    static let nandGateTutorial = Tutorial(
        title: "NANDゲートを学ぼう",
        description: "NANDゲート（NOT AND）の動作原理を学び、ANDゲートとの違いを理解します",
        difficulty: .intermediate,
        estimatedTime: 8,
        steps: [
            TutorialStep(
                title: "NANDゲートとは？",
                description: "NANDゲートは「NOT AND」の略で、ANDゲートの出力を反転させた論理ゲートです。\n\n• すべての入力がONの時のみ出力がOFF\n• それ以外の場合は出力がON\n\nANDゲートの逆の動作をします。",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil
            ),
            
            TutorialStep(
                title: "NANDゲート回路を作成",
                description: "入力ノード2つ、NANDゲート1つ、出力ノード1つを配置して、NANDゲート回路を作成してください。\n\nANDゲートと同じ構成ですが、動作が逆になります。",
                type: .interactive,
                targetAction: "create_nand_circuit",
                highlightElements: ["nand_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["input", "input", "nand", "output"],
                    requiredConnections: 3,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "NANDゲートの動作確認",
                description: "NANDゲートの動作を確認しましょう：\n• 両方の入力がONの時 → 出力がOFF\n• それ以外の場合 → 出力がON\n\nANDゲートと比較して違いを理解してください。",
                type: .validation,
                targetAction: "test_nand_gate",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: "nand_gate_working"
                )
            ),

            // NANDゲート成功例の回路図
            TutorialStep(
                title: "NANDゲート回路図",
                description: "完成したNANDゲート回路の例をご覧ください。\n\n• すべての入力がONの時のみ出力がOFFになります\n• NANDゲートは「万能ゲート」として知られています\n• NANDゲートだけで他の全ての論理ゲートを作れます\n\n下の回路図を参考に、自分の回路と比較してみましょう。",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil,
                solutionCircuit: createNANDCircuitDiagram()
            )
        ],
        prerequisites: ["基本的な論理ゲート入門", "NOTゲートを学ぼう"],
        learningObjectives: [
            "NANDゲートの動作原理を理解する",
            "ANDゲートとNANDゲートの違いを把握する",
            "NANDゲートの真理値表を理解する"
        ]
    )
    
    // NORゲート学習チュートリアル
    static let norGateTutorial = Tutorial(
        title: "NORゲートを学ぼう",
        description: "NORゲート（NOT OR）の動作原理を学び、ORゲートとの違いを理解します",
        difficulty: .intermediate,
        estimatedTime: 8,
        steps: [
            TutorialStep(
                title: "NORゲートとは？",
                description: "NORゲートは「NOT OR」の略で、ORゲートの出力を反転させた論理ゲートです。\n\n• すべての入力がOFFの時のみ出力がON\n• いずれかの入力がONなら出力がOFF\n\nORゲートの逆の動作をします。",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil
            ),
            
            TutorialStep(
                title: "NORゲート回路を作成",
                description: "入力ノード2つ、NORゲート1つ、出力ノード1つを配置して、NORゲート回路を作成してください。\n\nORゲートと同じ構成ですが、動作が逆になります。",
                type: .interactive,
                targetAction: "create_nor_circuit",
                highlightElements: ["nor_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["input", "input", "nor", "output"],
                    requiredConnections: 3,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "NORゲートの動作確認",
                description: "NORゲートの動作を確認しましょう：\n• 両方の入力がOFFの時 → 出力がON\n• いずれかの入力がONの時 → 出力がOFF\n\nORゲートと比較して違いを理解してください。",
                type: .validation,
                targetAction: "test_nor_gate",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: "nor_gate_working"
                )
            ),

            // NORゲート成功例の回路図
            TutorialStep(
                title: "NORゲート回路図",
                description: "完成したNORゲート回路の例をご覧ください。\n\n• すべての入力がOFFの時のみ出力がONになります\n• NORゲートもNANDと同じく「万能ゲート」です\n• NORゲートだけで他の全ての論理ゲートを作れます\n\n下の回路図を参考に、自分の回路と比較してみましょう。",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil,
                solutionCircuit: createNORCircuitDiagram()
            )
        ],
        prerequisites: ["ORゲートを学ぼう", "NOTゲートを学ぼう"],
        learningObjectives: [
            "NORゲートの動作原理を理解する",
            "ORゲートとNORゲートの違いを把握する",
            "NORゲートの真理値表を理解する"
        ]
    )
    
    // XORゲート学習チュートリアル
    static let xorGateTutorial = Tutorial(
        title: "XORゲートを学ぼう",
        description: "XORゲート（排他的論理和）の動作原理を学び、特殊な論理演算を理解します",
        difficulty: .intermediate,
        estimatedTime: 10,
        steps: [
            TutorialStep(
                title: "XORゲートとは？",
                description: "XORゲート（排他的論理和）は、入力が異なる時のみ出力がONになる特殊な論理ゲートです。\n\n• 入力が同じ（両方OFFまたは両方ON）→ 出力がOFF\n• 入力が異なる（一方がON、他方がOFF）→ 出力がON\n\n「どちらか一方のみ」という条件で動作します。",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil
            ),
            
            TutorialStep(
                title: "XORゲート回路を作成",
                description: "入力ノード2つ、XORゲート1つ、出力ノード1つを配置して、XORゲート回路を作成してください。\n\nXORゲートは他のゲートと異なる特殊な動作をします。",
                type: .interactive,
                targetAction: "create_xor_circuit",
                highlightElements: ["xor_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["input", "input", "xor", "output"],
                    requiredConnections: 3,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "XORゲートの動作確認",
                description: "XORゲートの動作を確認しましょう：\n• 入力が (OFF, OFF) → 出力がOFF\n• 入力が (OFF, ON) → 出力がON\n• 入力が (ON, OFF) → 出力がON\n• 入力が (ON, ON) → 出力がOFF\n\n4つの組み合わせをすべて試してみてください。",
                type: .validation,
                targetAction: "test_xor_gate",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: "xor_gate_working"
                )
            ),
            
            TutorialStep(
                title: "XORゲートの応用",
                description: "XORゲートは以下のような場面で使用されます：\n• デジタル加算器\n• パリティチェック\n• 暗号化\n• 差分検出\n\n「排他的」という概念を理解することで、より複雑な回路設計ができるようになります。",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil
            ),

            // XORゲート成功例の回路図
            TutorialStep(
                title: "XORゲート回路図",
                description: "完成したXORゲート回路の例をご覧ください。\n\n• 入力が異なる時のみ出力がONになります\n• XORゲートは「排他的論理和」を実現します\n• 半加算器などで重要な役割を果たします\n\n下の回路図を参考に、自分の回路と比較してみましょう。",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil,
                solutionCircuit: createXORCircuitDiagram()
            )
        ],
        prerequisites: ["基本的な論理ゲート入門", "ORゲートを学ぼう"],
        learningObjectives: [
            "XORゲートの動作原理を理解する",
            "排他的論理和の概念を学ぶ",
            "XORゲートの真理値表を理解する",
            "XORゲートの実用的な応用を知る"
        ]
    )
    
    // 半加算器チュートリアル（応用編）
    static let halfAdderTutorial = Tutorial(
        title: "半加算器を作ろう",
        description: "XORゲートとANDゲートを組み合わせて、2つの1ビット数値を加算する半加算器回路を作成します",
        difficulty: .advanced,
        estimatedTime: 15,
        steps: [
            TutorialStep(
                title: "半加算器とは？",
                description: "半加算器は、2つの1ビット数値を加算する基本的なデジタル回路です。\n\n出力は2つあります：\n• 和（Sum）: 加算結果の下位ビット\n• 桁上がり（Carry）: 加算結果の上位ビット\n\n例：1 + 1 = 10（2進数）\n和 = 0、桁上がり = 1",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil
            ),
            
            TutorialStep(
                title: "真理値表を理解しよう",
                description: "半加算器の真理値表：\n\nA | B | Sum | Carry\n0 | 0 |  0  |   0\n0 | 1 |  1  |   0\n1 | 0 |  1  |   0\n1 | 1 |  0  |   1\n\n• Sum（和）はXORゲートで実現\n• Carry（桁上がり）はANDゲートで実現",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil
            ),
            
            TutorialStep(
                title: "入力ノードを2つ配置",
                description: "半加算器には2つの入力（AとB）が必要です。\n\n入力ノードを2つ配置してください。これらが加算される2つの1ビット数値になります。",
                type: .interactive,
                targetAction: "place_two_inputs",
                highlightElements: ["input_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["input", "input"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "XORゲートを配置（Sum用）",
                description: "和（Sum）を計算するためにXORゲートを配置します。\n\nXORゲートは入力が異なる時のみ出力がONになるため、半加算器の和の計算に最適です。",
                type: .interactive,
                targetAction: "place_xor_for_sum",
                highlightElements: ["xor_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["xor"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "ANDゲートを配置（Carry用）",
                description: "桁上がり（Carry）を計算するためにANDゲートを配置します。\n\nANDゲートは両方の入力がONの時のみ出力がONになるため、桁上がりの計算に使用します。",
                type: .interactive,
                targetAction: "place_and_for_carry",
                highlightElements: ["and_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["and"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "出力ノードを2つ配置",
                description: "半加算器の結果を表示するために、出力ノードを2つ配置します：\n• 1つ目：和（Sum）用\n• 2つ目：桁上がり（Carry）用",
                type: .interactive,
                targetAction: "place_two_outputs",
                highlightElements: ["output_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["output", "output"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "入力をXORゲートに接続",
                description: "2つの入力ノードをXORゲート（和用）に接続してください。\n\n接続順序：\n1. 入力A → XORゲートの上の入力\n2. 入力B → XORゲートの下の入力",
                type: .interactive,
                targetAction: "connect_inputs_to_xor",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: 2,
                    expectedOutput: nil,
                    customValidation: "inputs_connected_to_xor"
                )
            ),
            
            TutorialStep(
                title: "入力をANDゲートに接続",
                description: "同じ2つの入力ノードをANDゲート（桁上がり用）にも接続してください。\n\n1つの入力から複数のゲートへ接続することで、同じ信号を複数の場所で使用できます。",
                type: .interactive,
                targetAction: "connect_inputs_to_and",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: 4,
                    expectedOutput: nil,
                    customValidation: "inputs_connected_to_both_gates"
                )
            ),
            
            TutorialStep(
                title: "XORゲートを和の出力に接続",
                description: "XORゲートの出力を1つ目の出力ノード（和用）に接続してください。\n\nこれで半加算器の和の部分が完成します。",
                type: .interactive,
                targetAction: "connect_xor_to_sum_output",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: 5,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "ANDゲートを桁上がりの出力に接続",
                description: "ANDゲートの出力を2つ目の出力ノード（桁上がり用）に接続してください。\n\nこれで半加算器回路が完成します！",
                type: .interactive,
                targetAction: "connect_and_to_carry_output",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: 6,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "半加算器の動作確認",
                description: "半加算器の動作を確認しましょう！\n\n以下のパターンを試してください：\n• 0 + 0 = 0（和=0, 桁上がり=0）\n• 0 + 1 = 1（和=1, 桁上がり=0）\n• 1 + 0 = 1（和=1, 桁上がり=0）\n• 1 + 1 = 10（和=0, 桁上がり=1）\n\n入力ノードをタップして各パターンを確認してください。",
                type: .validation,
                targetAction: "test_half_adder",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: "half_adder_working"
                )
            ),
            
            TutorialStep(
                title: "半加算器完成！",
                description: "おめでとうございます！半加算器を作成できました。\n\nこの回路は：\n• コンピューターの算術演算装置の基礎\n• CPUの加算器の構成要素\n• デジタル計算の基本単位\n\nとして使用されています。\n\n次は全加算器など、より複雑な回路に挑戦してみましょう！",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil
            ),
            
            // 半加算器成功例の回路図
            TutorialStep(
                title: "半加算器回路図",
                description: "完成した半加算器回路の例をご覧ください。\n\n• XORゲートが和（Sum）を計算\n• ANDゲートが桁上がり（Carry）を計算\n• 1つの入力から複数のゲートに接続されています\n\nデジタル加算の基本構造です！\n\n下の回路図を参考に、自分の回路と比較してみましょう。",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil,
                solutionCircuit: createHalfAdderCircuitDiagram()
            )
        ],
        prerequisites: ["基本的な論理ゲート入門", "XORゲートを学ぼう"],
        learningObjectives: [
            "半加算器の動作原理を理解する",
            "複数のゲートを組み合わせた回路設計を学ぶ",
            "デジタル加算の基礎概念を習得する",
            "実用的な論理回路の構成方法を覚える"
        ]
    )
    
    // 2ビット比較器チュートリアル（応用編）
    static let comparatorTutorial = Tutorial(
        title: "2ビット比較器を作ろう",
        description: "複数の論理ゲートを組み合わせて、2つの2ビット数値の大小を比較する回路を作成します",
        difficulty: .advanced,
        estimatedTime: 20,
        steps: [
            TutorialStep(
                title: "2ビット比較器とは？",
                description: "2ビット比較器は、2つの2ビット数値（A1A0とB1B0）を比較する回路です。\n\n出力は3つ：\n• A > B（Aの方が大きい）\n• A = B（Aと同じ）\n• A < B（Aの方が小さい）\n\n例：10（2進数）と01（2進数）を比較\n→ A > B が出力される",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil
            ),
            
            TutorialStep(
                title: "比較ロジックの理解",
                description: "2ビット比較の条件：\n\n• A > B の場合：\n  - A1 > B1 または\n  - A1 = B1 かつ A0 > B0\n\n• A = B の場合：\n  - A1 = B1 かつ A0 = B0\n\n• A < B の場合：\n  - A1 < B1 または\n  - A1 = B1 かつ A0 < B0",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil
            ),
            
            TutorialStep(
                title: "入力ノードを4つ配置",
                description: "2つの2ビット数値を表現するために、入力ノードを4つ配置します：\n• A1（Aの上位ビット）\n• A0（Aの下位ビット）\n• B1（Bの上位ビット）\n• B0（Bの下位ビット）",
                type: .interactive,
                targetAction: "place_four_inputs",
                highlightElements: ["input_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["input", "input", "input", "input"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "等値検出用のゲートを配置",
                description: "各ビットの等値を検出するために、XNORゲートまたはXORゲート+NOTゲートを使用します。\n\nまず、A1とB1の等値検出用にXORゲートとNOTゲートを配置してください。",
                type: .interactive,
                targetAction: "place_equality_gates",
                highlightElements: ["xor_button", "not_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["xor", "not"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "比較回路の構築",
                description: "この段階では基本的な構造を作成し、実際の比較ロジックは簡略化して学習します。\n\n残りの論理ゲート（AND、OR）を配置して、基本的な比較回路を完成させてください。",
                type: .interactive,
                targetAction: "build_comparison_logic",
                highlightElements: ["and_button", "or_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["and", "or"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "出力ノードの配置",
                description: "比較結果を表示するために出力ノードを3つ配置します：\n• A > B 用\n• A = B 用  \n• A < B 用",
                type: .interactive,
                targetAction: "place_three_outputs",
                highlightElements: ["output_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["output", "output", "output"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "回路の接続",
                description: "入力ノードを各論理ゲートに接続し、最終的に出力ノードまで接続してください。\n\n簡略化した比較回路として、基本的な接続パターンを学習します。",
                type: .interactive,
                targetAction: "connect_comparator_circuit",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: 8,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "比較器の動作確認",
                description: "作成した比較器の動作を確認しましょう。\n\n入力の組み合わせを変えて、出力がどのように変化するかを観察してください。\n\n実際の2ビット比較器は非常に複雑ですが、基本的な概念を理解できました。",
                type: .validation,
                targetAction: "test_comparator",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: "comparator_working"
                )
            ),

            // 2ビット比較器回路図
            TutorialStep(
                title: "2ビット比較器回路図",
                description: "完成した2ビット比較器回路の基本構成をご覧ください。\n\n• 4つの入力（A1, A0, B1, B0）を比較します\n• 3つの出力（A>B, A=B, A<B）を生成します\n• 実際の比較器はより多くのゲートを使用します\n\n下の回路図は簡略版ですが、基本概念を表しています。",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil,
                solutionCircuit: createComparatorCircuitDiagram()
            )
        ],
        prerequisites: ["基本的な論理ゲート入門", "XORゲートを学ぼう", "NOTゲートを学ぼう"],
        learningObjectives: [
            "複数ビットの比較概念を理解する",
            "複雑な論理回路の設計手法を学ぶ",
            "デジタル比較器の基本原理を習得する",
            "実用的な論理演算回路の構成を覚える"
        ]
    )
    
    // メモリセル（SRラッチ）チュートリアル（応用編）
    static let srLatchTutorial = Tutorial(
        title: "SRラッチ（メモリセル）を作ろう",
        description: "NORゲートを使って、デジタル情報を記憶できるSRラッチ回路を作成します",
        difficulty: .advanced,
        estimatedTime: 18,
        steps: [
            TutorialStep(
                title: "SRラッチとは？",
                description: "SRラッチ（Set-Reset Latch）は、1ビットの情報を記憶できる基本的なメモリ回路です。\n\n• S（Set）：出力を1にセット\n• R（Reset）：出力を0にリセット\n• Q：出力\n• Q̄：出力の反転\n\nコンピューターのメモリの基本構成要素です。",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil
            ),
            
            TutorialStep(
                title: "SRラッチの動作原理",
                description: "SRラッチの真理値表：\n\nS | R | Q | Q̄ | 動作\n0 | 0 | - | -  | 記憶保持\n0 | 1 | 0 | 1  | リセット\n1 | 0 | 1 | 0  | セット\n1 | 1 | X | X  | 禁止状態\n\n「記憶保持」が重要：入力が0,0の時、前の状態を保持します。",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil
            ),
            
            TutorialStep(
                title: "入力ノードを2つ配置",
                description: "SRラッチの制御用に入力ノードを2つ配置します：\n• S（Set）入力\n• R（Reset）入力",
                type: .interactive,
                targetAction: "place_sr_inputs",
                highlightElements: ["input_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["input", "input"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "NORゲートを2つ配置",
                description: "SRラッチはNORゲート2つで構成されます。\n\nNORゲートを2つ配置してください。これらのゲートの出力を相互に接続することで、記憶機能を実現します。",
                type: .interactive,
                targetAction: "place_two_nor_gates",
                highlightElements: ["nor_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["nor", "nor"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "出力ノードを2つ配置",
                description: "SRラッチの出力を表示するために出力ノードを2つ配置します：\n• Q（メイン出力）\n• Q̄（反転出力）",
                type: .interactive,
                targetAction: "place_sr_outputs",
                highlightElements: ["output_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["output", "output"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "基本接続の構築",
                description: "SRラッチの基本的な接続を行います：\n\n1. S入力を1つ目のNORゲートに接続\n2. R入力を2つ目のNORゲートに接続\n\nまずこの基本接続から始めましょう。",
                type: .interactive,
                targetAction: "connect_sr_basic",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: 2,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "クロスカップリング接続",
                description: "SRラッチの記憶機能の核心は「クロスカップリング」です。\n\n各NORゲートの出力を、もう一方のNORゲートの入力に接続してください。この相互接続により記憶機能が生まれます。",
                type: .interactive,
                targetAction: "connect_cross_coupling",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: 4,
                    expectedOutput: nil,
                    customValidation: "cross_coupling_connected"
                )
            ),
            
            TutorialStep(
                title: "出力への接続",
                description: "各NORゲートの出力を出力ノードに接続してください：\n• 1つ目のNORゲート → Q出力\n• 2つ目のNORゲート → Q̄出力",
                type: .interactive,
                targetAction: "connect_sr_outputs",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: 6,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "SRラッチの動作確認",
                description: "SRラッチの記憶機能を確認しましょう：\n\n1. S=1, R=0にして「セット」\n2. S=0, R=0にして「記憶保持」を確認\n3. S=0, R=1にして「リセット」\n4. S=0, R=0にして再び「記憶保持」を確認\n\n状態が保持されることを観察してください！",
                type: .validation,
                targetAction: "test_sr_latch",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: "sr_latch_working"
                )
            ),
            
            TutorialStep(
                title: "メモリセル完成！",
                description: "おめでとうございます！SRラッチ（メモリセル）を作成できました。\n\nこの回路は：\n• コンピューターメモリの基本単位\n• フリップフロップの基礎\n• CPUレジスタの構成要素\n• キャッシュメモリの基本構造\n\nとして使用されています。\n\nデジタル記憶装置の基本原理を理解できました！",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil
            ),

            // SRラッチ回路図
            TutorialStep(
                title: "SRラッチ回路図",
                description: "完成したSRラッチ回路の構成をご覧ください。\n\n• S（Set）とR（Reset）の2つの入力\n• Q（出力）とQ̄（反転出力）の2つの出力\n• NORゲート同士のフィードバック接続\n• 状態を記憶できる回路\n\n下の回路図を参考に、自分の回路と比較してみましょう。",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil,
                solutionCircuit: createSRLatchCircuitDiagram()
            )
        ],
        prerequisites: ["基本的な論理ゲート入門", "NORゲートを学ぼう"],
        learningObjectives: [
            "デジタルメモリの基本原理を理解する",
            "フィードバック回路の概念を学ぶ",
            "SRラッチの動作とメモリ機能を習得する",
            "実用的なメモリ回路の構成方法を覚える"
        ]
    )
    
    // 4入力ALU（超応用編）チュートリアル
    static let fourInputALUTutorial = Tutorial(
        title: "4入力ALU（算術論理演算装置）",
        description: "4つの入力を使った高度な算術論理演算装置を作成し、複数の演算を同時に処理します",
        difficulty: .advanced,
        estimatedTime: 30,
        steps: [
            TutorialStep(
                title: "ALUとは？",
                description: "ALU（Arithmetic Logic Unit）は、コンピューターのCPUの中核部分で、算術演算と論理演算を実行します。\n\n今回作成する4入力ALUは：\n• 4つの入力（A、B、C、D）\n• 複数の演算（AND、OR、XOR、加算）\n• 制御信号による演算選択\n• 複数の出力結果\n\n実際のプロセッサーの簡略版です！",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil
            ),
            
            TutorialStep(
                title: "4つの主入力を配置",
                description: "ALUの主要データとして4つの入力ノードを配置します：\n• 入力A（データ1）\n• 入力B（データ2）\n• 入力C（データ3）\n• 入力D（データ4）\n\nこれらが演算の対象となるデータです。",
                type: .interactive,
                targetAction: "place_four_main_inputs",
                highlightElements: ["input_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["input", "input", "input", "input"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "制御入力を追加",
                description: "ALUの演算を制御するための制御信号を2つ追加します：\n• 制御1（演算選択）\n• 制御2（演算選択）\n\nこれらの組み合わせで異なる演算を実行できます。",
                type: .interactive,
                targetAction: "place_control_inputs",
                highlightElements: ["input_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["input", "input"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "4入力ANDゲートを配置",
                description: "4つのデータ入力すべてのAND演算を行うために、4入力ANDゲートを配置します。\n\nA AND B AND C AND D の演算を実行します。",
                type: .interactive,
                targetAction: "place_4input_and",
                highlightElements: ["and_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["and"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "4入力ORゲートを配置",
                description: "4つのデータ入力すべてのOR演算を行うために、4入力ORゲートを配置します。\n\nA OR B OR C OR D の演算を実行します。",
                type: .interactive,
                targetAction: "place_4input_or",
                highlightElements: ["or_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["or"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "4入力XORゲートを配置",
                description: "4つのデータ入力すべてのXOR演算を行うために、4入力XORゲートを配置します。\n\nA XOR B XOR C XOR D の演算（パリティ検出）を実行します。",
                type: .interactive,
                targetAction: "place_4input_xor",
                highlightElements: ["xor_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["xor"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "出力セレクター用ゲートを配置",
                description: "制御信号に基づいて適切な演算結果を選択するため、セレクター回路用のゲートを配置します。\n\nANDゲートとORゲートを追加で配置してください。",
                type: .interactive,
                targetAction: "place_selector_gates",
                highlightElements: ["and_button", "or_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["and", "or"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "出力ノードを配置",
                description: "ALUの演算結果を表示するために出力ノードを4つ配置します：\n• AND演算結果\n• OR演算結果\n• XOR演算結果\n• 選択された最終結果",
                type: .interactive,
                targetAction: "place_alu_outputs",
                highlightElements: ["output_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["output", "output", "output", "output"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "データ入力を演算ゲートに接続",
                description: "4つのデータ入力（A、B、C、D）を各演算ゲート（AND、OR、XOR）に接続します。\n\n各ゲートの4つの入力スロットすべてを使用してください。",
                type: .interactive,
                targetAction: "connect_data_to_gates",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: 12,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "制御回路の接続",
                description: "制御信号とセレクター回路を接続して、演算結果の選択機能を実装します。\n\n制御信号により適切な演算結果が選択されるようにしてください。",
                type: .interactive,
                targetAction: "connect_control_circuit",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: 18,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "出力への最終接続",
                description: "各演算ゲートの出力を対応する出力ノードに接続し、最終的なALU回路を完成させます。",
                type: .interactive,
                targetAction: "connect_final_outputs",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: 22,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "4入力ALUの動作確認",
                description: "完成した4入力ALUの動作を確認しましょう！\n\n以下のテストを実行してください：\n• 全入力ON：AND=ON, OR=ON, XOR=OFF（偶数個のON）\n• 1つだけON：AND=OFF, OR=ON, XOR=ON\n• 制御信号による出力選択の確認\n\n高度な論理演算装置が完成しました！",
                type: .validation,
                targetAction: "test_4input_alu",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: "alu_working"
                )
            )
        ],
        prerequisites: ["基本的な論理ゲート入門", "XORゲートを学ぼう", "半加算器を作ろう"],
        learningObjectives: [
            "複数入力を活用した高度な論理回路設計",
            "ALUの基本概念と構成の理解",
            "制御信号による演算選択の実装",
            "実用的なプロセッサー構成要素の学習"
        ]
    )
    
    // 8入力パリティチェッカー（超応用編）
    static let parityCheckerTutorial = Tutorial(
        title: "8入力パリティチェッカー",
        description: "8つの入力から偶数パリティと奇数パリティを同時に検出する高度なエラー検出回路",
        difficulty: .advanced,
        estimatedTime: 25,
        steps: [
            TutorialStep(
                title: "パリティチェックとは？",
                description: "パリティチェックは、データ伝送エラーを検出する重要な技術です。\n\n• 偶数パリティ：ONビットの個数が偶数\n• 奇数パリティ：ONビットの個数が奇数\n\n8入力パリティチェッカーは、8ビットのデータから同時に両方のパリティを検出します。実際の通信システムで使用される技術です！",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil
            ),
            
            TutorialStep(
                title: "8つのデータ入力を配置",
                description: "8ビットのデータを表現するために、8つの入力ノードを配置します。\n\nこれらは通信データやメモリデータの各ビットを表現します。",
                type: .interactive,
                targetAction: "place_eight_inputs",
                highlightElements: ["input_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["input", "input", "input", "input", "input", "input", "input", "input"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "第1段XORゲートを配置",
                description: "8入力のパリティ検出は段階的に行います。まず、4つの4入力XORゲートを配置して第1段の処理を行います。\n\n各XORゲートが2つの入力をまとめてXOR演算します。",
                type: .interactive,
                targetAction: "place_first_stage_xor",
                highlightElements: ["xor_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["xor", "xor"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "最終段XORゲートを配置",
                description: "第1段の結果をまとめる最終段のXORゲートを配置します。\n\nこのゲートが最終的なパリティ結果を出力します。",
                type: .interactive,
                targetAction: "place_final_xor",
                highlightElements: ["xor_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["xor"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "NOTゲートを配置",
                description: "奇数パリティを得るために、偶数パリティの結果を反転するNOTゲートを配置します。",
                type: .interactive,
                targetAction: "place_parity_not",
                highlightElements: ["not_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["not"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "出力ノードを配置",
                description: "パリティチェックの結果を表示するために出力ノードを2つ配置します：\n• 偶数パリティ結果\n• 奇数パリティ結果",
                type: .interactive,
                targetAction: "place_parity_outputs",
                highlightElements: ["output_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["output", "output"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "第1段の接続",
                description: "8つの入力を第1段のXORゲート2つに接続します：\n• 入力1-4を1つ目のXORゲートに\n• 入力5-8を2つ目のXORゲートに",
                type: .interactive,
                targetAction: "connect_first_stage",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: 8,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "最終段の接続",
                description: "第1段の2つのXORゲートの出力を最終段のXORゲートに接続し、さらにNOTゲートと出力ノードへの接続を完成させます。",
                type: .interactive,
                targetAction: "connect_final_stage",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: 12,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "パリティチェッカーの動作確認",
                description: "8入力パリティチェッカーの動作を確認しましょう！\n\n以下をテストしてください：\n• 偶数個のON（0,2,4,6,8個）→ 偶数パリティON\n• 奇数個のON（1,3,5,7個）→ 奇数パリティON\n• 通信エラー検出に使用される重要な回路です！",
                type: .validation,
                targetAction: "test_parity_checker",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: "parity_checker_working"
                )
            ),

            // パリティチェッカー回路図
            TutorialStep(
                title: "パリティチェッカー回路図",
                description: "完成したパリティチェッカー回路の基本構成をご覧ください（簡略版・3入力）。\n\n• XORゲートを連鎖的に接続\n• 入力の1の個数が奇数ならON\n• エラー検出に使用される回路\n\n実際の8入力版はより多くのゲートを使いますが、原理は同じです。\n\n下の回路図を参考にしてください。",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil,
                solutionCircuit: createParityCheckerCircuitDiagram()
            )
        ],
        prerequisites: ["XORゲートを学ぼう", "4入力ALU（算術論理演算装置）"],
        learningObjectives: [
            "エラー検出技術の基本原理の理解",
            "多段階論理回路設計の習得",
            "実用的なデータ検証システムの構成",
            "通信システムにおけるパリティの重要性"
        ]
    )
    
    // 完全な4ビット加算器（超応用編）
    static let fourBitAdderTutorial = Tutorial(
        title: "4ビット加算器",
        description: "半加算器と全加算器を組み合わせて、4ビット数値の完全な加算を行う回路を作成します",
        difficulty: .advanced,
        estimatedTime: 35,
        steps: [
            TutorialStep(
                title: "4ビット加算器とは？",
                description: "4ビット加算器は、2つの4ビット数値（A3A2A1A0 + B3B2B1B0）を加算し、5ビットの結果（C4S3S2S1S0）を出力する回路です。\n\n構成要素：\n• 1つの半加算器（最下位ビット用）\n• 3つの全加算器（上位ビット用）\n• 桁上がり伝播\n\nコンピューターの算術演算装置の基礎です！",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil
            ),
            
            TutorialStep(
                title: "8つの入力データを配置",
                description: "2つの4ビット数値を表現するために、8つの入力ノードを配置します：\n• A0, A1, A2, A3（数値A）\n• B0, B1, B2, B3（数値B）",
                type: .interactive,
                targetAction: "place_adder_inputs",
                highlightElements: ["input_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["input", "input", "input", "input", "input", "input", "input", "input"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "半加算器の構成（ビット0）",
                description: "最下位ビット（ビット0）用の半加算器を構成します。XORゲート（和用）とANDゲート（桁上がり用）を配置してください。",
                type: .interactive,
                targetAction: "place_half_adder_gates",
                highlightElements: ["xor_button", "and_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["xor", "and"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "全加算器の構成（ビット1-3）",
                description: "上位3ビット用の全加算器を構成します。各全加算器は2つのXORゲートと複数のANDゲート、ORゲートで構成されます。\n\n簡略化して、各ビット用にXOR、AND、ORゲートを配置してください。",
                type: .interactive,
                targetAction: "place_full_adder_gates",
                highlightElements: ["xor_button", "and_button", "or_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["xor", "xor", "xor", "and", "and", "and", "or", "or", "or"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "出力ノードの配置",
                description: "4ビット加算器の結果を表示するために、5つの出力ノードを配置します：\n• S0（ビット0の和）\n• S1（ビット1の和）\n• S2（ビット2の和）\n• S3（ビット3の和）\n• C4（最終桁上がり）",
                type: .interactive,
                targetAction: "place_adder_outputs",
                highlightElements: ["output_button"],
                validationCriteria: ValidationCriteria(
                    requiredNodes: ["output", "output", "output", "output", "output"],
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "半加算器の接続",
                description: "最下位ビット（A0, B0）を半加算器に接続し、和（S0）と桁上がり（C1）を生成します。",
                type: .interactive,
                targetAction: "connect_half_adder",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: 6,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "全加算器の段階的接続",
                description: "ビット1からビット3まで、各全加算器を段階的に接続します。各段階で：\n• 対応するA、Bビット\n• 前段からの桁上がり\n• 和の出力\n• 次段への桁上がり",
                type: .interactive,
                targetAction: "connect_full_adders",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: 24,
                    expectedOutput: nil,
                    customValidation: nil
                )
            ),
            
            TutorialStep(
                title: "4ビット加算器の動作確認",
                description: "完成した4ビット加算器をテストしましょう！\n\n以下の計算を確認してください：\n• 0001 + 0001 = 00010（1+1=2）\n• 0011 + 0101 = 01000（3+5=8）\n• 1111 + 0001 = 10000（15+1=16）\n\n実際のコンピューターと同じ計算が可能です！",
                type: .validation,
                targetAction: "test_4bit_adder",
                highlightElements: [],
                validationCriteria: ValidationCriteria(
                    requiredNodes: nil,
                    requiredConnections: nil,
                    expectedOutput: nil,
                    customValidation: "4bit_adder_working"
                )
            ),

            // 4ビット加算器回路図
            TutorialStep(
                title: "4ビット加算器回路図",
                description: "完成した4ビット加算器回路の基本構成をご覧ください（簡略版）。\n\n• 複数の半加算器を連結\n• 桁上がりを次のビットに伝播\n• 4ビットの加算を実行\n\n実際の4ビット加算器はより複雑ですが、基本原理は同じです。\n\n下の回路図を参考にしてください。",
                type: .explanation,
                targetAction: nil,
                highlightElements: [],
                validationCriteria: nil,
                solutionCircuit: createFourBitAdderCircuitDiagram()
            )
        ],
        prerequisites: ["半加算器を作ろう", "4入力ALU（算術論理演算装置）"],
        learningObjectives: [
            "多ビット演算回路の設計原理",
            "桁上がり伝播の理解と実装",
            "実用的な算術演算装置の構成",
            "コンピューターアーキテクチャの基礎"
        ]
    )
    
    // すべてのチュートリアルのリスト
    static let allTutorials = [
        // 基礎編
        basicLogicGatesTutorial,
        orGateTutorial,
        notGateTutorial,
        nandGateTutorial,
        norGateTutorial,
        xorGateTutorial,
        
        // 応用編
        halfAdderTutorial,
        comparatorTutorial,
        srLatchTutorial,
        
        // 超応用編
        fourInputALUTutorial,
        parityCheckerTutorial,
        fourBitAdderTutorial
    ]
}