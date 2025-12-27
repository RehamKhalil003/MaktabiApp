//
//  SourcesViewController.swift
//  Maktabi
//
//  Created by Reham Khalil on 26/12/2025.
//

import UIKit

class SourcesViewController: UIViewController {
    private let collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumInteritemSpacing = 16
        layout.minimumLineSpacing = 16
        layout.sectionInset = UIEdgeInsets(top: 16, left: 24, bottom: 16, right: 24)
        
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.showsHorizontalScrollIndicator = true
        cv.isScrollEnabled = true
        return cv
    }()
    
    private let sources: [(name: String, imageName: String)] = [
        ("HDMI Cable", "cable.connector"),
        ("Clickshare", "rectangle.on.rectangle"),
        ("Apple TV", "applelogo"),
        ("MTR", "video.fill")
    ]
    
    private var sourceStates: [Bool] = [false, false, false, false]
    private var selectedSourceIndex: Int? = nil
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupNotifications()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        collectionView.collectionViewLayout.invalidateLayout()
    }
    
    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        
        coordinator.animate(alongsideTransition: { _ in
            self.collectionView.collectionViewLayout.invalidateLayout()
            self.view.layoutIfNeeded()
        })
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    private func setupNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(audioSourceSelected(_:)),
            name: NSNotification.Name("DidSelectAudioSource"),
            object: nil
        )
    }
    
    @objc private func audioSourceSelected(_ notification: Notification) {
        guard let sourceName = notification.userInfo?["sourceName"] as? String else { return }
        
        if sourceName == "No Active Window" {
            selectedSourceIndex = nil
            
            for i in 0..<sourceStates.count {
                sourceStates[i] = false
            }
            
            collectionView.reloadData()
            
            DispatchQueue.main.async {
                for i in 0..<self.sources.count {
                    if let cell = self.collectionView.cellForItem(at: IndexPath(item: i, section: 0)) as? SourceCell {
                        cell.updateDragCapability(isEnabled: false)
                        cell.updateToggleGlow(isOn: false)
                        cell.toggleSwitch.setOn(false, animated: true)
                        self.removeGlowEffect(from: cell)
                        
                        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseInOut, animations: {
                            cell.contentView.alpha = 1.0
                        })
                    }
                }
            }
            return
        }
        
        guard let index = sources.firstIndex(where: { $0.name == sourceName }) else {
            return
        }
        
        let previousIndex = selectedSourceIndex
        
        for i in 0..<sourceStates.count {
            sourceStates[i] = false
        }
        
        sourceStates[index] = true
        selectedSourceIndex = index
        
        collectionView.reloadData()
        
        DispatchQueue.main.async {
            for i in 0..<self.sources.count {
                if let cell = self.collectionView.cellForItem(at: IndexPath(item: i, section: 0)) as? SourceCell {
                    if i == index {
                        cell.updateDragCapability(isEnabled: true)
                        cell.updateToggleGlow(isOn: true)
                        cell.toggleSwitch.setOn(true, animated: true)
                        self.addGlowEffect(to: cell)
                        
                        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseInOut, animations: {
                            cell.contentView.alpha = 1.0
                        })
                    } else {
                        cell.updateDragCapability(isEnabled: false)
                        cell.updateToggleGlow(isOn: false)
                        cell.toggleSwitch.setOn(false, animated: true)
                        self.removeGlowEffect(from: cell)
                        
                        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseInOut, animations: {
                            cell.contentView.alpha = 1.0
                            cell.contentView.backgroundColor = UIColor(white: 0.25, alpha: 1.0)
                        })
                    }
                }
            }
        }
    }
    
    private func addGlowEffect(to cell: SourceCell) {
        cell.addSelectionGlow()
    }
    
    private func removeGlowEffect(from cell: SourceCell) {
        cell.removeSelectionGlow()
    }
    
    private func setupUI() {
        view.backgroundColor = .black
        setupCollectionView()
    }
    
    private func setupCollectionView() {
        view.addSubview(collectionView)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(SourceCell.self, forCellWithReuseIdentifier: "SourceCell")
        
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
}

extension SourcesViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return sources.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "SourceCell", for: indexPath) as! SourceCell
        let source = sources[indexPath.item]
        let isOn = sourceStates[indexPath.item]
        
        cell.configure(name: source.name, imageName: source.imageName, isOn: isOn)
        cell.toggleSwitch.tag = indexPath.item
        
        cell.toggleSwitch.removeTarget(nil, action: nil, for: .allEvents)
        cell.toggleSwitch.addTarget(self, action: #selector(toggleChanged(_:)), for: .valueChanged)
        cell.delegate = self
        
        cell.removeSelectionGlow()
        cell.contentView.alpha = 1.0
        cell.contentView.backgroundColor = UIColor(white: 0.25, alpha: 1.0)
        cell.contentView.layer.borderWidth = 1.5
        cell.contentView.layer.borderColor = UIColor.white.withAlphaComponent(0.15).cgColor
        cell.contentView.layer.shadowColor = UIColor.black.cgColor
        cell.contentView.layer.shadowOffset = CGSize(width: 0, height: 4)
        cell.contentView.layer.shadowRadius = 10
        cell.contentView.layer.shadowOpacity = 0.6
        cell.contentView.transform = .identity
        
        return cell
    }
    
    @objc private func toggleChanged(_ sender: UISwitch) {
        let index = sender.tag
        sourceStates[index] = sender.isOn
        
        if let cell = collectionView.cellForItem(at: IndexPath(item: index, section: 0)) as? SourceCell {
            cell.updateDragCapability(isEnabled: sender.isOn)
            cell.updateToggleGlow(isOn: sender.isOn)
        }
        
        if sender.isOn {
            let sourceName = sources[index].name
            NotificationCenter.default.post(
                name: NSNotification.Name("DidToggleSource"),
                object: nil,
                userInfo: ["sourceName": sourceName, "isOn": true]
            )
        } else {
            NotificationCenter.default.post(
                name: NSNotification.Name("DidToggleSource"),
                object: nil,
                userInfo: ["sourceName": sources[index].name, "isOn": false]
            )
        }
        
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let cardWidth: CGFloat = 200
        let cardHeight: CGFloat = 140
        
        return CGSize(width: cardWidth, height: cardHeight)
    }
}

extension SourcesViewController: SourceCellDelegate {
    func sourceCell(_ cell: SourceCell, didRequestDragFor source: (name: String, imageName: String)) {
    }
}
