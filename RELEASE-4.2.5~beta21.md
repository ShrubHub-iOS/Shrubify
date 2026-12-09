# Shrubify 4.2.5~beta21

- Automatic lyrics selection uses the first synchronized result in your source order. The default starts with lrc.red and LRCLIB. If only plain lyrics are available, the first matching source supplies them.
- lrc.red can try another matching recording when a TTML file is missing or unreadable. Invalid timestamps are skipped. LRCLIB falls back to plain lyrics when its synchronized field contains no readable timestamps.
- The custom player updates the time display as you scrub, exposes elapsed and total time to VoiceOver, and preserves the selected position when refreshing playback before a seek.
