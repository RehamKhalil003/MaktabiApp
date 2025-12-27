//
//  SoundManager.swift
//  Maktabi
//
//  Created by Reham Khalil on 25/12/2025.
//

import AVFoundation
import AudioToolbox

enum SoundEffect: String {
    case tap = "tap"
    case toggle = "toggle"
    case success = "success"
    case error = "error"
    case slide = "slide"
    case drop = "drop"
}

class SoundManager {
    static let shared = SoundManager()
    
    private var audioPlayers: [String: AVAudioPlayer] = [:]
    private var isEnabled = true
    
    private init() {
        setupAudioSession()
    }
    
    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }
    
    func play(_ sound: SoundEffect) {
        guard isEnabled else { return }
        
        let systemSoundID: SystemSoundID
        
        switch sound {
        case .tap:
            systemSoundID = 1104
        case .toggle:
            systemSoundID = 1103
        case .success:
            systemSoundID = 1057
        case .error:
            systemSoundID = 1053
        case .slide:
            systemSoundID = 1105
        case .drop:
            systemSoundID = 1106
        }
        
        AudioServicesPlaySystemSound(systemSoundID)
    }
    
    func setEnabled(_ enabled: Bool) {
        isEnabled = enabled
    }
}

