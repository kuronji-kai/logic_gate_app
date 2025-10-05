# 論理ゲートアプリ開発ガイドライン

## プロジェクト概要
SwiftUIを使用した論理ゲート回路シミュレーターアプリです。SOLID原則に基づいた設計で、保守性と拡張性を重視しています。

## アーキテクチャ設計

### 採用している設計原則
- **SOLID原則**: 全体的な設計指針
- **MVVM**: SwiftUIとの連携
- **依存性注入**: テスタビリティとモジュール性
- **プロトコル指向プログラミング**: Swiftの特性を活用

### 主要な設計パターン
1. **Repository パターン**: データ永続化の抽象化
2. **Strategy パターン**: 論理ゲートの計算ロジック
3. **Factory パターン**: オブジェクト生成の責務分離
4. **Observer パターン**: SwiftUIのObservableObject

## ファイル構成と責務

### ディレクトリ構造
```
logicgameapp1/
├── Models/                  # データ構造定義
│   ├── LogicGateNode.swift
│   ├── LogicGateType.swift
│   └── LogicGateConnection.swift
│
├── ViewModels/              # UI状態管理とビジネスロジック
│   ├── CircuitViewModel.swift
│   ├── UIInteractionViewModel.swift
│   ├── PersistenceViewModel.swift
│   └── SandboxViewModel.swift
│
├── Services/                # ビジネスロジック層
│   ├── Protocols/          # プロトコル定義（抽象化レイヤー）
│   │   ├── LogicCalculationEngine.swift
│   │   ├── ConnectionManager.swift
│   │   └── PersistenceRepository.swift
│   ├── Strategies/         # Strategy パターン実装
│   │   └── LogicGateStrategy.swift
│   ├── Factories/          # Factory パターン実装
│   │   └── LogicGateFactory.swift
│   ├── DefaultLogicCalculationEngine.swift
│   ├── DefaultConnectionManager.swift
│   └── UserDefaultsSandboxRepository.swift
│
└── Views/                   # 機能別UI層
    ├── Home/               # ホーム画面
    ├── Sandbox/            # サンドボックス機能
    └── Tutorial/           # チュートリアル機能
```

### 各層の責務

#### Models層
- データ構造の定義
- ビジネスドメインモデル
- 不変性を重視した設計

#### ViewModels層
- UI状態の管理
- ビジネスロジックの調整
- Protocolsへの依存（具象実装への直接依存を避ける）
- 単一責任の原則を厳守（Circuit/UI/Persistenceで分離）

#### Services層
- **Protocols/**: インターフェースの定義、依存性逆転の実現
- **Strategies/**: 論理ゲート計算のアルゴリズム実装
- **Factories/**: オブジェクト生成の責務分離
- **その他**: プロトコルの具象実装、実際の処理ロジック

#### Views層
- 機能別に整理されたSwiftUI コンポーネント
- ViewModelへのバインディング
- ユーザーインタラクションの処理

## SOLID原則の適用

### 単一責任の原則 (SRP)
- **CircuitViewModel**: 回路の状態管理のみ
- **UIInteractionViewModel**: UI操作の管理のみ
- **PersistenceViewModel**: データ永続化のみ

### 開放閉鎖の原則 (OCP)
- プロトコルによる抽象化で新機能追加時に既存コード修正を最小化
- Strategy パターンで新しい論理ゲート追加が容易

### リスコフの置換原則 (LSP)
- プロトコル実装は基底の契約を守る
- テスト時にモック実装で置換可能

### インターフェース分離の原則 (ISP)
- 小さく専門化されたプロトコル
- クライアントは必要な機能のみに依存

### 依存性逆転の原則 (DIP)
- ViewModelsは具象クラスではなくプロトコルに依存
- 依存性注入によるテスタビリティ向上

## コーディング規約

### コメント規約
- **言語**: 日本語
- **スタイル**: `/** */` for classes and functions
- **必須対象**:
  - 全ての public メソッド
  - 全ての protocol 定義
  - 全ての class/struct 定義
  - 複雑なロジック部分

### コメント内容
- メソッドの目的と責務
- パラメータの説明（`- Parameter name: 説明`）
- 戻り値の説明（`- Returns: 説明`）
- 使用される設計パターンの説明
- SOLID原則との関連性

### 命名規約
- **Protocols**: 動詞形で責務を表現（例: `ConnectionManager`, `LogicCalculationEngine`）
- **ViewModels**: `〜ViewModel` で統一
- **Services**: `Default〜` で具象実装を表現
- **Factories**: `〜Factory` で生成責務を表現

### 依存性管理
- **注入**: `init` での依存性注入を優先
- **抽象化**: 具象クラスではなくプロトコルに依存
- **循環参照**: 適切に `weak` 参照を使用

## 開発ワークフロー

### ブランチ戦略
- `feature/機能名` または `refactor/対象` でブランチ作成
- 機能完了後に main ブランチにマージ

### コミットメッセージ
- 日本語で機能と理由を明確に記述
- 以下の形式を推奨:
  ```
  機能: 何を実装したか
  
  なぜその実装が必要だったかの詳細説明
  SOLID原則との関連があれば記述
  
  🤖 Generated with [Claude Code](https://claude.ai/code)
  Co-Authored-By: Claude <noreply@anthropic.com>
  ```

### テスト方針
- 依存性注入によりモックを使用したユニットテスト
- プロトコルベースでテスタブルな設計
- 各ViewModelの単体テスト実装

### リファクタリング指針
- SOLID原則違反を見つけた場合は積極的にリファクタリング
- 既存機能を壊さずに段階的に改善
- テストで品質を保証しながら実施

## 新機能追加時のガイドライン

### 新しいViewModelの追加
1. 責務を明確に定義（単一責任の原則）
2. 必要なプロトコルに依存
3. 依存性注入でテスタブルに
4. 適切なコメントを追加

### 新しいServiceの追加
1. 対応するプロトコルを先に定義
2. `Default〜` の命名規約に従う
3. 他のサービスとの責務境界を明確に
4. エラーハンドリングを適切に実装

### 新しいProtocolの追加
1. 単一の責務に特化
2. 小さく使いやすいインターフェース
3. 将来の拡張を考慮した設計
4. 詳細なドキュメントコメント

## 設定情報

### 言語設定
- コミュニケーション: 日本語
- コミットメッセージ: 日本語  
- コードコメント: 日本語
- 技術説明: 日本語

### ツール設定
- Git操作の自動化
- Xcodebuildでのビルド確認
- リンターとタイプチェッカーの実行

## 注意事項

- 循環参照を避けるため `weak` 参照を適切に使用
- UI更新は必ずメインスレッドで実行
- エラーハンドリングを怠らない
- パフォーマンスを考慮した実装
- セキュリティ（機密情報のログ出力禁止）

このガイドラインに従って開発を進めることで、保守性が高く拡張しやすいコードベースを維持できます。