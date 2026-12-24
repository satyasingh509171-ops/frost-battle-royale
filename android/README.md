# Frost Battle Royale 3D — Android wrapper

This Android app opens the published web game in a fullscreen landscape WebView.

## Build
The GitHub Actions workflow builds a debug APK on every change to this folder and can also be started manually from Actions → Build Android APK → Run workflow.

Download the `frost-battle-royale-debug-apk` artifact from the completed workflow run.

## Notes
- Internet access is required because the game and its Three.js module are served from GitHub Pages/CDN.
- This is a debug APK for testing, not a Play Store-signed release.
- The app uses the existing web game URL; changes published to the website appear in the app too.
