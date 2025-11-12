//
//  AVSoundPlayer.swift
//  WordJumble
//
//  Created by Eliric on 11/10/25.
//


import AVFAudio
import UIKit

protocol SoundPlaying {
    func playSound(named name: String)
}

final class AVSoundPlayer: SoundPlaying {
    private var audioPlayer: AVAudioPlayer?

    func playSound(named name: String) {
        if audioPlayer != nil, audioPlayer!.isPlaying {
            audioPlayer!.stop()
        }

        guard let soundFile = NSDataAsset(name: name) else {
            print("could not read file named \(name)")
            return
        }

        do {
            audioPlayer = try AVAudioPlayer(data: soundFile.data)
            audioPlayer?.play()
        } catch {
            print("Error: \(error.localizedDescription)")
        }
    }
}
