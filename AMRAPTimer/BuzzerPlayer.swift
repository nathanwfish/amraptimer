import AVFoundation

protocol BuzzerPlaying {
    func play()
}

final class BuzzerPlayer: BuzzerPlaying {
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()

    init() {
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: nil)
    }

    func play() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.duckOthers])
            try AVAudioSession.sharedInstance().setActive(true)

            if !engine.isRunning {
                try engine.start()
            }

            player.stop()
            player.scheduleBuffer(makeBuzzerBuffer(), at: nil)
            player.play()
        } catch {
            AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
        }
    }

    private func makeBuzzerBuffer() -> AVAudioPCMBuffer {
        let sampleRate = 44_100.0
        let duration = 1.8
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)!
        buffer.frameLength = frameCount

        guard let samples = buffer.floatChannelData?[0] else { return buffer }

        for frame in 0..<Int(frameCount) {
            let time = Double(frame) / sampleRate
            let gate = Int(time * 8).isMultiple(of: 2) ? 1.0 : 0.2
            let toneA = sin(2.0 * Double.pi * 220.0 * time)
            let toneB = sin(2.0 * Double.pi * 330.0 * time)
            let grit = sin(2.0 * Double.pi * 55.0 * time) > 0 ? 1.0 : -1.0
            samples[frame] = Float((toneA * 0.45 + toneB * 0.35 + grit * 0.2) * gate * 0.85)
        }

        return buffer
    }
}
