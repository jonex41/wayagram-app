#!/bin/bash

# Build iOS IPA for Production Release
# Using production configuration from run_prod.sh and ExportOptions.plist

echo "🍎 Building Wayagram iOS IPA for Production..."
echo "⚙️ Using production configuration..."
echo "🎯 Target: IPA file for App Store distribution"

# Get the directory where the script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Change to project root directory
cd "$PROJECT_ROOT"

echo "📁 Working from: $(pwd)"

# Check if we're on macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    echo "❌ Error: iOS builds can only be performed on macOS"
    exit 1
fi

# Check if Xcode is installed
if ! command -v xcodebuild &> /dev/null; then
    echo "❌ Error: Xcode is not installed or xcodebuild is not in PATH"
    exit 1
fi

# Verify ios directory exists
if [ ! -d "ios" ]; then
    echo "❌ Error: ios directory not found. Make sure you're running this from a Flutter project."
    exit 1
fi

# Clean previous builds
echo "🧹 Cleaning previous builds..."
flutter clean

# Get dependencies
echo "📦 Getting Flutter dependencies..."
flutter pub get

# Run build runner for code generation
echo "🔄 Running build runner for code generation..."
dart run build_runner build --delete-conflicting-outputs

# Clean iOS build
echo "🧹 Cleaning iOS build cache..."
cd ios && xcodebuild clean -workspace Runner.xcworkspace -scheme Runner && cd ..

# Ensure Xcode is logged into correct Apple ID
echo "🔐 Verifying code signing setup..."
echo "Please ensure you are logged into Xcode with the Apple ID associated with Team CZDZW4FYQP"

# Build IPA directly using Flutter
echo "🚀 Building IPA with production configuration..."
flutter build ipa \
  --release \
  --dart-define=ENVIRONMENT=production \
  --dart-define=API_BASE_URL=https://services.wayagram.ng/ \
  --dart-define=APP_NAME="Wayagram" \
  --dart-define=BUNDLE_ID=ng.wayagram \
  --dart-define=APP_WEB_URL=https://wayagram.ng \
  --dart-define=FIREBASE_ANDROID_APP_ID=1:276195200870:android:948a35f4f34ec7978b42a7 \
  --dart-define=FIREBASE_IOS_APP_ID=1:276195200870:ios:c5b085cee4bdadf88b42a7 \
  --export-options-plist=helpers/ExportOptions.plist

# Check if IPA build was successful
if [ $? -eq 0 ]; then
    echo "✅ IPA build completed successfully!"
    
    # Find the generated IPA file
    IPA_FILE=$(find "build/ios/ipa" -name "*.ipa" | head -n 1)
    
    if [ -f "$IPA_FILE" ]; then
        echo "📱 IPA location: $IPA_FILE"
        echo "🏷️  Configuration: Production"
        echo "👥 Team ID: CZDZW4FYQP"
        echo "🔏 Signing: Automatic"
        
        # Show file size
        SIZE=$(du -h "$IPA_FILE" | cut -f1)
        echo "📊 IPA size: $SIZE"
    else
        echo "⚠️  IPA file not found in build/ios/ipa directory"
    fi
else
    echo "❌ IPA build failed!"
    exit 1
fi

echo "🎉 Production iOS build process completed!"
echo ""
echo "📋 Next steps:"
echo "   • Upload to App Store Connect using Xcode or Transporter"
echo "   • Submit for TestFlight distribution"
echo "   • Submit for App Store review"