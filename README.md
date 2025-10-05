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

AND、OR、NOTなどの論理ゲートを画面上で自由に配置・接続して、電子回路の仕組みを楽しく学べるアプリです。初心者向けのチュートリアルと自由に遊べるサンドボックスの2つのモードがあります。

## 主な機能

### ✨ 基本機能
- **ドラッグ&ドロップ**: 論理ゲートを指で動かして好きな場所に配置
- **接続**: ゲート同士を線でつないで回路を作成
- **リアルタイム計算**: スイッチを切り替えると瞬時に結果が表示
- **真理値表**: 回路の動きを表で確認
- **保存/読み込み**: 作った回路を保存して後で再利用

### 📚 学習機能
- **チュートリアルモード**: 一歩ずつ丁寧に教えてくれるガイド付き学習
- **ヒントシステム**: 困ったときに段階的にヒントを表示
- **自動チェック**: 課題が正しくできているか自動で確認

### 🎨 使いやすさ
- **シンプルなUI**: 見やすく操作しやすい画面デザイン
- **サンドボックスモード**: 自由に回路を組んで実験できる
- **視覚的フィードバック**: 接続や動作状態が色や線で分かりやすく表示

## アーキテクチャ

### 設計原則

このアプリは以下の考え方で作られています：

- **SOLID原則**: 後から機能を追加したり修正したりしやすい設計
- **MVVM**: SwiftUIに適した画面とロジックの分離
- **プロトコル指向**: 部品を組み替えやすくする抽象化
- **依存性注入**: テストしやすく、変更に強い構造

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
├── Models/                            # データ構造定義
│   ├── LogicGateNode.swift           # 論理ゲートノードモデル
│   ├── LogicGateType.swift           # ゲートタイプ定義（AND, OR, NOT等）
│   └── LogicGateConnection.swift     # ノード間接続モデル
│
├── ViewModels/                        # UI状態管理とビジネスロジック
│   ├── CircuitViewModel.swift        # 回路全体の状態管理
│   ├── UIInteractionViewModel.swift  # UI操作の管理
│   ├── PersistenceViewModel.swift    # データ永続化の管理
│   └── SandboxViewModel.swift        # サンドボックスモード用ViewModel
│
├── Services/                          # ビジネスロジック層
│   ├── Protocols/                    # インターフェース定義
│   │   ├── LogicCalculationEngine.swift  # 論理計算エンジンのプロトコル
│   │   ├── ConnectionManager.swift       # 接続管理のプロトコル
│   │   └── PersistenceRepository.swift   # データ永続化のプロトコル
│   │
│   ├── Strategies/                   # Strategy パターン実装
│   │   └── LogicGateStrategy.swift  # 各ゲートタイプの計算ロジック
│   │
│   ├── Factories/                    # Factory パターン実装
│   │   └── LogicGateFactory.swift   # ノード生成ファクトリー
│   │
│   ├── DefaultLogicCalculationEngine.swift  # 論理計算の実装
│   ├── DefaultConnectionManager.swift       # 接続管理の実装
│   └── UserDefaultsSandboxRepository.swift  # UserDefaultsを使用した永続化
│
└── Views/                             # UI層（機能別）
    ├── Home/                         # ホーム画面
    │   ├── ContentView.swift        # メインコンテンツビュー
    │   └── HomeView.swift           # ホーム画面
    │
    ├── Sandbox/                      # サンドボックス機能
    │   ├── SandboxModeView.swift    # サンドボックスモードビュー
    │   ├── TruthTableView.swift     # 真理値表ビュー
    │   └── NamedSaveView.swift      # 名前付き保存ビュー
    │
    └── Tutorial/                     # チュートリアル機能
        ├── TutorialContent.swift         # チュートリアルコンテンツ定義
        ├── TutorialStep.swift            # チュートリアルステップモデル
        ├── TutorialValidator.swift       # 課題検証ロジック
        ├── TutorialModeView.swift        # チュートリアルモードメインビュー
        ├── TutorialListView.swift        # チュートリアル一覧
        ├── TutorialContainerView.swift   # チュートリアルコンテナ
        ├── TutorialSandboxView.swift     # チュートリアル用サンドボックス
        ├── TutorialInstructionView.swift # 指示表示ビュー
        ├── TutorialOverlayView.swift     # オーバーレイUI
        └── HintSystem.swift              # ヒント提供システム

その他:
├── Assets.xcassets/                   # アセットカタログ
├── .gitignore                         # Git管理除外設定
└── CLAUDE.md                          # 開発ガイドライン
```

### 各フォルダの役割

#### 🔷 Models（モデル）
- データの形を定義
- 論理ゲートや接続などの情報を保持

#### 🔷 ViewModels（ビューモデル）
- 画面の状態を管理
- 画面とロジックをつなぐ橋渡し
- 具体的な実装ではなく「約束事」（プロトコル）に依存

#### 🔷 Services（サービス）
ビジネスロジックをまとめた層。以下のサブフォルダを含む：
- **Protocols/**: 機能の「約束事」を定義（テストで偽物に置き換え可能）
- **Strategies/**: 論理ゲート計算の実装（Strategy パターン）
- **Factories/**: オブジェクト生成の責務を分離（Factory パターン）
- **その他**: プロトコルの具体的な実装

#### 🔷 Views（ビュー）
機能別に整理されたUI層：
- **Home/**: ホーム画面
- **Sandbox/**: サンドボックスモード（自由な回路設計）
- **Tutorial/**: チュートリアルモード（学習機能）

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

| 原則 | 分かりやすく言うと |
|-----|--------|
| **単一責任の原則 (SRP)** | 1つのファイルは1つの仕事だけをする（回路管理・UI操作・保存をそれぞれ分離） |
| **開放閉鎖の原則 (OCP)** | 新機能を追加する時、既存のコードを変更せずに済むようにする |
| **リスコフの置換原則 (LSP)** | 部品を入れ替えても正しく動くようにする |
| **インターフェース分離の原則 (ISP)** | 必要な機能だけを使えるように小さく分ける |
| **依存性逆転の原則 (DIP)** | 具体的な実装ではなく「約束事」に依存する |

### コーディング規約

- **言語**: 日本語コメント
- **コメントスタイル**: `/** */` 形式
- **命名規約**:
  - Protocols: 動詞形 (`ConnectionManager`)
  - ViewModels: `〜ViewModel`
  - Services: `Default〜`
  - Factories: `〜Factory`

### 新機能を追加する手順

1. 必要なら「約束事」（プロトコル）を決める
2. Servicesフォルダで実際の処理を作る
3. ViewModelsで画面の状態管理を作る
4. SwiftUIで画面を作る
5. 日本語でコメントを書く
6. テストを書く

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
