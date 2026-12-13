#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# ZOLANA_CONSUMER_DIR builds the consumer at a fixed path, deleted first and
# kept afterwards. CI uses it because a compiler cache keys Rust outputs on the
# build paths, and to check the built native library.
if [[ -n "${ZOLANA_CONSUMER_DIR:-}" ]]; then
  temporary="$ZOLANA_CONSUMER_DIR"
  rm -rf "$temporary"
  mkdir -p "$temporary"
else
  temporary="$(mktemp -d "${TMPDIR:-/tmp}/zolana-mobile-consumer.XXXXXX")"
  trap 'rm -rf "$temporary"' EXIT
fi
package="$temporary/package"
consumer="$temporary/consumer"
mkdir -p "$package"

tar -C "$repo_root/packages/spr_mobile" \
  --exclude=target --exclude=build --exclude=.dart_tool \
  -czf "$temporary/spr_mobile.tar.gz" \
  pubspec.yaml README.md CHANGELOG.md LICENSE lib hook android rust native cargokit
tar -xzf "$temporary/spr_mobile.tar.gz" -C "$package"
cargo metadata --manifest-path "$package/rust/Cargo.toml" --format-version 1 > "$temporary/metadata.json"

flutter create --platforms=android,ios --project-name=zolana_consumer "$consumer"
cat > "$consumer/pubspec.yaml" <<'YAML'
name: zolana_consumer
publish_to: none
environment:
  sdk: ^3.13.0
dependencies:
  flutter:
    sdk: flutter
  spr_mobile:
    path: ../package
dev_dependencies:
  flutter_test:
    sdk: flutter
  integration_test:
    sdk: flutter
YAML
mkdir -p "$consumer/integration_test"
cp "$repo_root/scripts/consumer_fixture/consumer_test.dart" "$consumer/integration_test/"
cd "$consumer"
flutter pub get
flutter analyze integration_test
printf 'Consumer package built from %s\n' "$temporary/spr_mobile.tar.gz"
case "${1:-android}" in
  android) flutter build apk --release ;;
  ios) flutter build ios --simulator ;;
  device)
    : "${ZOLANA_TEST_DEVICE:?Set ZOLANA_TEST_DEVICE to an Android emulator or iOS simulator ID}"
    flutter test integration_test/consumer_test.dart -d "$ZOLANA_TEST_DEVICE" ;;
  *) echo 'usage: test-consumer.sh [android|ios|device]' >&2; exit 2 ;;
esac
