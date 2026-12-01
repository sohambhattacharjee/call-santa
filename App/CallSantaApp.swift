import AVFoundation
import SwiftUI

@main
struct CallSantaApp: App {
    var body: some Scene { WindowGroup { PhoneView() } }
}

struct PhoneView: View {
    @StateObject private var call = Call()
    @State private var showingAbout = false
    @Environment(\.scenePhase) private var phase
    @ScaledMetric private var titleSize = 34.0

    var body: some View {
        GeometryReader { bounds in
            ScrollView {
                if bounds.size.width > bounds.size.height && bounds.size.height < 600 {
                    HStack(spacing: 24) {
                        illustration
                        controls
                    }
                    .padding(18).frame(maxWidth: 940).frame(maxWidth: .infinity)
                } else {
                    VStack(spacing: 25) {
                        illustration
                        controls
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 30)
                    .frame(maxWidth: 540)
                    .frame(maxWidth: .infinity, minHeight: bounds.size.height)
                }
            }
        }
        .foregroundStyle(Color.pine)
        .background(Color.paper.ignoresSafeArea())
        .sheet(isPresented: $showingAbout) {
            NavigationView {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        Text("Pip and Santa are fictional characters with prerecorded, AI-generated voices. Their calls play offline. Spoken choices are recognized only on this device and disappear after the call. You can tap every answer.")
                        Text("Music and voices").font(.headline)
                        Text("Recordings by Call Santa contributors, licensed under Creative Commons Attribution 4.0 (creativecommons.org/licenses/by/4.0). Voices were generated with Piper and Rhasspy’s LibriTTS-R medium model, using the CC BY 4.0 LibriTTS-R dataset by Kohei Saeki and collaborators.")
                        Text("The band plays original arrangements of Jingle Bells, Deck the Halls, The First Noel and O Christmas Tree.")
                    }.padding()
                }.navigationTitle("About the call")
                 .toolbar { Button("Done") { showingAbout = false } }
            }.navigationViewStyle(.stack)
        }
        .onChange(of: phase) { newPhase in
            if newPhase == .background && call.stage != .home { call.end() }
        }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)) { note in
            if let type = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
               type == AVAudioSession.InterruptionType.began.rawValue, call.stage != .home { call.end() }
        }
    }

    private var illustration: some View {
        Workshop(scene: call.art)
    }

    @ViewBuilder private var controls: some View {
        VStack(spacing: 14) {
            if call.stage == .home {
                Text("North Pole Telephone")
                    .font(.system(size:titleSize,weight:.bold,design:.serif))
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                Button { call.start() } label: {
                    Label("Call Santa",systemImage:"phone.fill")
                        .frame(maxWidth:.infinity)
                }.buttonStyle(CallButton())
                Button("About the call") { showingAbout = true }
                    .font(.footnote).padding(8).foregroundStyle(Color.pine)
            } else {
                Text(call.heading).font(.system(.title, design:.serif).bold())
                    .accessibilityAddTraits(.isHeader)
                Text(call.caption).font(.title3)
                ForEach(Array(call.choices.enumerated()),id:\.offset) { index, label in
                    Button { call.select(index) } label: {
                        Text(label).frame(maxWidth:.infinity)
                    }.buttonStyle(CallButton(filled:false)).accessibilityIdentifier("answer-\(index)")
                }
                if !call.micHint.isEmpty {
                    Label(call.micHint,systemImage:call.listening ? "waveform" : "hand.tap")
                        .font(.subheadline.weight(.medium))
                }
                Button { call.end() } label: {
                    Label("Hang up", systemImage:"phone.down.fill").padding(10)
                }.tint(.holly)
            }
        }.multilineTextAlignment(.center)
    }
}

private struct CallButton: ButtonStyle {
    var filled = true
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title3.weight(.semibold))
            .padding(.horizontal,18).padding(.vertical,13)
            .foregroundStyle(filled ? Color.paper : .pine)
            .background(filled ? Color.holly : Color.white.opacity(0.74),
                        in: RoundedRectangle(cornerRadius:15))
            .overlay { RoundedRectangle(cornerRadius:15).stroke(Color.pine.opacity(filled ? 0 : 0.30),lineWidth:1.5) }
            .opacity(configuration.isPressed ? 0.76 : 1)
    }
}
