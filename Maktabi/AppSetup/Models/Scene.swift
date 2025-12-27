//
//  Scene.swift
//  Maktabi
//
//  Created by Reham Khalil on 25/12/2025.
//

import Foundation

struct Scene: Codable {
    let name: String
    let id: String
    
    let lightsOn: Bool
    let lightColor: String
    let lightBrightness: Float
    
    let audioVolume: Float
    let audioSource: String
    
    let microphoneOn: Bool
    let privacyGlassOn: Bool
    let videoWallOn: Bool
    
    let dateCreated: Date
}

struct AppState {
    var lightsOn: Bool = true
    var lightColor: String = "Green"
    var lightBrightness: Float = 100
    
    var audioVolume: Float = 100
    var audioSource: String = "No Active Window"
    
    var microphoneOn: Bool = false
    var privacyGlassOn: Bool = false
    var videoWallOn: Bool = true
}

