import AVFoundation
import SwiftUI

enum SceneArt { case phone, elf, santa, music }

@MainActor
final class Call: ObservableObject {
    enum Stage { case home, dialogue, question, song, encore, failure }
    @Published private(set) var stage = Stage.home
    @Published private(set) var art = SceneArt.phone
    @Published private(set) var caption = ""
    @Published private(set) var heading = ""
    @Published private(set) var choices: [String] = []
    @Published private(set) var micHint = ""
    @Published private(set) var listening = false
    private let concert: Concert?
    private let media = Bundle.main.resourceURL?.appendingPathComponent("Media")
    private let voice = VoiceInput()
    private var deck: QuestionDeck
    private var round: [Int] = []
    private var position = 0
    private var styleScore = 0
    private var audio: AVAudioPlayer?
    private var sequence: Task<Void, Never>?
    private var timeout: Task<Void, Never>?
    private var allowed = false
    private var turn = UUID()

    init() {
        let url = Bundle.main.url(forResource: "concert", withExtension: "json", subdirectory: "Media")
        concert = url.flatMap { try? Data(contentsOf: $0) }.flatMap { try? JSONDecoder().decode(Concert.self, from: $0) }
        deck = QuestionDeck(count: concert?.questions.count ?? 0)
    }

    func start() {
        end()
        guard let concert, concert.questions.count >= 3, concert.songs.count == 4 else { fail(); return }
        stage = .dialogue
        heading = "Calling the North Pole…"
        sequence = Task {
            let permitted = await voice.authorized()
            guard !Task.isCancelled else { return }
            allowed = permitted
            await say("elf", as: .elf)
            await say("hello")
            guard !Task.isCancelled, stage != .failure else { return }
            beginRound()
        }
    }

    private func beginRound() {
        round = deck.draw()
        position = 0
        styleScore = 0
        ask()
    }

    private func ask() {
        guard let question = concert?.questions[round[position]] else { return }
        stage = .question
        art = .santa
        heading = "Santa · " + String(position + 1) + " of 3"
        caption = question.text
        choices = question.choices
        sequence = Task {
            await play(question.id)
            guard !Task.isCancelled, stage == .question else { return }
            listen(words: question.words)
        }
    }

    func select(_ index: Int) {
        guard choices.indices.contains(index) else { return }
        let wasEncore = stage == .encore
        guard wasEncore || stage == .question else { return }
        cancelTurn()
        if wasEncore {
            sequence = Task {
                await say(index == 0 ? "next" : "bye")
                guard !Task.isCancelled, stage != .failure else { return }
                if index == 0 { beginRound() } else { end() }
            }
        } else {
            styleScore += index
            position += 1
            if position < round.count { ask() } else { performSong() }
        }
    }

    private func performSong() {
        guard let song = concert?.songs[styleScore] else { return }
        sequence = Task {
            await speak("intro-" + song.id, text: song.intro, as: .santa)
            guard !Task.isCancelled, stage != .failure else { return }
            stage = .song
            art = .music
            heading = song.title
            caption = "Pip plays " + song.style.lowercased() + "."
            await play("song-" + song.id)
            guard !Task.isCancelled, stage == .song else { return }
            stage = .encore
            art = .santa
            heading = "Santa"
            caption = concert?.lines["again"] ?? ""
            choices = ["Yes, another!", "Goodbye"]
            await play("again")
            guard !Task.isCancelled, stage == .encore else { return }
            listen(words: [["yes","yeah","yep","another","sure"],["no","nope","goodbye","bye","done"]])
        }
    }

    private func listen(words: [[String]]) {
        guard allowed else { micHint = "Tap your answer."; return }
        let id = turn
        do {
            try voice.start { [weak self] transcript in
                guard let self, self.turn == id else { return }
                self.timeout?.cancel()
                self.listening = false
                if let transcript, let answer = Concert.choice(in: transcript, matching: words) {
                    self.select(answer)
                } else { self.micHint = "Tap the one you meant." }
            }
            listening = true
            micHint = "Listening…"
            timeout = Task {
                try? await Task.sleep(nanoseconds: 10_000_000_000)
                guard !Task.isCancelled, turn == id else { return }
                voice.stop()
                listening = false
                micHint = "Tap your answer."
            }
        } catch {
            voice.stop()
            micHint = "Tap your answer."
        }
    }

    private func say(_ id: String, as speaker: SceneArt = .santa) async {
        guard let text = concert?.lines[id] else { return }
        await speak(id, text: text, as: speaker)
    }

    private func speak(_ id: String, text: String, as speaker: SceneArt) async {
        guard !Task.isCancelled, stage != .failure else { return }
        stage = .dialogue
        art = speaker
        heading = speaker == .elf ? "Pip the elf" : "Santa"
        caption = text
        await play(id)
    }

    private func play(_ id: String) async {
        guard !Task.isCancelled, let media else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
            let player = try AVAudioPlayer(contentsOf: media.appendingPathComponent(id + ".wav"))
            audio = player
            guard player.play() else { fail(); return }
            while player.isPlaying && !Task.isCancelled {
                try await Task.sleep(nanoseconds: 40_000_000)
            }
        } catch is CancellationError {
            return
        } catch { fail() }
    }

    private func cancelTurn() {
        turn = UUID()
        sequence?.cancel()
        timeout?.cancel()
        audio?.stop()
        audio = nil
        voice.stop()
        listening = false
        choices = []
        micHint = ""
    }

    func end() {
        cancelTurn()
        round = []
        deck = QuestionDeck(count: concert?.questions.count ?? 0)
        styleScore = 0
        position = 0
        allowed = false
        stage = .home
        art = .phone
        caption = ""
        heading = ""
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func fail() {
        end()
        stage = .failure
        heading = "The line went quiet"
        caption = "Hang up and try calling again."
    }
}
