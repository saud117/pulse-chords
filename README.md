<p align="center">
  <img src="icon.png" width="180" alt="Pulse Chords Logo">
</p><h1 align="center">Pulse Chords</h1><hr><p align="center">
  <strong>Your chords. Your tempo. Your mood.</strong>
</p>A chord player for Android. Tap a glowing chord node and it sustains. No gestures, no sheet music: just chords, a tempo and a mood.

Built with Flutter. Sound comes from the SoLoud audio engine ("flutter_soloud"), which uses Android's native low-latency audio.

✨ Features

🎨 Liquid Glass UI

- Frosted glass panels over a dynamic background.
- Drifting glows and particles that speed up with the tempo.
- Background effects tint to match the chord being played.

🎹 Chord Player

- Eight connected chord discs in a red and black design.
- Tap a chord to play; tap again to stop.
- Sustained chord playback.

🎛️ Instruments & Play Styles

- 7 Instruments: Synth, Piano, E-Guitar, Flute, Violin, Organ and Strings.
- 4 Play Styles: Pad (sustain), Strum, Pulse (chord on every beat) and Arp (notes on the half beat).

🎼 Scale & Pitch

- Major and Minor scale selection.
- Natural minor scale: i, ii°, III, iv, v, VI, VII.
- Pitch shifting by semitones.
- Automatic chord name updates.
- Guitar capo readout.

⏱️ Tempo & Rhythm

- Tempo range: 40–240 BPM.
- 3/4 and 4/4 time signatures.
- Beat indicators.
- Optional metronome click.

⚙️ Settings

- Key selection.
- Attack and release controls.
- Tap-to-sustain or hold-to-play.
- Haptic feedback.
- 440 Hz speaker test tone.
- Version number display.

📱 Screenshots

<p align="center">
  <img src="screenshots/home.jpg" width="45%" alt="Main Screen">
  <img src="screenshots/settings.jpg" width="45%" alt="Settings Screen">
</p>

Version 1.1.0

- Added Major and Minor scale selection in Settings.
- Minor scale uses the natural minor formula: i, ii°, III, iv, v, VI, VII.

Version 1.0.3

- Added credits in Settings with the Pulse Chords logo.
- Added clickable GitHub links to the author and source code.

Version 1.0.1

- Introduced liquid glass panels.
- Added a moving particle background.
- Added version number display in Settings.
- Builds now use a fixed signing key, allowing future versions to install over previous versions without uninstalling.

Important: Updating from version 1.0.0 requires uninstalling the old app once. It was signed with a different key, so Android cannot update it in place.

🚧 Not Built Yet

- Custom chords
- Guitar chord diagrams
- Progression player and presets
- Reverb
- High contrast mode

📲 Get the App (No Computer Needed)

The app is built in the cloud using GitHub Actions.

1. Open the Actions tab in this repository.
2. Open the latest green Build Pulse Chords APK run.
3. Open Releases on the repository front page.
4. Download "PulseChords-1.1.0.apk".
5. Install it on your Android phone. Allow installs from this source if prompted.

A new build runs every time a file in this repository changes.

📁 Project Structure

File| Description
"main.dart"| Main application source
"icon.png"| Pulse Chords app icon
"debug.keystore"| Signing key used for every build
".github/workflows/build.yml"| GitHub Actions build workflow

🛠️ Build It Yourself

flutter create --platforms=android --org com.pulsechords --project-name pulse_chords pulse_chords
cp main.dart pulse_chords/lib/main.dart
cd pulse_chords
flutter pub add flutter_soloud
flutter run

Requirements

- Flutter SDK
- Java 17 or 21
- Android SDK with NDK installed

---

<p align="center">
  Made with ❤️ and Flutter
</p>