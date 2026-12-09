#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
TEST_BUILD=$(mktemp -d)
trap 'rm -rf "$TEST_BUILD"' EXIT
xcrun clang -fobjc-arc -c Sources/EeveeSpotifyC/KaraokeSeek.m -o "$TEST_BUILD/playback.o"
xcrun clang -fobjc-arc -c Tests/PlaybackBridge/Fixture.m -o "$TEST_BUILD/fixture.o"
swiftc -module-cache-path "$TEST_BUILD/module-cache" Sources/EeveeSpotify/Shrubify3/ShrubifyBetaSupport.swift \
  Sources/EeveeSpotify/Lyrics/Models/Settings/KaraokeOptions.swift \
  Sources/EeveeSpotify/Lyrics/Models/KaraokeLyricsStore.swift \
  Sources/EeveeSpotify/Lyrics/Models/Settings/LyricsSource.swift \
  Sources/EeveeSpotify/Lyrics/Models/Settings/LyricsSourceOrder.swift \
  Sources/EeveeSpotify/Lyrics/Models/Settings/LyricsFallbacks.swift \
  Sources/EeveeSpotify/Lyrics/Models/Settings/LyricsFallbackChain.swift \
  Sources/EeveeSpotify/Karaoke/KaraokePlaybackTracker.swift \
  Sources/EeveeSpotify/Shared/Models/Extensions/Locale+Extension.swift \
  Sources/EeveeSpotify/Premium/Helpers/FullResetHelper.swift \
  Sources/EeveeSpotify/Shared/Models/SafeTrackMetadata.swift \
  Sources/EeveeSpotify/Shared/Models/LaunchRecoveryPolicy.swift \
  Tests/V4Beta/main.swift -import-objc-header Tests/PlaybackBridge/PlaybackBridge.h \
  "$TEST_BUILD/playback.o" "$TEST_BUILD/fixture.o" -o "$TEST_BUILD/v4-beta-tests"
"$TEST_BUILD/v4-beta-tests"
