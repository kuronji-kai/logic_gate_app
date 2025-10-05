# 論理ゲートシミュレーター

SwiftUIを使用した論理ゲート回路シミュレーターアプリ。SOLID原則に基づいた設計で、教育用途に最適な対話型学習アプリケーションです。

## 📋 目次

- [概要](#概要)
- [主な機能](#主な機能)
- [アーキテクチャ](#アーキテクチャ)
- [ファイル構成](#ファイル構成)
- [技術スタック](#技術スタック)
- [セットアップ](#セットアップ)
- [開発ガイドライン](#開発ガイドライン)

## 概要

論理ゲート（AND、OR、NOT、NANDなど）を視覚的に配置・接続し、回路の動作を学習できるiOS/macOSアプリケーションです。チュートリアルモードとサンドボックスモードを提供し、初心者から上級者まで対応しています。

## 主な機能

### ✨ 基本機能
- **ドラッグ&ドロップ**: 論理ゲートノードの配置と移動
- **接続管理**: ノード間の論理接続の作成・削除
- **リアルタイム計算**: 入力変更時の即座の出力更新
- **真理値表**: 回路の動作を表形式で確認
- **保存/読み込み**: 作成した回路の永続化

### 📚 学習機能
- **チュートリアルモード**: ステップバイステップの学習ガイド
- **ヒントシステム**: 段階的なヒント提供
- **検証機能**: チュートリアル課題の自動チェック

### 🎨 ユーザー体験
- **モダンUI**: SwiftUIによる直感的なインターフェース
- **サンドボックスモード**: 自由な回路設計
- **ビジュアルフィードバック**: 接続状態の視覚的表示

## アーキテクチャ

### 設計原則

本プロジェクトは以下の設計原則に基づいています：

- **SOLID原則**: 保守性と拡張性を重視
- **MVVM**: SwiftUIとの自然な統合
- **プロトコル指向プログラミング**: 抽象化とテスタビリティ
- **依存性注入**: モジュール性の向上

### 主要な設計パターン

| パターン | 用途 | 実装例 |
|---------|------|--------|
| Repository | データ永続化の抽象化 | `PersistenceRepository` |
| Strategy | 論理計算の多様性 | `LogicGateStrategy` |
| Factory | オブジェクト生成 | `LogicGateFactory` |
| Observer | 状態監視 | SwiftUI `ObservableObject` |

## ファイル構成

```
logicgameapp1/
├── App.swift                          # アプリケーションエントリーポイント
│
├── Protocols/                         # 抽象化レイヤー（インターフェース定義）
│   ├── LogicCalculationEngine.swift  # 論理計算エンジンのプロトコル
│   ├── ConnectionManager.swift       # 接続管理のプロトコル
│   └── PersistenceRepository.swift   # データ永続化のプロトコル
│
├── ViewModels/                        # UI状態管理とビジネスロジック
│   ├── CircuitViewModel.swift        # 回路全体の状態管理
│   ├── UIInteractionViewModel.swift  # UI操作の管理
│   ├── PersistenceViewModel.swift    # データ永続化の管理
│   ├── SandboxViewModel.swift        # サンドボックスモード用ViewModel
│   └── LegacySandboxViewModel.swift  # レガシーサンドボックス（互換性用）
│
├── Services/                          # 具体的な処理実装
│   ├── DefaultLogicCalculationEngine.swift  # 論理計算の実装
│   ├── DefaultConnectionManager.swift       # 接続管理の実装
│   └── UserDefaultsSandboxRepository.swift  # UserDefaultsを使用した永続化
│
├── Models/                            # データ構造定義
│   ├── LogicGateNode.swift           # 論理ゲートノードモデル
│   ├── LogicGateType.swift           # ゲートタイプ定義（AND, OR, NOT等）
│   └── LogicGateConnection.swift     # ノード間接続モデル
│
├── Strategies/                        # Strategy パターン実装
│   └── LogicGateStrategy.swift       # 各ゲートタイプの計算ロジック
│
├── Factories/                         # Factory パターン実装
│   └── LogicGateFactory.swift        # ノード生成ファクトリー
│
├── Tutorial/                          # チュートリアル機能
│   ├── TutorialContent.swift         # チュートリアルコンテンツ定義
│   ├── TutorialStep.swift            # チュートリアルステップモデル
│   ├── TutorialValidator.swift       # 課題検証ロジック
│   ├── TutorialModeView.swift        # チュートリアルモードメインビュー
│   ├── TutorialListView.swift        # チュートリアル一覧
│   ├── TutorialContainerView.swift   # チュートリアルコンテナ
│   ├── TutorialSandboxView.swift     # チュートリアル用サンドボックス
│   ├── TutorialInstructionView.swift # 指示表示ビュー
│   └── TutorialOverlayView.swift     # オーバーレイUI
│
├── Views/                             # 未使用（将来の拡張用）
│   ├── Home/
│   └── Sandbox/
│
├── Extensions/                        # 拡張機能（現在は空）
│
├── HintSystem.swift                   # ヒント提供システム
├── HomeView.swift                     # ホーム画面
├── SandboxModeView.swift              # サンドボックスモードビュー
├── TruthTableView.swift               # 真理値表ビュー
├── NamedSaveView.swift                # 名前付き保存ビュー
├── ContentView 2.swift                # コンテンツビュー（レガシー）
│
├── Assets.xcassets/                   # アセットカタログ
│   ├── AppIcon.appiconset/
│   └── AccentColor.colorset/
│
└── CLAUDE.md                          # 開発ガイドライン
```

### 層別の責務

#### 🔷 Protocols層
- インターフェースの定義と抽象化
- 依存性逆転の原則（DIP）の実現
- テスト時のモック作成基盤

#### 🔷 ViewModels層
- UI状態の一元管理
- ビジネスロジックの調整
- プロトコルへの依存（具象実装への直接依存を回避）

#### 🔷 Services層
- プロトコルの具象実装
- 実際の処理ロジック
- 他サービスとの連携

#### 🔷 Models層
- データ構造の定義
- ビジネスドメインモデル

#### 🔷 View層（SwiftUI）
- UI コンポーネント
- ユーザーインタラクション
- ViewModelへのバインディング

## 技術スタック

### フレームワーク・言語
- **Swift 5.x**
- **SwiftUI**: UIフレームワーク
- **Combine**: リアクティブプログラミング

### 開発環境
- **Xcode**: 統合開発環境
- **iOS 15.0+**: 最小サポートバージョン

### アーキテクチャパターン
- MVVM (Model-View-ViewModel)
- Repository Pattern
- Strategy Pattern
- Factory Pattern
- Protocol-Oriented Programming

## セットアップ

### 必要条件
- macOS 12.0以上
- Xcode 13.0以上
- iOS 15.0以上 または macOS 12.0以上（実行環境）

### インストール手順

1. **リポジトリのクローン**
```bash
git clone <repository-url>
cd logicgameapp1
```

2. **Xcodeで開く**
```bash
open logicgameapp1.xcodeproj
```

3. **ビルド＆実行**
- Xcode で `Cmd + R` を押してビルド・実行
- シミュレーターまたは実機を選択

## 開発ガイドライン

詳細な開発ガイドラインは [CLAUDE.md](CLAUDE.md) を参照してください。

### SOLID原則の適用

| 原則 | 実装例 |
|-----|--------|
| **単一責任の原則 (SRP)** | ViewModelを機能別に分離（Circuit/UI/Persistence） |
| **開放閉鎖の原則 (OCP)** | プロトコルによる抽象化で新機能追加が容易 |
| **リスコフの置換原則 (LSP)** | プロトコル実装の契約遵守 |
| **インターフェース分離の原則 (ISP)** | 小さく専門化されたプロトコル |
| **依存性逆転の原則 (DIP)** | ViewModelsはプロトコルに依存 |

### コーディング規約

- **言語**: 日本語コメント
- **コメントスタイル**: `/** */` 形式
- **命名規約**:
  - Protocols: 動詞形 (`ConnectionManager`)
  - ViewModels: `〜ViewModel`
  - Services: `Default〜`
  - Factories: `〜Factory`

### 新機能追加の流れ

1. 必要に応じてプロトコル定義
2. サービス層で具象実装
3. ViewModelで状態管理
4. SwiftUIでUI実装
5. 日本語コメントを追加
6. テスト実装

## テスト

```bash
# ユニットテスト実行
xcodebuild test -scheme logicgameapp1 -destination 'platform=iOS Simulator,name=iPhone 14'
```

## ライセンス

（ライセンス情報を記載）

## 貢献

プルリクエストを歓迎します。大きな変更の場合は、まずissueを開いて変更内容を議論してください。

---

🤖 このプロジェクトはSOLID原則に基づいて設計されています。詳細は [CLAUDE.md](CLAUDE.md) をご確認ください。
