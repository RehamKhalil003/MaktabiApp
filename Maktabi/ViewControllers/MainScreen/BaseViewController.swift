//
//  BaseViewController.swift
//  Maktabi
//
//  Created by Reham Khalil on 26/12/2025.
//

import UIKit

class BaseViewController: UIViewController {
    private var sidebarVC: SidebarViewController!
    private var videoWallVC: VideoWallViewController!
    private var sourcesVC: SourcesViewController!
    private let sidebarContainer = UIView()
    private let videoWallContainer = UIView()
    private let sourcesContainer = UIView()
    

    private var currentConstraints: [NSLayoutConstraint] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupChildViewControllers()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateLayoutForOrientation(size: view.bounds.size)
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return [.landscapeLeft, .landscapeRight, .portrait]
    }
    
    override var shouldAutorotate: Bool {
        return true
    }
    
    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        
        coordinator.animate(alongsideTransition: { _ in
            self.updateLayoutForOrientation(size: size)
            self.view.layoutIfNeeded()
        })
    }
    
    private func setupUI() {
        view.backgroundColor = .maktabiBackground
        setupContainers()
    }
    
    private func setupContainers() {
        view.addSubview(sidebarContainer)
        view.addSubview(videoWallContainer)
        view.addSubview(sourcesContainer)
        
        sidebarContainer.translatesAutoresizingMaskIntoConstraints = false
        videoWallContainer.translatesAutoresizingMaskIntoConstraints = false
        sourcesContainer.translatesAutoresizingMaskIntoConstraints = false
        
        sidebarContainer.backgroundColor = UIColor.maktabiCard.withAlphaComponent(0.3)
        videoWallContainer.backgroundColor = UIColor.maktabiBackground
        sourcesContainer.backgroundColor = UIColor.maktabiCard.withAlphaComponent(0.3)
    }
    
    func updateLayoutForOrientation(size: CGSize) {
        let isPortrait = size.height > size.width
        
        if isPortrait {
            setupPortraitLayout()
        } else {
            setupLandscapeLayout()
        }
    }
    
    func setupLandscapeLayout() {
        NSLayoutConstraint.deactivate(currentConstraints)
        currentConstraints.removeAll()
        
        currentConstraints.append(contentsOf: [
            sidebarContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            sidebarContainer.topAnchor.constraint(equalTo: view.topAnchor),
            sidebarContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            sidebarContainer.widthAnchor.constraint(equalToConstant: 350),
            
            videoWallContainer.leadingAnchor.constraint(equalTo: sidebarContainer.trailingAnchor),
            videoWallContainer.topAnchor.constraint(equalTo: view.topAnchor),
            videoWallContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            videoWallContainer.bottomAnchor.constraint(equalTo: sourcesContainer.topAnchor),
            
            sourcesContainer.leadingAnchor.constraint(equalTo: sidebarContainer.trailingAnchor),
            sourcesContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            sourcesContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            sourcesContainer.heightAnchor.constraint(equalToConstant: 180)
        ])
        
        NSLayoutConstraint.activate(currentConstraints)
        
        sidebarVC?.switchToVerticalLayout()
    }
    
    func setupPortraitLayout() {
        NSLayoutConstraint.deactivate(currentConstraints)
        currentConstraints.removeAll()
        
        currentConstraints.append(contentsOf: [
            sidebarContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            sidebarContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            sidebarContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            sidebarContainer.heightAnchor.constraint(equalToConstant: 220),
            
            videoWallContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            videoWallContainer.topAnchor.constraint(equalTo: sidebarContainer.bottomAnchor, constant: 8),
            videoWallContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            videoWallContainer.bottomAnchor.constraint(equalTo: sourcesContainer.topAnchor, constant: -8),
            
            sourcesContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            sourcesContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            sourcesContainer.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            sourcesContainer.heightAnchor.constraint(equalToConstant: 160)
        ])
        
        NSLayoutConstraint.activate(currentConstraints)
        
        sidebarVC?.switchToHorizontalLayout()
    }
    
    private func setupChildViewControllers() {
        sidebarVC = SidebarViewController()
        addChildViewController(sidebarVC, to: sidebarContainer)
        
        videoWallVC = VideoWallViewController()
        addChildViewController(videoWallVC, to: videoWallContainer)
        
        sidebarVC.delegate = videoWallVC
        
        sourcesVC = SourcesViewController()
        addChildViewController(sourcesVC, to: sourcesContainer)
    }
    
    private func addChildViewController(_ childVC: UIViewController, to containerView: UIView) {
        addChild(childVC)
        
        containerView.addSubview(childVC.view)
        
        childVC.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            childVC.view.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            childVC.view.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            childVC.view.topAnchor.constraint(equalTo: containerView.topAnchor),
            childVC.view.bottomAnchor.constraint(equalTo: containerView.bottomAnchor)
        ])
        
        childVC.didMove(toParent: self)
    }
}
