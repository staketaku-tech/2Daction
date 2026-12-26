# CLAUDE.md — 2D Action (Metroidvania) Development Guide

## 1. Project Overview
- **Goal**: Hollow Knight のような「操作のキレ」と「手触り」を最優先した 2D アクションゲーム（メトロイドヴァニア）の個人開発。
- **Tech Stack**: Flutter + Flame（将来的に `flame_tiled` でマップ構築）。
- **Target Platform**: Android 実機（**横画面固定・タッチ操作メイン**）。
- **Dev Preview Platform**: Flutter Web（GitHub Codespaces 上で 60fps の高速反復確認を行うため、キーボード操作にも完全対応させる）。

---

## 2. Hybrid Cloud-Build Environment Rules（厳守）
このリポジトリは **ローカル（Claude Code デスクトップアプリ + Flutter SDK 単体・Web専用） + GitHub Actions（Android APK ビルド専用）** のハイブリッド構成で運用する。
ローカル PC には Android Studio / Android SDK / Gradle / エミュレータを一切入れない方針のため、以下を厳守すること。

- **NEVER run Android builds locally**:
  - ローカル環境には Android SDK / Gradle が存在しない。`flutter build apk` や `flutter run -d android`、Android SDK のインストールを試みてはならない。
  - Android APK の生成は `.github/workflows/build-apk.yml`（GitHub Actions）に完全に任せる。
  - `flutter doctor` で Android toolchain が `X` になっていても想定通りなので無視してよい。
- **Mandatory Local Verification Loop**:
  - コードを編集したら、完了報告前に必ず以下を順に実行してエラー 0 を確認すること：
    1. `dart analyze`
    2. `flutter test`
- **Web Preview Command（手触り確認）**:
  - ローカルでの高速プレビューは `flutter run -d chrome`（または `flutter run -d edge` / `flutter run -d web-server --web-port 8080`）を使用する。
- **Android Orientation & Fullscreen**:
  - `main.dart` で Android 横画面固定（`landscapeLeft` / `landscapeRight`）および `SystemUiMode.immersiveSticky` を設定する（Web 実行時にクラッシュしないよう `kIsWeb` 等で安全に分岐すること）。

---

## 3. Target Directory Structure
初期プロトタイプから拡張性を保つため、以下の責務分離を守る。

```text
lib/
├── main.dart                     # アプリ起動・画面向き固定・GameWidget + Overlays
└── game/
    ├── action_game.dart          # FlameGame 本体（固定ステップ管理・カメラ・ワールド統括）
    ├── config/
    │   └── player_config.dart    # 移動・ジャンプ・壁蹴り・ダッシュ・斬撃の全物理定数（ハードコード禁止）
    ├── input/
    │   ├── input_state.dart      # プラットフォーム非依存の抽象入力状態（移動方向・押下/離上エッジ）
    │   └── keyboard_input.dart   # Web テスト用キーボード入力アダプタ
    ├── physics/
    │   ├── player_controller.dart # 純粋な Dart による移動・ジャンプ・壁・ダッシュ・斬撃の状態計算（テスト容易性最優先）
    │   └── collision_world.dart  # タイル/矩形衝突判定と壁・床・トゲの接触情報
    ├── entities/
    │   ├── player_component.dart # Flame の描画・アニメ・エフェクト表現（計算は PlayerController へ委譲）
    │   ├── slash_hitbox.dart     # 4方向斬りの判定・視覚弧・下斬りホッピング発火
    │   └── test_target.dart      # 下斬りホッピング・斬撃確認用のダミー敵/トゲ
    ├── world/
    │   └── test_room.dart        # 1部屋プロトタイプ用マップ（将来的に flame_tiled ローダーへ置換可能なインターフェース）
    └── ui/
        ├── touch_controls_overlay.dart  # 横画面タッチUI（左：方向入力、右：ジャンプ・斬り・ダッシュ）
        └── debug_tuning_overlay.dart    # 物理パラメータとデバッグ情報（FPS/状態/速度）のライブ表示・調整
test/
└── physics/
    └── player_controller_test.dart      # コヨーテタイム・先行入力・壁蹴り・下斬りホッピング等の単体テスト
```

---

## 4. Game Feel & Action Design Principles（手触りの鉄則）
「動く」だけでなく「触っていて気持ちいい」ことを最優先する。

