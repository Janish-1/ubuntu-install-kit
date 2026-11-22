
#!/usr/bin/env bash
set -Eeuo pipefail

# ==========================================
# Android Studio + Android SDK Setup
# Ubuntu / Bash / Snap
# ==========================================

SDK_DIR="$HOME/Android/Sdk"
PROFILE="$HOME/.bashrc"
REQUIRED_PACKAGES=(
    "platform-tools"
    "emulator"
    "cmdline-tools;latest"
)

echo "=========================================="
echo " Android Studio & SDK Setup"
echo "=========================================="

# 1. Install Android Studio if missing
if ! snap list android-studio >/dev/null 2>&1; then
    echo "Installing Android Studio..."
    sudo snap install android-studio --classic
else
    echo "Android Studio is already installed."
fi

# 2. Check SDK
if [[ ! -d "$SDK_DIR" ]]; then
    echo ""
    echo "Android SDK not found at: $SDK_DIR"
    echo "Open Android Studio and complete its first-time SDK setup."
    exit 1
fi

echo "Using SDK: $SDK_DIR"

# 3. Locate sdkmanager
SDKMANAGER="$SDK_DIR/cmdline-tools/latest/bin/sdkmanager"

if [[ ! -x "$SDKMANAGER" ]]; then
    echo ""
    echo "sdkmanager not found."
    echo "Install Android SDK Command-line Tools (latest)"
    echo "through Android Studio > SDK Manager."
    exit 1
fi

# 4. Install essential SDK components
echo ""
echo "Checking Android SDK components..."

"$SDKMANAGER" --sdk_root="$SDK_DIR" "${REQUIRED_PACKAGES[@]}"

# 5. Configure environment
echo ""
echo "Configuring Android SDK environment..."

CONFIG_BLOCK='# >>> Android SDK configuration >>> 
export ANDROID_HOME="$HOME/Android/Sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
# <<< Android SDK configuration <<<'

# Remove previous managed configuration before adding it again
if grep -qF '# >>> Android SDK configuration >>>' "$PROFILE" 2>/dev/null; then
    sed -i '/# >>> Android SDK configuration >>>/,/# <<< Android SDK configuration <<</d' "$PROFILE"
fi

printf '\n%s\n' "$CONFIG_BLOCK" >> "$PROFILE"

export ANDROID_HOME="$SDK_DIR"
export ANDROID_SDK_ROOT="$SDK_DIR"
export PATH="$SDK_DIR/platform-tools:$SDK_DIR/emulator:$SDK_DIR/cmdline-tools/latest/bin:$PATH"

# 6. Accept licenses
echo ""
echo "Checking Android SDK licenses..."
yes | "$SDKMANAGER" --sdk_root="$SDK_DIR" --licenses >/dev/null || true

# 7. Verify
echo ""
echo "=========================================="
echo " Verification"
echo "=========================================="

for tool in adb sdkmanager avdmanager emulator; do
    if command -v "$tool" >/dev/null 2>&1; then
        echo "OK: $tool -> $(command -v "$tool")"
    else
        echo "MISSING: $tool"
    fi
done

if command -v flutter >/dev/null 2>&1; then
    echo ""
    echo "Running Flutter doctor..."
    flutter doctor -v
fi

echo ""
echo "=========================================="
echo " Setup complete!"
echo "=========================================="
echo "Restart terminal or run: source ~/.bashrc"
