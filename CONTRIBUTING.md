# Contributing to Call Santa

Fork the repo, branch from `main`, and open a pull request describing what changes for a family using the app. Include synthetic examples when reporting recognition issues. Keep children's names, voices and device details private.

Keep call playback offline and voice input on the device. Every question needs two tappable answers. When changing a prompt, update its caption, aliases and recording together. Include the source and license for new assets so others can redistribute their builds. Submit code under MIT and recordings under the terms in [CREDITS.md](CREDITS.md).

## Check a change

From the repository root on a Mac with Xcode installed:

```sh
swiftc App/Concert.swift Checks/main.swift -o /tmp/call-santa-checks
/tmp/call-santa-checks
python3 Checks/media.py
xcodebuild -scheme CallSanta -configuration Release -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build
```

For the UI walkthrough select a simulator in Xcode and choose **Product → Test**. It starts a call using taps, completes all three choices, waits for the song, accepts another round and hangs up. For changes to voice input, also try the app on a physical device in airplane mode with microphone access granted and denied. Say each choice after the question, and try a tap while Santa is speaking.

Include which checks you ran and any device behavior you could not verify in your PR.

## Merging into main

Every change to `main` goes through a pull request, including changes from administrators. Bring your branch up to date with `main`, resolve review conversations and wait for GitHub Actions to pass **iOS build and content checks**. The sole maintainer can then merge the pull request. GitHub blocks force pushes to `main` and deletion of the branch.
