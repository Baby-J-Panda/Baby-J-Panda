import Foundation
import Combine
import UserNotifications
import AVFoundation
import AudioToolbox

@MainActor
final class JourneyManager: ObservableObject {
    @Published var stops: [JourneyStop] = []
    @Published var isRunning = false
    @Published var currentStopIndex = 0
    @Published var secondsRemainingInCurrentLeg: Int = 15 * 60
    @Published var bannerMessage: String?
    @Published var hasLondonApproach = false

    private let segmentDuration = 15 * 60
    private var timer: AnyCancellable?
    private var journeyStart: Date?
    private var preAlertedStopIDs: Set<UUID> = []

    private let speech = AVSpeechSynthesizer()
    private var ambientEngine: AVAudioEngine?

    var totalDuration: Int {
        max(stops.count, 1) * segmentDuration
    }

    var elapsed: Int {
        guard let journeyStart else { return 0 }
        return max(0, Int(Date().timeIntervalSince(journeyStart)))
    }

    var totalSecondsRemaining: Int {
        max(0, totalDuration - elapsed)
    }

    func addStop(named name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        stops.append(JourneyStop(name: trimmed))
    }

    func removeStops(at offsets: IndexSet) {
        stops.remove(atOffsets: offsets)
    }

    func startJourney() {
        guard !stops.isEmpty else { return }

        requestNotificationPermission()
        isRunning = true
        currentStopIndex = 0
        journeyStart = Date()
        preAlertedStopIDs.removeAll()
        hasLondonApproach = false
        startAmbientChattingLoop()
        updateStateAndAnnouncements()

        timer?.cancel()
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.updateStateAndAnnouncements()
            }
    }

    func stopJourney() {
        timer?.cancel()
        timer = nil
        isRunning = false
        journeyStart = nil
        currentStopIndex = 0
        secondsRemainingInCurrentLeg = segmentDuration
        hasLondonApproach = false
        bannerMessage = nil
        preAlertedStopIDs.removeAll()
        stopAmbientChattingLoop()
    }

    private func updateStateAndAnnouncements() {
        guard isRunning else { return }

        if elapsed >= totalDuration {
            bannerMessage = "Arrived at London Bridge. Journey complete. Great focus session!"
            speakAnnouncement(bannerMessage ?? "Journey complete")
            stopJourney()
            return
        }

        let previousSecondsRemaining = secondsRemainingInCurrentLeg

        let segment = min(stops.count - 1, elapsed / segmentDuration)
        currentStopIndex = segment
        let elapsedInSegment = elapsed % segmentDuration
        secondsRemainingInCurrentLeg = segmentDuration - elapsedInSegment

        hasLondonApproach = totalSecondsRemaining <= 5 * 60

        let nextStopIndex = segment + 1
        if nextStopIndex < stops.count,
           previousSecondsRemaining > 30,
           secondsRemainingInCurrentLeg <= 30,
           !preAlertedStopIDs.contains(stops[nextStopIndex].id) {
            let announcement = "Next station in 30 seconds: \(stops[nextStopIndex].name). Please prepare to start this task."
            bannerMessage = announcement
            preAlertedStopIDs.insert(stops[nextStopIndex].id)
            playDing()
            speakAnnouncement(announcement)
            scheduleLocalNotification(text: announcement)
        }

        if elapsedInSegment == 0 && elapsed != 0 {
            let arrival = "Now arriving: \(stops[segment].name)."
            bannerMessage = arrival
            speakAnnouncement(arrival)
        }
    }

    private func playDing() {
        AudioServicesPlaySystemSound(1005)
    }

    private func speakAnnouncement(_ text: String) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = 0.49
        utterance.voice = AVSpeechSynthesisVoice(language: "en-GB")
        speech.speak(utterance)
    }

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    private func scheduleLocalNotification(text: String) {
        let content = UNMutableNotificationContent()
        content.title = "Train Journey Update"
        content.body = text
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    // Procedural low-volume "murmur" ambience to mimic carriage chatter without external audio assets.
    private func startAmbientChattingLoop() {
        guard ambientEngine == nil else { return }

        let engine = AVAudioEngine()
        let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)!
        var lastOut: Float = 0

        let source = AVAudioSourceNode { _, _, frameCount, audioBufferList -> OSStatus in
            let abl = UnsafeMutableAudioBufferListPointer(audioBufferList)
            for frame in 0 ..< Int(frameCount) {
                let noise = Float.random(in: -1 ... 1)
                // Low-pass filter for soft "room" texture
                lastOut = (0.02 * noise) + (0.98 * lastOut)
                let sample = lastOut * 0.04
                for buffer in abl {
                    let ptr = buffer.mData!.assumingMemoryBound(to: Float.self)
                    ptr[frame] = sample
                }
            }
            return noErr
        }

        engine.attach(source)
        engine.connect(source, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = 0.8

        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
            try engine.start()
            ambientEngine = engine
        } catch {
            print("Ambient engine failed: \(error.localizedDescription)")
        }
    }

    private func stopAmbientChattingLoop() {
        ambientEngine?.stop()
        ambientEngine = nil
    }
}
