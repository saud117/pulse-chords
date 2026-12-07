
<div align="center">

  <img src="icon.png" width="120">

  <h1>Pulse Chords</h1>

  <p>Your chords. Your tempo. Your mood.</p>

</div>

Pulse Chords 🎹

A chord player for Android. Tap a glowing chord node and it sustains. No gestures, no sheet music: just chords, a tempo and a mood.

Built with Flutter. Sound comes from the SoLoud audio engine ("flutter_soloud"), which uses Android's native low-latency audio.

Features

- Chord nodes: Eight connected chord discs in a red and black design. Tap to play, tap again to stop.
- Liquid volume: Drag the tube on the right to control volume.
- Scale and pitch: The scale name shows at the top. Pitch moves the whole scale and every chord name by semitones, with a capo readout for guitar players.
- 7 instruments: Synth, Piano, E-Guitar, Flute, Violin, Organ and Strings.
- 4 play styles:
  - Pad – Sustain chords.
  - Strum – Strummed chord playback.
  - Pulse – Play chords on every beat.
  - Arp – Play notes on the half beat.
- Tempo: 40 to 240 BPM, 3/4 or 4/4 time signatures, beat dots and an optional click.
- Metronome: Keep time while playing.
- Haptics: Tactile feedback while interacting with the app.
- Capo: Transpose chords with a capo readout for guitar players.
- Settings: Key, attack, release, tap-to-sustain or hold-to-play, haptics and a 440 Hz test tone for checking your speaker.

Roadmap / To-Do List

Upcoming

- [ ] Liquid Glass UI – First priority.
- [ ] Motion effects – Add smooth animations and dynamic visual feedback.

Completed

- [x] Haptics
- [x] Capo feature
- [x] Metronome
- [x] 7 instruments
- [x] Tempo feature

Future Features

- [ ] Custom chords
- [ ] Guitar chord diagrams
- [ ] Progression player
- [ ] Presets
- [ ] Reverb
- [ ] High contrast mode

Get the App (No Computer Needed)

The app is built in the cloud using GitHub Actions.

1. Open the Actions tab in this repository.
2. Open the latest green Build Pulse Chords APK run.
3. Download the "PulseChords-apk" artifact at the bottom.
4. Extract the downloaded ZIP file.
5. Open "PulseChords.apk" on your Android phone.
6. Allow installs from this source if Android asks.

A new build runs every time a file in this repository changes.

Project Structure

File| Description
"main.dart"| Main application code
"icon.png"| App icon
".github/workflows/build.yml"| GitHub Actions cloud build workflow

Build It Yourself

Requirements

- Flutter SDK
- Java 17 or 21
- Android SDK
- Android NDK

Build Instructions

Create a Flutter project:

flutter create --platforms=android --org com.pulsechords --project-name pulse_chords pulse_chords

Copy the application code:

cp main.dart pulse_chords/lib/main.dart

Navigate into the project:

cd pulse_chords

Install the audio engine:

flutter pub add flutter_soloud

Run the app:

flutter run

Tech Stack

- Flutter – Cross-platform UI framework.
- Dart – Application programming language.
- SoLoud – Audio engine.
- flutter_soloud – Flutter integration for SoLoud.
- GitHub Actions – Automated Android APK builds.

---

Made with 🎵 and Flutter.