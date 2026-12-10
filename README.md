
<div align="center">

  <img src="icon.png" width="120">

  <h1>Pulse Chords</h1>

  <p>Your chords. Your tempo. Your mood.</p>

</div>

Pulse Chords 🎹

Your chords. Your tempo. Your mood.

A chord player for Android. Tap a glowing chord node and it sustains. No gestures, no sheet music: just chords, a tempo and a mood.

Built with Flutter. Sound comes from the SoLoud audio engine ("flutter_soloud"), which uses Android's native low-latency audio.

Features

🎨 Liquid Glass UI

- Frosted glass panels over a dynamic background.
- Drifting glows and animated particles.
- Background particles speed up with the tempo.
- Background colors respond to the chord being played.
- Smooth visual feedback and animations.

🎹 Chord Nodes

- Eight connected chord discs in a red and black design.
- Tap a node to play a chord.
- Tap again to stop playback.
- Simple, intuitive chord interaction.

🔊 Audio & Instruments

Seven built-in instruments:

- Synth
- Piano
- E-Guitar
- Flute
- Violin
- Organ
- Strings

🎼 Play Styles

Four ways to play chords:

- Pad: Sustain chords.
- Strum: Strummed chord playback.
- Pulse: Play chords on every beat.
- Arp: Play individual chord notes on the half beat.

🎚️ Volume Control

- Liquid volume tube on the right side.
- Drag the tube to adjust volume.

🎵 Scale & Pitch

- Scale name displayed at the top.
- Transpose the entire scale using semitone adjustments.
- Automatically update chord names when changing pitch.
- Capo readout for guitar players.

⏱️ Tempo & Metronome

- Adjustable tempo from 40 to 240 BPM.
- 3/4 and 4/4 time signatures.
- Visual beat indicators.
- Optional metronome click.
- Metronome support while playing.

⚙️ Settings

- Key selection.
- Attack and release controls.
- Tap-to-sustain or hold-to-play modes.
- Haptic feedback.
- 440 Hz test tone for checking speaker output.
- App version displayed in Settings.


## Screenshots

<p align="center">
  <img src="screenshots/home.jpg" width="38%" alt="Pulse Chords main interface" />
  <img src="screenshots/settings.jpg" width="38%" alt="Pulse Chords sound settings" />
</p>

<p align="center">
  <i>Main Player · Sound Settings</i>
</p>

Version 1.0.1

What's New

- Liquid Glass panels.
- Moving particle background with dynamic visual effects.
- Background animations respond to tempo and played chords.
- App version number displayed in Settings.
- APK builds now use a fixed signing key, allowing future versions to install over existing versions.

Updating from Version 1.0.0

Version 1.0.0 was signed with a different key.

You must uninstall version 1.0.0 once before installing version 1.0.1.

Future updates using the fixed signing key can be installed directly without uninstalling.

Roadmap

Upcoming Features

- Custom chords.
- Guitar chord diagrams.
- Chord progression player.
- Presets.
- Reverb.
- High contrast mode.

Get the App (No Computer Needed)

Pulse Chords APK builds are generated automatically using GitHub Actions.

Installation

1. Open the Actions tab in this repository.
2. Open the latest successful (green) Build Pulse Chords APK workflow run.
3. Download the "PulseChords-apk" artifact, or visit the repository's Releases section.
4. Download "PulseChords-1.0.1.apk" from Releases.
5. Open the downloaded APK on your Android phone.
6. Allow installation from this source if Android asks.

A new build runs automatically whenever a file in the repository changes.

Project Structure

File| Description
"main.dart"| Complete application code
"icon.png"| App icon
"debug.keystore"| Fixed signing key used for APK builds
".github/workflows/build.yml"| GitHub Actions cloud build workflow

Build It Yourself

Requirements

- Flutter SDK
- Java 17 or 21
- Android SDK
- Android NDK

Build Instructions

1. Create a Flutter project

flutter create --platforms=android --org com.pulsechords --project-name pulse_chords pulse_chords

2. Copy the application code

cp main.dart pulse_chords/lib/main.dart

3. Navigate into the project

cd pulse_chords

4. Install the audio engine

flutter pub add flutter_soloud

5. Run the application

flutter run

Tech Stack

Technology| Purpose
Flutter| Cross-platform UI framework
Dart| Application programming language
SoLoud| Audio engine
flutter_soloud| Flutter integration for SoLoud
GitHub Actions| Automated Android APK builds

---

Pulse Chords 🎹

Your chords. Your tempo. Your mood.
