Pulse Chords

<p align="center">
  <img src="icon.png" width="160" alt="Pulse Chords App Icon">
</p><p align="center">
  <strong>Your chords. Your tempo. Your mood.</strong>
</p><p align="center">
  A chord player for Android. Tap a glowing chord node and it sustains. No gestures, no sheet music: just chords, a tempo and a mood.
</p>Built with Flutter. Sound comes from the SoLoud audio engine ("flutter_soloud"), which uses Android's native low-latency audio.

Features

- Liquid glass look: Frosted glass panels over a moving background of drifting glows and particles that speed up with the tempo and tint to the chord you play.
- Chord nodes: Eight connected chord discs in a red and black design. Tap to play, tap again to stop.
- Liquid volume: Drag the tube on the right.
- Scale and pitch: Choose a major or minor scale in Settings. The scale name shows at the top. Pitch moves the whole scale and every chord name by semitones, with a capo readout for guitar players.
- 7 instruments: Synth, Piano, E-Guitar, Flute, Violin, Organ and Strings.
- 4 play styles: Pad (sustain), Strum, Pulse (chord on every beat) and Arp (notes on the half beat).
- Tempo: 40 to 240 BPM, 3/4 or 4/4, beat dots and an optional click.
- Settings: Key, attack, release, tap-to-sustain or hold-to-play, haptics and a 440 Hz test tone for checking your speaker.

Version History

Version 1.1.0

- Added Major and Minor scale selection in Settings.
- Minor uses the natural minor scale: i, ii°, III, iv, v, VI, VII.

Version 1.0.3

- Added credits in Settings with the Pulse Chords logo.
- Added clickable GitHub links to the author and source code.

Version 1.0.1

- Added liquid glass panels and a moving particle background.
- Added version number display in Settings.
- Builds are now signed with a fixed key, allowing future versions to install over previous versions without uninstalling.

Important: Updating from 1.0.0 requires uninstalling the old app once. It was signed with a different key, so Android cannot update it in place.

Not Built Yet

- Custom chords
- Guitar chord diagrams
- Progression player and presets
- Reverb
- High contrast mode

Get the App (No Computer Needed)

The app is built in the cloud using GitHub Actions.

1. Open the Actions tab in this repository.
2. Open the latest green Build Pulse Chords APK run.
3. Open Releases on the repository front page and download "PulseChords-1.1.0.apk".
4. Tap the downloaded APK on your Android phone and allow installs from this source if asked.

A new build runs every time a file in this repository changes.

Project Files

File| Description
"main.dart"| The whole app
"icon.png"| The app icon
"debug.keystore"| Signing key used for every build
".github/workflows/build.yml"| Cloud build recipe

Build It Yourself

flutter create --platforms=android --org com.pulsechords --project-name pulse_chords pulse_chords
cp main.dart pulse_chords/lib/main.dart
cd pulse_chords
flutter pub add flutter_soloud
flutter run

Requirements

- Flutter SDK
- Java 17 or 21
- Android SDK with the NDK installed

---

<p align="center">
  Made with ❤️ and Flutter
</p>