### 4.1 物理とタイムステップ
- **決定論的な更新**: 60Hz / 120Hz 端末やフレーム落ちでジャンプ高度が変わらないよう、固定タイムステップ（例：`fixedDt = 1 / 120` 秒のアキュムレータ、または最大 `dt` クランプ + 固定サブステップ）を採用する。
- **定数の集中管理**: すべての速度・重力・猶予時間（ms）は `player_config.dart` に集約し、コンポーネント内にマジックナンバーを書かない。

### 4.2 移動・ジャンプ・壁・ダッシュのキレ
- **地上・空中移動**:
  - 加速・減速は極めて鋭く（慣性でヌルヌル滑らない）。切り返し時の応答を最優先。
  - 空中でも高い左右制御性を維持する。
- **ジャンプ（必須 4 要素）**:
  1. **可変ジャンプ高さ**: 上昇中にジャンプボタンを離した瞬間、上向き速度を係数（例：`0.45`）でカットする。
  2. **コヨーテタイム**: 足場から離れた直後（約 `90ms`）はジャンプ可能。
  3. **ジャンプバッファ（先行入力）**: 着地直前（約 `110ms`）に押されたジャンプを着地フレームで即発火。
  4. **頂点ハング & 終端速度**: 頂点付近（`|vy| < threshold`）で重力をわずかに軽減し、落下速度に上限を設ける。
- **壁ずり落ち & 壁蹴り**:
  - 空中で壁方向に押し続けている間、落下速度を一定以下に抑える（Wall Slide）。
  - 壁離れ直後の短い猶予時間（Wall Coyote Time 約 `90ms`）を設ける。
  - 壁蹴り直後は短時間（約 `100〜130ms`）だけ壁側への水平入力を弱め/ロックし、確実に反対方向へ蹴り出せるようにする。
- **ダッシュ**:
  - 発動中は重力を無効化し、鋭い水平初速で一定時間（約 `150ms`）駆け抜ける。
  - 空中ダッシュは基本 1 回まで（着地・壁接触・**下斬りホッピング成功**で回数リセット）。

### 4.3 4方向斬り & 下斬りホッピング（Pogo）
- 現在の方向入力に応じて **左 / 右 / 上 / 下** の 4 方向に即座に斬撃を発生させる（下斬りは空中時のみ）。
- **下斬りホッピング**:
  - 空中下斬りが敵またはトゲ（pogoable対象）にヒットしたら、そのフレームで下向き速度を打ち消し、確実な上向きホッピング速度を与える。
  - 同時に空中ダッシュ回数をリセットし、連続ホッピングでトゲ地帯を越えられる設計にする。
- **ヒット感（Juice）**:
  - 斬撃ヒット時に短い **ヒットストップ**（約 `35〜45ms`）、軽いカメラシェイク、視認性の高い斬撃アーク描画を入れる。

### 4.4 横画面タッチ操作（Android実機最適化）
- **入力の完全抽象化**: ゲームロジックは `InputState`（`moveX`, `aimY`, `jumpPressed`, `jumpHeld`, `attackPressed`, `dashPressed`）のみを参照し、タッチかキーボードかを一切意識しない。
- **Web デバッグ用キーバインド（標準）**:
  - 移動 / 4方向指定: `WASD` または 矢印キー
  - ジャンプ: `Space` または `Z` / `K`
  - 斬り: `J` または `X`
  - ダッシュ: `L` または `Shift` / `C`
- **タッチ操作の工夫**:
  - 左手エリア：左右移動＋上下斬り入力が誤爆しにくいバーチャルパッド（または明確なセクタ判定付きフローティングスティック）。特に**「空中での下斬り」がストレスなく出るよう**、下入力の角度幅・デッドゾーンを調整可能にする。
  - 右手エリア：親指の弧に沿った 3 ボタン配置（ジャンプ・斬り・ダッシュ）。見た目の円より当たり判定を少し広めに取る。
  - マルチタッチ同時押し（左移動＋下入力＋斬り＋ジャンプ）が確実に独立トラッキングできるよう、`PointerId` ベースで処理する。

---

## 5. Coding & Prototyping Guidelines
- **Greyboxing First**: 最初は外部画像アセットに頼らず、`Canvas` 図形（自機・向きインジケータ・斬撃アーク・壁/床/トゲの色分け）だけで手触りを完成させる。
- **Pure Dart Physics + Unit Tests**: コヨーテタイム、ジャンプバッファ、可変ジャンプ、壁蹴り、ダッシュ、下斬りホッピングは `test/physics/` に単体テストを書き、リファクタリングで手触りが壊れないようにする。
- **Incremental Commits**: 機能ごとに小さく実装し、各マイルストーンで `dart analyze` & `flutter test` を通す。
