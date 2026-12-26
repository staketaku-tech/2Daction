# 2D Action (Flutter + Flame / Hybrid Cloud APK Build)

Hollow Knight のような操作のキレと手触りを重視した 2D アクションゲーム（メトロイドヴァニア）の Android 個人開発プロジェクト。  
ローカル PC には Android Studio / Gradle / エミュレータを入れず、**ローカル（Claude Code デスクトップアプリ + Flutter SDK 単体・Web プレビュー）** と **クラウド（GitHub Actions による Android APK 自動ビルド）** を組み合わせた軽量構成です。

## 開発フロー概要

1. **実装・高速手触り調整（ローカル）**
   - **Claude Code デスクトップアプリ** でこのフォルダを開いて実装・テスト（`dart analyze` / `flutter test`）。
   - 手触り確認はローカルブラウザ（Chrome / Edge）で 60fps Web プレビュー（ホットリスタート数秒）。
2. **Android APK ビルド（GitHub Actions）**
   - 区切りがついたら `git push`。
   - GitHub の **Actions** タブから `Build Android APK` を手動実行（または `v*` タグを push）。
   - 完了後、**Releases (`dev-latest`)** に添付された `2d-action-release.apk` を Android スマホのブラウザから 1 タップでダウンロード＆インストールして実機確認。

## よく使うコマンド（ローカル PowerShell）

```powershell
# 初回のみ：Flutter + Flame プロジェクト初期化
flutter create --platforms=android,web --org com.staketaku --project-name action_2d .
flutter pub add flame

# Web プレビュー起動（Chrome で 60fps テスト。ターミナルで R キーを押すと即リスタート）
flutter run -d chrome

# 静的解析 & ユニットテスト
dart analyze
flutter test
```

> 予備として `.devcontainer/`（GitHub Codespaces 用設定）も同梱しているため、別PC等からクラウドIDEで開くことも可能です。

## ドキュメント
- [CLAUDE.md](CLAUDE.md) — Claude Code 向けの開発規約・物理/手触り設計方針
- [docs/roadmap.md](docs/roadmap.md) — 1部屋プロトタイプまでの段階的ロードマップ
