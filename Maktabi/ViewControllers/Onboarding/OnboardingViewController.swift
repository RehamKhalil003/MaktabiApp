//
//   UIColor+Extensions.swift.swift
//  Maktabi
//
//  Created by Reham Khalil on 26/12/2025.
//

import UIKit

class OnboardingViewController: UIViewController {
        
    private let scrollView = UIScrollView()
    private let pageControl = UIPageControl()
    private let nextButton = UIButton(type: .system)
    private let skipButton = UIButton(type: .system)
    private var pages: [OnboardingPage] = []
    private var currentPage = 0
    private var pageViews: [UIView] = []
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupPages()
        setupUI()
        setupGradientBackground()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            if self?.pageViews.isEmpty ?? true {
                self?.setupPageViews()
            }
            self?.animatePageEntrance(at: 0)
        }
    }
        
    private func setupPages() {
        pages = [
            OnboardingPage(
                title: "Welcome to Maktabi",
                description: "Transform your meeting room experience with intelligent control",
                imageName: "sparkles",
                accentColor: .maktabiGreen
            ),
            OnboardingPage(
                title: "Complete Control",
                description: "Manage lights, audio, microphone, and privacy glass seamlessly",
                imageName: "slider.horizontal.3",
                accentColor: .maktabiBlue
            ),
            OnboardingPage(
                title: "Drag & Display",
                description: "Simply drag source cards to the video wall for instant display",
                imageName: "rectangle.on.rectangle.angled",
                accentColor: .systemPurple
            ),
            OnboardingPage(
                title: "Save & Recall",
                description: "Create custom scenes for different meeting types",
                imageName: "square.stack.3d.up.fill",
                accentColor: .systemOrange
            )
        ]
    }
    
    private func setupGradientBackground() {
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = view.bounds
        gradientLayer.colors = [
            UIColor(red: 0.1, green: 0.1, blue: 0.15, alpha: 1.0).cgColor,
            UIColor(red: 0.05, green: 0.05, blue: 0.1, alpha: 1.0).cgColor
        ]
        gradientLayer.locations = [0.0, 1.0]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        view.layer.insertSublayer(gradientLayer, at: 0)
    }
    
    private func setupUI() {
        view.backgroundColor = .maktabiBackground
        
        skipButton.setTitle("Skip", for: .normal)
        skipButton.setTitleColor(.white.withAlphaComponent(0.7), for: .normal)
        skipButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        skipButton.addTarget(self, action: #selector(skipTapped), for: .touchUpInside)
        skipButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(skipButton)
        
        scrollView.isPagingEnabled = true
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.delegate = self
        scrollView.bounces = true
        scrollView.isScrollEnabled = true
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        pageControl.numberOfPages = pages.count
        pageControl.currentPage = 0
        pageControl.pageIndicatorTintColor = UIColor.white.withAlphaComponent(0.3)
        pageControl.currentPageIndicatorTintColor = .maktabiGreen
        pageControl.isUserInteractionEnabled = false
        pageControl.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(pageControl)
        
        nextButton.setTitle("Next", for: .normal)
        nextButton.backgroundColor = .maktabiGreen
        nextButton.setTitleColor(.black, for: .normal)
        nextButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .bold)
        nextButton.layer.cornerRadius = 16
        nextButton.layer.shadowColor = UIColor.maktabiGreen.cgColor
        nextButton.layer.shadowOffset = CGSize(width: 0, height: 8)
        nextButton.layer.shadowRadius = 16
        nextButton.layer.shadowOpacity = 0.4
        nextButton.addTarget(self, action: #selector(nextTapped), for: .touchUpInside)
        nextButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(nextButton)
        
        NSLayoutConstraint.activate([
            skipButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            skipButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),
            
            scrollView.topAnchor.constraint(equalTo: skipButton.bottomAnchor, constant: 20),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: pageControl.topAnchor, constant: -40),
            
            pageControl.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            pageControl.bottomAnchor.constraint(equalTo: nextButton.topAnchor, constant: -40),
            pageControl.heightAnchor.constraint(equalToConstant: 30),
            
            nextButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 50),
            nextButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -50),
            nextButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            nextButton.heightAnchor.constraint(equalToConstant: 56)
        ])
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        let pageWidth = view.bounds.width
        let pageHeight = scrollView.bounds.height
        
        scrollView.contentSize = CGSize(width: pageWidth * CGFloat(pages.count), height: pageHeight)
        
        for (index, pageView) in pageViews.enumerated() {
            pageView.frame = CGRect(
                x: CGFloat(index) * pageWidth,
                y: 0,
                width: pageWidth,
                height: pageHeight
            )
        }
    }
    
    private func setupPageViews() {
        let pageWidth = view.bounds.width
        let pageHeight = scrollView.bounds.height
        
        scrollView.contentSize = CGSize(width: pageWidth * CGFloat(pages.count), height: pageHeight)
        
        for (index, page) in pages.enumerated() {
            let pageView = createPageView(for: page, index: index)
            pageView.frame = CGRect(
                x: CGFloat(index) * pageWidth,
                y: 0,
                width: pageWidth,
                height: pageHeight
            )
            scrollView.addSubview(pageView)
            pageViews.append(pageView)
            
            pageView.alpha = 1.0
            preparePageForAnimation(pageView)
        }
    }
    
    private func createPageView(for page: OnboardingPage, index: Int) -> UIView {
        let containerView = UIView()
        
        let iconContainer = UIView()
        iconContainer.backgroundColor = page.accentColor.withAlphaComponent(0.15)
        iconContainer.layer.cornerRadius = 80
        iconContainer.layer.borderWidth = 3
        iconContainer.layer.borderColor = page.accentColor.withAlphaComponent(0.3).cgColor
        iconContainer.translatesAutoresizingMaskIntoConstraints = false
        iconContainer.tag = 50
        
        let imageView = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 80, weight: .regular)
        imageView.image = UIImage(systemName: page.imageName, withConfiguration: config)
        imageView.tintColor = page.accentColor
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.tag = 100
        iconContainer.addSubview(imageView)
        
        let titleLabel = UILabel()
        titleLabel.text = page.title
        titleLabel.font = .systemFont(ofSize: 36, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.tag = 200
        
        let descriptionLabel = UILabel()
        descriptionLabel.text = page.description
        descriptionLabel.font = .systemFont(ofSize: 18, weight: .regular)
        descriptionLabel.textColor = UIColor.white.withAlphaComponent(0.8)
        descriptionLabel.textAlignment = .center
        descriptionLabel.numberOfLines = 0
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionLabel.tag = 300
        
        containerView.addSubview(iconContainer)
        containerView.addSubview(titleLabel)
        containerView.addSubview(descriptionLabel)
        
        NSLayoutConstraint.activate([
            iconContainer.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            iconContainer.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 80),
            iconContainer.widthAnchor.constraint(equalToConstant: 160),
            iconContainer.heightAnchor.constraint(equalToConstant: 160),
            
            imageView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            imageView.widthAnchor.constraint(equalToConstant: 90),
            imageView.heightAnchor.constraint(equalToConstant: 90),
            
            titleLabel.topAnchor.constraint(equalTo: iconContainer.bottomAnchor, constant: 60),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 40),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -40),
            
            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),
            descriptionLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 50),
            descriptionLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -50)
        ])
        
        return containerView
    }
        
    private func preparePageForAnimation(_ pageView: UIView) {
        guard let iconContainer = pageView.viewWithTag(50),
              let imageView = pageView.viewWithTag(100) as? UIImageView,
              let titleLabel = pageView.viewWithTag(200) as? UILabel,
              let descriptionLabel = pageView.viewWithTag(300) as? UILabel else { return }
        
        iconContainer.alpha = 0
        iconContainer.transform = CGAffineTransform(scaleX: 0.3, y: 0.3)
        
        imageView.alpha = 0
        imageView.transform = CGAffineTransform(rotationAngle: -0.5)
        
        titleLabel.alpha = 0
        titleLabel.transform = CGAffineTransform(translationX: 0, y: 30)
        
        descriptionLabel.alpha = 0
        descriptionLabel.transform = CGAffineTransform(translationX: 0, y: 30)
    }
    
    private func animatePageEntrance(at index: Int) {
        guard index < pageViews.count else { return }
        
        let pageView = pageViews[index]
        guard let iconContainer = pageView.viewWithTag(50),
              let imageView = pageView.viewWithTag(100) as? UIImageView,
              let titleLabel = pageView.viewWithTag(200) as? UILabel,
              let descriptionLabel = pageView.viewWithTag(300) as? UILabel else { return }
        
        [iconContainer, imageView, titleLabel, descriptionLabel].forEach {
            $0.layer.removeAllAnimations()
        }
        
        iconContainer.alpha = 0
        iconContainer.transform = CGAffineTransform(scaleX: 0.3, y: 0.3)
        
        imageView.alpha = 0
        imageView.transform = CGAffineTransform(rotationAngle: -0.5)
        
        titleLabel.alpha = 0
        titleLabel.transform = CGAffineTransform(translationX: 0, y: 30)
        
        descriptionLabel.alpha = 0
        descriptionLabel.transform = CGAffineTransform(translationX: 0, y: 30)
        
        UIView.animate(
            withDuration: 0.8,
            delay: 0,
            usingSpringWithDamping: 0.6,
            initialSpringVelocity: 0.5,
            options: [.curveEaseOut, .allowUserInteraction]
        ) {
            iconContainer.alpha = 1.0
            iconContainer.transform = .identity
        }
        
        UIView.animate(
            withDuration: 1.0,
            delay: 0.2,
            usingSpringWithDamping: 0.7,
            initialSpringVelocity: 0.8,
            options: [.curveEaseOut, .allowUserInteraction]
        ) {
            imageView.alpha = 1.0
            imageView.transform = .identity
        }
        
        UIView.animate(
            withDuration: 0.7,
            delay: 0.4,
            usingSpringWithDamping: 0.8,
            initialSpringVelocity: 0.3,
            options: [.curveEaseOut, .allowUserInteraction]
        ) {
            titleLabel.alpha = 1.0
            titleLabel.transform = .identity
        }
        
        UIView.animate(
            withDuration: 0.7,
            delay: 0.5,
            usingSpringWithDamping: 0.8,
            initialSpringVelocity: 0.3,
            options: [.curveEaseOut, .allowUserInteraction]
        ) {
            descriptionLabel.alpha = 1.0
            descriptionLabel.transform = .identity
        } completion: { _ in
            self.startIconPulseAnimation(imageView)
        }
    }
    
    private func startIconPulseAnimation(_ imageView: UIImageView) {
        let pulseAnimation = CABasicAnimation(keyPath: "transform.scale")
        pulseAnimation.fromValue = 1.0
        pulseAnimation.toValue = 1.15
        pulseAnimation.duration = 2.0
        pulseAnimation.autoreverses = true
        pulseAnimation.repeatCount = .infinity
        pulseAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        imageView.layer.add(pulseAnimation, forKey: "pulse")
    }
    
    private func animatePageExit(_ pageView: UIView, completion: @escaping () -> Void) {
        UIView.animate(withDuration: 0.3, delay: 0, options: [.curveEaseIn]) {
            pageView.alpha = 0
            pageView.transform = CGAffineTransform(translationX: -100, y: 0)
        } completion: { _ in
            completion()
        }
    }
        
    @objc private func nextTapped() {
        HapticManager.shared.medium()
        SoundManager.shared.play(.tap)
        
        UIView.animate(withDuration: 0.1, animations: {
            self.nextButton.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                self.nextButton.transform = .identity
            }
        }
        
        if currentPage < pages.count - 1 {
            goToNextPage()
        } else {
            completeOnboarding()
        }
    }
    
    @objc private func skipTapped() {
        HapticManager.shared.light()
        SoundManager.shared.play(.tap)
        completeOnboarding()
    }
    
    private func goToNextPage() {
        let nextPage = currentPage + 1
        
        if nextPage < pageViews.count {
            pageViews[nextPage].alpha = 1.0
            preparePageForAnimation(pageViews[nextPage])
        }
        
        let offset = CGPoint(x: CGFloat(nextPage) * view.bounds.width, y: 0)
        scrollView.setContentOffset(offset, animated: true)
        
        currentPage = nextPage
        pageControl.currentPage = nextPage
        
        if nextPage == pages.count - 1 {
            UIView.animate(withDuration: 0.3) {
                self.nextButton.setTitle("Get Started", for: .normal)
                self.nextButton.backgroundColor = .maktabiGreen
                self.nextButton.transform = CGAffineTransform(scaleX: 1.05, y: 1.05)
            } completion: { _ in
                UIView.animate(withDuration: 0.2) {
                    self.nextButton.transform = .identity
                }
            }
            
            UIView.animate(withDuration: 0.3) {
                self.skipButton.alpha = 0
            }
        }
    }
    
    private func completeOnboarding() {
        HapticManager.shared.success()
        SoundManager.shared.play(.success)
        
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
        
        UIView.animate(withDuration: 0.5, delay: 0, options: .curveEaseInOut, animations: {
            self.view.alpha = 0
            self.view.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }) { _ in
            self.transitionToMainApp()
        }
    }
    
    private func transitionToMainApp() {
        let mainVC = BaseViewController()
        
        if let windowScene = view.window?.windowScene,
           let window = windowScene.windows.first {
            
            UIView.transition(with: window, duration: 0.5, options: .transitionCrossDissolve) {
                window.rootViewController = mainVC
            } completion: { _ in
                window.makeKeyAndVisible()
            }
        }
    }
}

