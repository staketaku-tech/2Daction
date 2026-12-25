# 2D Action (Flutter + Flame / Cloud-First)

Hollow Knight のような操作のキレと手触りを重視した 2D アクションゲーム（メトロイドヴァニア）の Android 個人開発プロジェクト。  
ローカル PC に Android Studio や Flutter SDK を入れず、**GitHub Codespaces + GitHub Actions** で開発〜APK ビルドまで完結させる構成です。

## 開発フロー概要

1. **開発・AI 実装（GitHub Codespaces）**
   - ブラウザで Codespaces を開き、ターミナルで `claude`（Claude Code）を使って実装。
   - 日々の動作確認と手触り調整は Flutter Web（60fps・キーボード操作対応）で高速に回す。
2. **Android APK ビルド（GitHub Actions）**
   - GitHub の **Actions** タブから `Build Android APK` を手動実行（または `v*` タグを push）。
   - 完了後、**Releases (`dev-latest`)** に添付された `.apk` をスマホのブラウザから直接ダウンロードして実機テスト。

## Codespaces 内のよく使うコマンド

```bash
# 初回のみ：Flutter + Flame プロジェクト初期化
flutter create --platforms=android,web --org com.example.action2d .
flutter pub add flame

# Claude Code 起動
claude

# Web プレビュー起動（起動後、Ports タブの 8080 をブラウザで開く）
flutter run -d web-server --web-port 8080 --web-hostname 0.0.0.0

# 静的解析 & テスト（編集後に必ず実行）
dart analyze && flutter test
```

## ドキュメント
- [CLAUDE.md](CLAUDE.md) — Claude Code 向けの開発規約・物理/手触り設計方針
- [docs/roadmap.md](docs/roadmap.md) — 1部屋プロトタイプまでの段階的ロードマップ
