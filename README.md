# Call Santa

A little red telephone connects your iPhone or iPad to a North Pole concert. Pip the elf answers, Santa asks three either/or questions, and Pip plays a Christmas carol. Say yes to help with another arrangement and Santa deals three fresh questions.

## Install on your family's devices

1. Clone this repository and open `CallSanta.xcodeproj` in Xcode 16 or later on a Mac. Select the **CallSanta** scheme.
2. To try the tap experience, select an iPhone or iPad simulator and press **Run**.
3. For a physical device, connect and unlock it. In the **CallSanta** target's **Signing & Capabilities**, choose your own development team and a unique bundle identifier. Enable Developer Mode on the device if Xcode requests it.
4. Choose the device as the destination and press **Run**. Keep the same team and identifier for later updates. Renew your development signing when it expires.

The target supports iOS and iPadOS 16 or later. The project is intended for direct family installation through Xcode. Other developers may distribute their own builds, including App Store releases, under the project licenses.

## During a call

Tap **Call Santa**. On devices with English (US) on-device recognition available, allow microphone and speech access for hands-free answers. Wait for Santa to finish each question, then say one of the choices. Both buttons are available throughout the question. If Santa misses an answer, tap it to continue. **Hang up** ends the call at any time.

The four fixed instrumental recordings are *Jingle Bells* (hip-hop), *Deck the Halls* (techno), *The First Noel* (country), and *O Christmas Tree* (swing). Your three choices select the track. The nine questions rotate across rounds. The interface includes captions, large answer buttons and Reduce Motion support.

## Audio and privacy

Pip answers in a bright elf voice and hands the receiver to Santa. Santa’s deeper voice carries through the questions, introductions and encore. Both character performances are prerecorded, AI-generated English dialogue. The voices and music ship with the app. The app works offline after installation and uses Apple's recognizer only when on-device recognition is available. Microphone input and recognized choices are used in memory for the current turn or round. Hanging up or backgrounding the app clears the call state. There are no accounts, analytics, network services, or saved call histories.

## Development

The SwiftUI sources are in `App/`. Edit questions, answer aliases and character lines in `App/Media/concert.json`. Each prompt has a matching WAV. The scripts under `Tools/` can regenerate the bundled audio. See [audio credits and authoring notes](CREDITS.md).

Follow [CONTRIBUTING](CONTRIBUTING.md) to run checks and submit changes. Contributors follow our [code of conduct](CODE_OF_CONDUCT.md).

## License

The code, scripts, documentation and original visual design are [MIT licensed](LICENSE). The project recordings are provided under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Include the [credits](CREDITS.md) when redistributing the recordings. This is an independent family project.