extension OnboardingViewController: UIScrollViewDelegate {
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let pageWidth = scrollView.bounds.width
        guard pageWidth > 0 else { return }
        
        let page = Int((scrollView.contentOffset.x + pageWidth / 2) / pageWidth)
        
        if page != currentPage && page >= 0 && page < pages.count {
            currentPage = page
            pageControl.currentPage = page
            
            if page == pages.count - 1 {
                nextButton.setTitle("Get Started", for: .normal)
                UIView.animate(withDuration: 0.3) {
                    self.skipButton.alpha = 0
                }
            } else {
                nextButton.setTitle("Next", for: .normal)
                UIView.animate(withDuration: 0.3) {
                    self.skipButton.alpha = 1.0
                }
            }
        }
    }
    
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        scrollView.isScrollEnabled = true
    }
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            guard let self = self else { return }
            if self.currentPage < self.pageViews.count {
                self.pageViews[self.currentPage].alpha = 1.0
                self.animatePageEntrance(at: self.currentPage)
            }
        }
    }
    
    func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            guard let self = self else { return }
            if self.currentPage < self.pageViews.count {
                self.pageViews[self.currentPage].alpha = 1.0
                self.animatePageEntrance(at: self.currentPage)
            }
        }
    }
}

struct OnboardingPage {
    let title: String
    let description: String
    let imageName: String
    let accentColor: UIColor
}
