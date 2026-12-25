#!/usr/bin/env bash
set -euo pipefail

echo "==> Installing system dependencies for Flutter Web..."
sudo apt-get update -qq
sudo apt-get install -y -qq curl git unzip xz-utils zip libglu1-mesa

FLUTTER_DIR="$HOME/flutter"
if [ ! -d "$FLUTTER_DIR" ]; then
  echo "==> Cloning Flutter SDK (stable)..."
  git clone https://github.com/flutter/flutter.git -b stable --depth 1 "$FLUTTER_DIR"
else
  echo "==> Flutter SDK already exists at $FLUTTER_DIR"
fi

export PATH="$FLUTTER_DIR/bin:$HOME/.pub-cache/bin:$PATH"

if ! grep -q 'flutter/bin' "$HOME/.bashrc"; then
  echo 'export PATH="$HOME/flutter/bin:$HOME/.pub-cache/bin:$PATH"' >> "$HOME/.bashrc"
fi

echo "==> Configuring Flutter (Web-only in Codespaces; Android APK builds run on GitHub Actions)..."
flutter config --no-analytics
flutter config --enable-web
flutter config --no-enable-linux-desktop --no-enable-macos-desktop --no-enable-windows-desktop
flutter precache --web

echo "==> Installing Claude Code CLI..."
npm install -g @anthropic-ai/claude-code

if [ -f "pubspec.yaml" ]; then
  echo "==> Fetching Dart/Flutter packages..."
  flutter pub get
fi

echo "==> Setup complete!"
flutter --version
claude --version || true
