#!/bin/bash

# Build Android App Bundle for Production Release
# Using production configuration from run_prod.sh

echo "🏗️  Building Wayagram Android App Bundle for Production..."
echo "⚙️  Using production configuration..."

# Clean previous builds
echo "🧹 Cleaning previous builds..."
flutter clean

# Get dependencies
echo "📦 Getting Flutter dependencies..."
flutter pub get

# Run build runner for code generation
echo "🔄 Running build runner for code generation..."
dart run build_runner build --delete-conflicting-outputs

# Build the Android App Bundle with production configuration
echo "🚀 Building Android App Bundle..."
flutter build appbundle \
  --release \
  --dart-define=ENVIRONMENT=production \
  --dart-define=API_BASE_URL=https://services.wayagram.ng/ \
  --dart-define=APP_NAME="Wayagram" \
  --dart-define=BUNDLE_ID=ng.wayagram \
  --dart-define=APP_WEB_URL=https://wayagram.ng \
  --dart-define=FIREBASE_ANDROID_APP_ID=1:276195200870:android:948a35f4f34ec7978b42a7 \
  --dart-define=FIREBASE_IOS_APP_ID=1:276195200870:ios:c5b085cee4bdadf88b42a7

# Check if build was successful
if [ $? -eq 0 ]; then
    echo "✅ App Bundle build completed successfully!"
    echo "📱 App Bundle location: build/app/outputs/bundle/release/app-release.aab"
    echo "🏷️  Configuration: Production"
    
    # Show file size
    if [ -f "build/app/outputs/bundle/release/app-release.aab" ]; then
        SIZE=$(du -h "build/app/outputs/bundle/release/app-release.aab" | cut -f1)
        echo "📊 Bundle size: $SIZE"
    fi
    
    # Check for mapping file (deobfuscation file)
    MAPPING_FILE="build/app/outputs/mapping/release/mapping.txt"
    if [ -f "$MAPPING_FILE" ]; then
        echo "🗺️  Deobfuscation file: $MAPPING_FILE"
        echo "📤 Remember to upload this mapping file to Google Play Console"
        echo "   App Bundle Explorer > Downloads > Upload deobfuscation file"
    else
        echo "⚠️  No deobfuscation file found (this is normal if obfuscation is disabled)"
    fi
else
    echo "❌ App Bundle build failed!"
    exit 1
fi

echo "🎉 Production build process completed!"