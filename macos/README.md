# German, little by little for macOS

A native SwiftUI companion to the German A1–A2 study guide, built with the Atelier Astra Design System. It runs on macOS 14 or later and works offline; German speech uses a voice available on the Mac.

The app bundles the existing A1–A2 lessons, beginner topics, listening workshop and independent mock papers. Today resumes your last lesson and shows review due from your own activity. Save lesson phrases and missed questions for spaced review; practise translation, missing words, sentence building and everyday dialogues. Writing and speaking remain self-reviewed, and valid answers can differ from the examples. Synthetic speech is not official exam audio and practice feedback is not an official score.

## Run and build

```sh
cd macos
swift run GermanGuide
swift test
./Scripts/build_app.sh
```

The build script produces `build/Deutsch.app`. Pass `--universal` to build for Apple silicon and Intel. This is a local, ad-hoc-signed build, not a notarized release. It does not install or publish the app.

The bundled content is generated from the existing web source. After changing the shared lessons or practice content, run `./Scripts/export-content.sh` from `macos/`, then build again. The script requires Node.js.

## Progress and privacy

The app saves lesson completion, answers, writing drafts, your last lesson and step, saved phrases, review schedule, selected level, timers and voice locally in `~/Library/Application Support/Atelier Astra/German Guide/progress.json`. Appearance settings are kept in macOS preferences. Timers use wall-clock deadlines, including when the app is closed. No account or server is required.

Browser progress is tied to the browser's website origin, while Android progress is stored on that device. This macOS app starts with its own local progress; it does not automatically import either store. The app refuses to overwrite an unreadable progress file and reports save errors in the window. Use Backup in the app to export a JSON copy or restore one; restoration asks for confirmation and keeps the previous progress file locally.

The independent papers and exercises are not official Goethe materials. Official sample links are included for further practice. Device voice availability and quality vary.
