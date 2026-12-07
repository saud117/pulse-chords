Pulse Chords

A chord player for Android. Tap a glowing chord node and it sustains. No gestures, no sheet music: just chords, a tempo and a mood.

Built with Flutter. Sound comes from the SoLoud audio engine (flutter_soloud), which uses Android's native low-latency audio.

Features

• Chord nodes: eight connected chord discs in a red and black design. Tap to play, tap again to stop.
• Liquid volume: drag the tube on the right.
• Scale and pitch: the scale name shows at the top. Pitch moves the whole scale and every chord name by semitones, with a capo readout for guitar players.
• 7 instruments: Synth, Piano, E-Guitar, Flute, Violin, Organ and Strings.
• 4 play styles: Pad (sustain), Strum, Pulse (chord on every beat) and Arp (notes on the half beat).
• Tempo: 40 to 240 BPM, 3/4 or 4/4, beat dots and an optional click.
• Settings: key, attack, release, tap-to-sustain or hold-to-play, haptics and a 440 Hz test tone for checking your speaker.

Not built yet

Custom chords, guitar chord diagrams, the progression player and presets, reverb and high contrast.

Get the app (no computer needed)

The app is built in the cloud by GitHub Actions.

1. Open the Actions tab in this repo.
2. Open the latest green Build Pulse Chords APK run.
3. Download the PulseChords-apk artifact at the bottom, then extract the zip.
4. Open PulseChords.apk on your Android phone and allow installs from this source if asked.

A new build runs every time a file in this repo changes.

Files

• main.dart: the whole app
• icon.png: the app icon
• .github/workflows/build.yml: the cloud build recipe

Build it yourself

flutter create --platforms=android --org com.pulsechords --project-name pulse_chords pulse_chords
cp main.dart pulse_chords/lib/main.dart
cd pulse_chords
flutter pub add flutter_soloud
flutter run

You need the Flutter SDK, Java 17 or 21, and an Android SDK with the NDK installed.
