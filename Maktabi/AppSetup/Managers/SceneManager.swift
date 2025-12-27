//
//  SceneManager.swift
//  Maktabi
//
//  Created by Reham Khalil on 25/12/2025.
//

import Foundation

class SceneManager {
    static let shared = SceneManager()
    
    private let userDefaults = UserDefaults.standard
    private let scenesKey = "SavedScenes"
    
    private init() {}
    
    func saveCurrentScene(name: String, state: AppState) {
        var scenes = getSavedScenes()
        
        let newScene = Scene(
            name: name,
            id: UUID().uuidString,
            lightsOn: state.lightsOn,
            lightColor: state.lightColor,
            lightBrightness: state.lightBrightness,
            audioVolume: state.audioVolume,
            audioSource: state.audioSource,
            microphoneOn: state.microphoneOn,
            privacyGlassOn: state.privacyGlassOn,
            videoWallOn: state.videoWallOn,
            dateCreated: Date()
        )
        
        scenes.append(newScene)
        
        if let encoded = try? JSONEncoder().encode(scenes) {
            userDefaults.set(encoded, forKey: scenesKey)
        }
    }
    
    func getSavedScenes() -> [Scene] {
        guard let data = userDefaults.data(forKey: scenesKey),
              let scenes = try? JSONDecoder().decode([Scene].self, from: data) else {
            return []
        }
        return scenes
    }
    
    func deleteScene(id: String) {
        var scenes = getSavedScenes()
        scenes.removeAll { $0.id == id }
        
        if let encoded = try? JSONEncoder().encode(scenes) {
            userDefaults.set(encoded, forKey: scenesKey)
        }
    }
}

