//
//  ErrorHandler.swift
//  Maktabi
//
//  Created by Reham Khalil on 25/12/2025.
//

import UIKit

enum AppError: LocalizedError {
    case audioSessionFailed
    case sceneSaveFailed
    case sceneLoadFailed
    case networkError
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .audioSessionFailed:
            return "Failed to initialize audio session. Please check your device settings."
        case .sceneSaveFailed:
            return "Failed to save scene. Please try again."
        case .sceneLoadFailed:
            return "Failed to load scene. The scene may be corrupted."
        case .networkError:
            return "Network connection error. Please check your internet connection."
        case .unknown:
            return "An unexpected error occurred. Please try again."
        }
    }
}

class ErrorHandler {
    static let shared = ErrorHandler()
    
    private init() {}
    
    func showError(_ error: AppError, on viewController: UIViewController, completion: (() -> Void)? = nil) {
        HapticManager.shared.error()
        SoundManager.shared.play(.error)
        
        let alert = UIAlertController(
            title: "Error",
            message: error.errorDescription,
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            completion?()
        })
        
        viewController.present(alert, animated: true)
    }
    
    func showError(_ message: String, on viewController: UIViewController, completion: (() -> Void)? = nil) {
        HapticManager.shared.error()
        SoundManager.shared.play(.error)
        
        let alert = UIAlertController(
            title: "Error",
            message: message,
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            completion?()
        })
        
        viewController.present(alert, animated: true)
    }
}

