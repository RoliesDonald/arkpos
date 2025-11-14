#!/bin/bash

# Code Generation Script for ARKPOS Flutter App
# This script generates Dart code using build_runner

echo "🚀 Starting code generation..."

# Clean previous generated files
echo "🧹 Cleaning previous generated files..."
flutter pub run build_runner clean

# Generate code with build_runner
echo "🔧 Generating code..."
flutter pub run build_runner build --delete-conflicting-outputs

if [ $? -eq 0 ]; then
    echo "✅ Code generation completed successfully!"
else
    echo "❌ Code generation failed!"
    exit 1
fi

echo "📦 Running Flutter clean and get dependencies..."
flutter clean
flutter pub get

echo "🎉 Code generation and dependency setup complete!"