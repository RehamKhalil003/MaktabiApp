//
//  StateManager.swift
//  Maktabi
//
//  Created by Reham Khalil on 25/12/2025.
//

import Foundation

class StateManager {
    static let shared = StateManager()
    var currentState = AppState()
    
    private init() {}
    
    func getCurrentState() -> AppState {
        return currentState
    }
    
    func applyScene(_ scene: Scene) {
        currentState.lightsOn = scene.lightsOn
        currentState.lightColor = scene.lightColor
        currentState.lightBrightness = scene.lightBrightness
        currentState.audioVolume = scene.audioVolume
        currentState.audioSource = scene.audioSource
        currentState.microphoneOn = scene.microphoneOn
        currentState.privacyGlassOn = scene.privacyGlassOn
        currentState.videoWallOn = scene.videoWallOn
        
        NotificationCenter.default.post(
            name: NSNotification.Name("SceneApplied"),
            object: scene
        )
    }
}

