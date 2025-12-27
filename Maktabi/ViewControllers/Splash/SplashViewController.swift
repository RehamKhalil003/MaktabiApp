//
//  SplashViewController.swift
//  Maktabi
//
//  Created by Reham Khalil on 26/12/2025.
//

import UIKit

class SplashViewController: UIViewController {
    private let logoLabel = UILabel()
    private let techLabel = UILabel()
    private let arrowLabel = UILabel()
    private let containerView = UIView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        startAnimations()
    }
    
    private func setupUI() {
        view.backgroundColor = .maktabiBackground
        
        containerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(containerView)
        
        logoLabel.text = "Maktabi"
        logoLabel.font = .systemFont(ofSize: 64, weight: .bold)
        logoLabel.textColor = .white
        logoLabel.textAlignment = .center
        logoLabel.alpha = 0
        logoLabel.translatesAutoresizingMaskIntoConstraints = false
        
        techLabel.text = "Tech"
        techLabel.font = .systemFont(ofSize: 32, weight: .medium)
        techLabel.textColor = UIColor(red: 0.0, green: 1.0, blue: 0.0, alpha: 1.0)
        techLabel.textAlignment = .center
        techLabel.alpha = 0
        techLabel.translatesAutoresizingMaskIntoConstraints = false
        
        arrowLabel.text = "▶"
        arrowLabel.font = .systemFont(ofSize: 48, weight: .bold)
        arrowLabel.textColor = UIColor(red: 0.0, green: 1.0, blue: 0.0, alpha: 1.0)
        arrowLabel.textAlignment = .center
        arrowLabel.alpha = 0
        arrowLabel.translatesAutoresizingMaskIntoConstraints = false
        
        containerView.addSubview(logoLabel)
        containerView.addSubview(techLabel)
        containerView.addSubview(arrowLabel)
        
        NSLayoutConstraint.activate([
            containerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            containerView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            logoLabel.topAnchor.constraint(equalTo: containerView.topAnchor),
            logoLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            logoLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            
            techLabel.topAnchor.constraint(equalTo: logoLabel.bottomAnchor, constant: 8),
            techLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            techLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            
            arrowLabel.topAnchor.constraint(equalTo: techLabel.bottomAnchor, constant: 16),
            arrowLabel.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            arrowLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor)
        ])
    }
    
    private func startAnimations() {
        UIView.animate(withDuration: 0.8, delay: 0.2, options: .curveEaseOut, animations: {
            self.logoLabel.alpha = 1.0
            self.logoLabel.transform = CGAffineTransform(scaleX: 1.0, y: 1.0)
        }) { _ in
            UIView.animate(withDuration: 0.6, delay: 0.1, options: .curveEaseOut, animations: {
                self.techLabel.alpha = 1.0
                self.techLabel.transform = CGAffineTransform(scaleX: 1.0, y: 1.0)
            }) { _ in
                UIView.animate(withDuration: 0.5, delay: 0.1, options: .curveEaseOut, animations: {
                    self.arrowLabel.alpha = 1.0
                    self.arrowLabel.transform = CGAffineTransform(scaleX: 1.0, y: 1.0)
                }) { _ in
                    self.animateArrow()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        self.transitionToMainApp()
                    }
                }
            }
        }
        
        logoLabel.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
        techLabel.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
        arrowLabel.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
    }
    
    private func animateArrow() {
        UIView.animate(withDuration: 0.6, delay: 0, options: [.repeat, .autoreverse, .curveEaseInOut], animations: {
            self.arrowLabel.transform = CGAffineTransform(scaleX: 1.0, y: 1.0).translatedBy(x: 10, y: 0)
        })
    }
    
    private func transitionToMainApp() {
        let hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
        
        UIView.animate(withDuration: 0.5, animations: {
            self.view.alpha = 0.0
        }) { _ in
            if let windowScene = self.view.window?.windowScene {
                if let window = windowScene.windows.first {
                    if hasCompletedOnboarding {
                        let mainVC = BaseViewController()
                        window.rootViewController = mainVC
                    } else {
                        let onboardingVC = OnboardingViewController()
                        window.rootViewController = onboardingVC
                    }
                    window.makeKeyAndVisible()
                    
                    UIView.animate(withDuration: 0.3) {
                        window.alpha = 1.0
                    }
                }
            }
        }
    }
}
