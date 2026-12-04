# iOS Constraints

iOS/Safari behavior is a common source of silent PWA failures. Test on real devices.

## Installation and display

- No `beforeinstallprompt`; users install through Share > Add to Home Screen.
- `navigator.standalone` and `display-mode: standalone` media query detect installed mode.
- Use `apple-mobile-web-app-capable`, `apple-mobile-web-app-status-bar-style`, and `apple-touch-icon` as needed for supported targets.
- Provide clear manual install instructions in UI.

## Service worker and storage

- SW supported, but storage eviction is aggressive. Treat caches and IndexedDB as best-effort.
- Do not rely on large persistent offline datasets without user-visible recovery.
- Test after app restart, device reboot, and storage pressure where possible.

## Push and sync

- Web Push: installed Home Screen web app, iOS/iPadOS 16.4+; user grants permission. Behavior differs from Android/desktop; test on device.
- Background Sync / Periodic Background Sync: not supported. Implement foreground retry and online/resume replay.

## Navigation and UX

- External links can break standalone feel; handle carefully.
- Safe area insets: use `env(safe-area-inset-*)` for notches/home indicator.
- Keyboard, viewport, and 100vh behavior can differ; test forms and fixed elements.
- File upload/camera/media capture have platform quirks; test flows.

## Debugging

- Use Web Inspector with a connected macOS device for installed PWA debugging.
- Verify manifest/icon behavior, SW lifecycle, push permission, and storage clearing on actual iOS versions targeted.
