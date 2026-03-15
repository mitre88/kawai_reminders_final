#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT_DIR="$ROOT_DIR"
PROJECT_FILE="$PROJECT_DIR/KawaiReminders.xcodeproj"
SCHEME="KawaiReminders"
BUNDLE_ID="com.alexmitre.kawaireminders"
DERIVED_DATA_PATH="$PROJECT_DIR/.derivedData-screenshots"
OUTPUT_DIR="$PROJECT_DIR/screenshots/generated"
TMP_DIR="$PROJECT_DIR/tmp"

require_command() {
    local command_name="$1"
    if ! command -v "$command_name" >/dev/null 2>&1; then
        echo "Missing required command: $command_name" >&2
        exit 1
    fi
}

ensure_runtime_available() {
    local runtime_id
    runtime_id="$(xcrun simctl list runtimes available | awk -F ' - ' '/^iOS / { print $NF; exit }')"

    if [[ -z "$runtime_id" ]]; then
        xcodebuild -runFirstLaunch >/dev/null
        runtime_id="$(xcrun simctl list runtimes available | awk -F ' - ' '/^iOS / { print $NF; exit }')"
    fi

    if [[ -z "$runtime_id" ]]; then
        echo "Unable to find an available iOS simulator runtime." >&2
        exit 1
    fi

    RUNTIME_ID="$runtime_id"
}

find_or_create_device() {
    local device_name="$1"
    local device_type="$2"
    local existing_udid

    existing_udid="$(xcrun simctl list devices available | grep -F "    $device_name (" | head -n 1 | sed -E 's/.*\(([A-F0-9-]+)\).*/\1/')"
    if [[ -n "$existing_udid" ]]; then
        echo "$existing_udid"
        return
    fi

    xcrun simctl create "$device_name" "$device_type" "$RUNTIME_ID"
}

boot_device() {
    local udid="$1"
    xcrun simctl boot "$udid" >/dev/null 2>&1 || true
    open -a Simulator --args -CurrentDeviceUDID "$udid" >/dev/null 2>&1 || true
}

wait_for_device_ready() {
    local udid="$1"
    local probe_path="$TMP_DIR/${udid}-probe.png"
    local state

    mkdir -p "$TMP_DIR"

    xcrun simctl bootstatus "$udid" -b >/dev/null

    for _ in {1..24}; do
        state="$(xcrun simctl list devices available | grep -F "($udid)" | sed -E 's/.*\) \(([^)]+)\)$/\1/' | head -n 1)"
        if [[ "$state" == "Shutdown" ]]; then
            xcrun simctl boot "$udid" >/dev/null 2>&1 || true
            open -a Simulator --args -CurrentDeviceUDID "$udid" >/dev/null 2>&1 || true
            xcrun simctl bootstatus "$udid" -b >/dev/null
        fi

        if xcrun simctl io "$udid" screenshot "$probe_path" >/dev/null 2>&1; then
            return 0
        fi

        sleep 5
    done

    echo "Device $udid did not become screenshot-ready in time." >&2
    return 1
}

launch_app() {
    local udid="$1"
    local initial_tab="$2"
    local settings_destination="${3:-}"

    xcrun simctl terminate "$udid" "$BUNDLE_ID" >/dev/null 2>&1 || true

    local launch_args=(
        UITestMode
        UITestSeedDemo
        UITestSkipLaunchScreen
        UITestTab "$initial_tab"
        -AppleLanguages "(en)"
        -AppleLocale en_US
    )

    if [[ -n "$settings_destination" ]]; then
        launch_args+=(
            UITestSettingsDestination "$settings_destination"
        )
    fi

    xcrun simctl launch "$udid" "$BUNDLE_ID" \
        "${launch_args[@]}" >/dev/null
}

capture_screen() {
    local udid="$1"
    local output_path="$2"
    local initial_tab="$3"
    local settings_destination="${4:-}"

    wait_for_device_ready "$udid"

    launch_app "$udid" "$initial_tab" "$settings_destination"
    sleep 4

    xcrun simctl io "$udid" screenshot "$output_path" >/dev/null
}

build_app() {
    local reference_udid="$1"

    xcodegen generate --spec "$PROJECT_DIR/project.yml" >/dev/null

    xcodebuild \
        -project "$PROJECT_FILE" \
        -scheme "$SCHEME" \
        -configuration Debug \
        -destination "platform=iOS Simulator,id=$reference_udid" \
        -derivedDataPath "$DERIVED_DATA_PATH" \
        build >/dev/null
}

install_app() {
    local udid="$1"
    local app_path="$DERIVED_DATA_PATH/Build/Products/Debug-iphonesimulator/KawaiReminders.app"

    if [[ ! -d "$app_path" ]]; then
        echo "Built app not found at $app_path" >&2
        exit 1
    fi

    xcrun simctl uninstall "$udid" "$BUNDLE_ID" >/dev/null 2>&1 || true
    xcrun simctl install "$udid" "$app_path" >/dev/null
}

configure_status_bar() {
    local udid="$1"

    xcrun simctl status_bar "$udid" override \
        --time 9:41 \
        --batteryState charged \
        --batteryLevel 100 \
        --wifiMode active \
        --wifiBars 3 \
        --cellularMode active \
        --cellularBars 4 >/dev/null 2>&1 || true
}

capture_set() {
    local udid="$1"
    local prefix="$2"

    configure_status_bar "$udid"
    capture_screen "$udid" "$OUTPUT_DIR/${prefix}_01_home.png" "home"
    capture_screen "$udid" "$OUTPUT_DIR/${prefix}_02_calendar.png" "calendar"
    capture_screen "$udid" "$OUTPUT_DIR/${prefix}_03_chat.png" "chat"
    capture_screen "$udid" "$OUTPUT_DIR/${prefix}_04_settings.png" "settings"
    capture_screen "$udid" "$OUTPUT_DIR/${prefix}_05_notifications.png" "settings" "notifications"
    capture_screen "$udid" "$OUTPUT_DIR/${prefix}_06_apple_intelligence.png" "settings" "apple-intelligence"
    capture_screen "$udid" "$OUTPUT_DIR/${prefix}_07_theme.png" "settings" "theme"
}

require_command xcodebuild
require_command xcodegen
require_command xcrun

mkdir -p "$OUTPUT_DIR"
ensure_runtime_available

IPHONE_UDID="$(find_or_create_device "Codex Store iPhone 11 Pro Max" "com.apple.CoreSimulator.SimDeviceType.iPhone-11-Pro-Max")"
IPAD_UDID="$(find_or_create_device "Codex Store iPad Pro 13" "com.apple.CoreSimulator.SimDeviceType.iPad-Pro-13-inch-M4-8GB")"

boot_device "$IPHONE_UDID"
wait_for_device_ready "$IPHONE_UDID"
boot_device "$IPAD_UDID"
wait_for_device_ready "$IPAD_UDID"
build_app "$IPHONE_UDID"
install_app "$IPHONE_UDID"
install_app "$IPAD_UDID"
capture_set "$IPHONE_UDID" "iphone-6_5"
capture_set "$IPAD_UDID" "ipad-13"

echo "Screenshots saved to $OUTPUT_DIR"
