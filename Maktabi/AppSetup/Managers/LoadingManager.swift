//
//  LoadingManager.swift
//  Maktabi
//
//  Created by Reham Khalil on 25/12/2025.
//

import UIKit

class LoadingManager {
    static let shared = LoadingManager()
    
    private var loadingViews: [UIView: UIView] = [:]
    
    private init() {}
    
    func showLoading(on view: UIView, message: String = "Loading...") {
        guard loadingViews[view] == nil else { return }
        
        let containerView = UIView()
        containerView.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        containerView.translatesAutoresizingMaskIntoConstraints = false
        
        let activityIndicator = UIActivityIndicatorView(style: .large)
        activityIndicator.color = .white
        activityIndicator.startAnimating()
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        let messageLabel = UILabel()
        messageLabel.text = message
        messageLabel.textColor = .white
        messageLabel.font = .systemFont(ofSize: 16, weight: .medium)
        messageLabel.textAlignment = .center
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        
        containerView.addSubview(activityIndicator)
        containerView.addSubview(messageLabel)
        view.addSubview(containerView)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: view.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            activityIndicator.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: containerView.centerYAnchor, constant: -20),
            
            messageLabel.topAnchor.constraint(equalTo: activityIndicator.bottomAnchor, constant: 16),
            messageLabel.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            messageLabel.leadingAnchor.constraint(greaterThanOrEqualTo: containerView.leadingAnchor, constant: 20),
            messageLabel.trailingAnchor.constraint(lessThanOrEqualTo: containerView.trailingAnchor, constant: -20)
        ])
        
        containerView.alpha = 0
        UIView.animate(withDuration: 0.3) {
            containerView.alpha = 1.0
        }
        
        loadingViews[view] = containerView
    }
    
    func hideLoading(from view: UIView) {
        guard let loadingView = loadingViews[view] else { return }
        
        UIView.animate(withDuration: 0.3, animations: {
            loadingView.alpha = 0
        }) { _ in
            loadingView.removeFromSuperview()
            self.loadingViews.removeValue(forKey: view)
        }
    }
}

