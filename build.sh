#!/bin/bash
# Pomodoro 番茄钟 - 编译脚本
set -e

SDK=$(xcrun --sdk macosx --show-sdk-path)
OUT="build/Pomodoro.app/Contents/MacOS/pomodoro"

echo "Building..."
swiftc -o "$OUT" Pomodoro/*.swift \
  -sdk "$SDK" \
  -framework SwiftUI \
  -framework AppKit \
  -framework Combine \
  -framework UserNotifications

echo "Done! Run with: open build/Pomodoro.app"
