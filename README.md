<p align="center">
  <img src="icon.png" width="180" alt="Pulse Chords Logo">
</p>

<h1 align="center">Pulse Chords</h1>

<hr>

<p align="center">
  <strong>Your chords. Your tempo. Your mood.</strong>
</p>

A chord player for Android. Tap a glowing chord node and it sustains. No gestures, no sheet music: just chords, a tempo and a mood.

Built with Flutter. Sound comes from the SoLoud audio engine (`flutter_soloud`), which uses Android's native low-latency audio.

## ✨ Features

### 🚀 Launch Experience

- Animated launch intro: the chord chain draws itself, a spark runs through it and the nodes pulse in time.
- The interface is revealed through an expanding circle that opens from the lit node.
- One subtle haptic tap marks the arrival at the main interface (only when haptics are on).
- Fully immersive full-screen mode: the status bar stays hidden, including in Settings.

### 🎨 Liquid Glass UI

- Frosted glass panels over a dynamic background.
- Drifting glows and particles that speed up with the tempo.
- Background effects tint to match the chord being played.

### 🎹 Chord Player

- Eight connected chord discs in a red and black design.
- Tap a chord to play; tap again to stop.
- Sustained chord playback.

### 🎛️ Instruments & Play Styles

- **7 Instruments:** Synth, Piano, E-Guitar, Flute, Violin, Organ and Strings.
- **4 Play Styles:** Pad (sustain), Strum, Pulse (chord on every beat) and Arp (notes on the half beat).

### 🎼 Scale & Pitch

- Major and Minor scale selection.
- Natural minor scale: i, ii°, III, iv, v, VI, VII.
- Pitch shifting by semitones.
- Automatic chord name updates.
- Guitar capo readout.
- Custom chords: choose the root note and type for each of the eight chords.

### ⏱️ Tempo & Rhythm

- Tempo range: 40–240 BPM.
- 3/4 and 4/4 time signatures.
- Beat indicators.
- Optional metronome click.

### ⚙️ Settings

- Key and Major/Minor selection, or your own custom chord set.
- Attack and release controls.
- Tap-to-sustain or hold-to-play.
- Haptic feedback (on by default, and your choice is remembered between launches).
- 440 Hz speaker test tone.
- Credits and version number display.

## 📱 Screenshots

<p align="center">
  <img src="screenshots/home.jpg" width="45%" alt="Main Screen">
  <img src="screenshots/settings.jpg" width="45%" alt="Settings Screen">
</p>

## 📝 Version History

### Version 2.0.1

- Added custom chords: build your own set of eight chords in Settings by choosing the root note and chord type (Major, Minor, Dim, Aug, Sus2, Sus4, Dom 7, Maj 7, Min 7) for each one.
- With custom chords, the scale shown at the top is named after the first note of your set.
- Restored the app icon, which had gone missing from the previous build. Icons are now generated directly by the build.

### Version 1.2.1

- Redesigned the launch intro to open with a red light flare that blooms and swells, inspired by the reference animation.
- Intro now uses red accents only.
- Fixed the intro text, which was drawn in the wrong style with a stray yellow underline.

### Version 1.2.0

- Introduced an animated launch intro.
- Added immersive full-screen mode.
- Haptics are now enabled by default.
- Added subtle haptic feedback when transitioning from the launch intro to the main interface.

### Version 1.1.0

- Added Major and Minor scale selection in Settings.
- Minor scale uses the natural minor formula: i, ii°, III, iv, v, VI, VII.

### Version 1.0.3

- Added credits in Settings with the Pulse Chords logo.
- Added clickable GitHub links to the author and source code.

### Version 1.0.1

- Introduced liquid glass panels.
- Added a moving particle background.
- Added version number display in Settings.
- Builds now use a fixed signing key, allowing future versions to install over previous versions without uninstalling.

> **Important:** Updating from version 1.0.0 requires uninstalling the old app once. It was signed with a different key, so Android cannot update it in place.

## 🚧 Not Built Yet

- Guitar chord diagrams
- Progression player and presets
- Reverb
- High contrast mode

## 📲 Get the App (No Computer Needed)

The app is built in the cloud using GitHub Actions.

1. Open the **Actions** tab in this repository.
2. Open the latest green **Build Pulse Chords APK** run.
3. Open **Releases** on the repository front page.
4. Download `PulseChords-2.0.1.apk`.
5. Install it on your Android phone. Allow installs from this source if prompted.

A new build runs every time a file in this repository changes.

## 📁 Project Structure

| File | Description |
| --- | --- |
| `main.dart` | Main application source |
| `icon.png` | Pulse Chords app icon |
| `debug.keystore` | Signing key used for every build |
| `.github/workflows/build.yml` | GitHub Actions build workflow |
| `screenshots/` | Screenshots shown in this README |

## 🛠️ Build It Yourself

```bash
flutter create --platforms=android --org com.pulsechords --project-name pulse_chords pulse_chords
cp main.dart pulse_chords/lib/main.dart
cd pulse_chords
flutter pub add flutter_soloud url_launcher font_awesome_flutter shared_preferences
flutter run
```

The app icon, app name and full-screen display settings are applied by the GitHub Actions workflow, so a local `flutter run` will use Flutter's default icon and name.

### Requirements

- Flutter SDK
- Java 17 or 21
- Android SDK with NDK installed

---

<p align="center">
  Made with ❤️ and Flutter
</p>
