//
//  GTJoinConversationWithCodeVC.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 06/12/22.
//

import UIKit

protocol GTJoinConversationWithCodeVCDelegate {
    func dismissGTJoinConversationWithCodeVC(_ dismiss: Bool, _ conversationcode: String)
}

class GTJoinConversationWithCodeVC: UIViewController, UITextFieldDelegate, OTPDelegate {
    
    var delegate: GTJoinConversationWithCodeVCDelegate?
    
    let defaultLocalizer = LocalizeUtilsGT.defaultLocalizer
    private var lastKeyboardOffset: CGFloat = 0.0
    
    // Constants
    let defaultHeight: CGFloat = 310
    let dismissibleHeight: CGFloat = 200
    let maximumContainerHeight: CGFloat = 310
    // keep current new height, initial is default height
    private var currentContainerHeight: CGFloat = 310
    
    // Dynamic container constraint
    private var containerViewHeightConstraint: NSLayoutConstraint?
    private var containerViewBottomConstraint: NSLayoutConstraint?
    
    private var changeCoversationCode = false
    private var coversationCode:String = ""
    
    private var conversationViewModel = ConversationViewModel()
    
    private var otpStackView = OTPStackViewGT()
    
    private lazy var containerView: UIView = {
        let view = UIView()
        view.clipsToBounds = true
        view.backgroundColor = UIColor(hex: "#FFFFFF")!
        view.layer.cornerRadius = 20.0
        view.layer.shadowColor = UIColor.gray.cgColor
        view.layer.shadowOffset = CGSize(width: 0.0, height: 0.0)
        view.layer.shadowRadius = 10.0
        view.layer.shadowOpacity = 0.1
        return view
    }()
    
    let maxDimmedAlpha: CGFloat = 0.6
    lazy var dimmedView: UIView = {
        let view = UIView()
        view.backgroundColor = .black
        view.alpha = maxDimmedAlpha
        return view
    }()
    
    private lazy var titleImageViewGT: UIImageView = {
        let view = UIImageView()
        view.image = UIImage(named: "img_jointconv_header")?.withRenderingMode(.alwaysOriginal)
        view.contentMode = .scaleAspectFit
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var labelTitleGT: UILabel = {
        let view = UILabel()
        view.text = self.defaultLocalizer.stringForKey(key: "titleLabel")
        view.textColor = UIColor(hex: getContentColorGT())
        view.textAlignment = .center
        view.font = UIFont.preferredFont(forTextStyle: .title3).boldFont()
        view.adjustsFontForContentSizeCategory = false
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var labelSubTitleGT: UILabel = {
        let view = UILabel()
        view.text = self.defaultLocalizer.stringForKey(key: "subTitleLabel")
        view.textColor = UIColor(hex: getContentColorGT())
        view.textAlignment = .center
        view.numberOfLines = 5
        view.lineBreakMode = .byWordWrapping
        view.font = UIFont.preferredFont(forTextStyle: .body)
        view.adjustsFontForContentSizeCategory = false
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var labelInvalidConversationCodeGT: UILabel = {
        let view = UILabel()
        view.text = self.defaultLocalizer.stringForKey(key: "invalidConversationCode")
        view.isHidden = true
        view.textColor = UIColor(hex: "#FF3B30")
        view.textAlignment = .center
        view.font = UIFont.preferredFont(forTextStyle: .body)
        view.adjustsFontForContentSizeCategory = false
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var buttonJoinWithQRCodeGT: UIButton = {
        let view = UIButton(type: .system)
        view.backgroundColor = UIColor.clear
        view.tintColor = UIColor(hex: "#2F36EE")
        view.setTitle(self.defaultLocalizer.stringForKey(key: "joinWithQRCodeLabel"), for: .normal)
        view.setTitleColor(UIColor(hex: "#2F36EE"), for: .normal)
        view.titleLabel?.textAlignment = .center
        view.titleLabel?.font = UIFont.preferredFont(forTextStyle: .body)
        view.titleLabel?.adjustsFontForContentSizeCategory = false
        view.addTarget(self, action: #selector(buttonJoinWithQRCodeGTTapped), for: .touchUpInside)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var containerStackViewJoinConv: UIStackView = {
        let view = UIStackView(arrangedSubviews: [titleImageViewGT, labelTitleGT, labelSubTitleGT, labelInvalidConversationCodeGT])
        view.axis = .vertical
        view.spacing = 10.0
        view.backgroundColor = UIColor(hex: "#FFFFFF")!
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var containerViewTextField: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hex: "#FFFFFF")!
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        containerView.isHidden = false
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        animateShowDimmedViewJoinConversationVC()
        animatePresentContainerJoinConversationVC()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShowJoinConversation), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHideJoinConversationVC), name: UIResponder.keyboardWillHideNotification, object: nil)
        
        setupConstraintsJoinConversationVC()
        
        // tap gesture on dimmed view to dismiss
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.closeJoinConversationVCDimmedView))
        dimmedView.addGestureRecognizer(tapGesture)
        
        setupPanGestureJoinConvVC()
    }
    
    func setupConstraintsJoinConversationVC() {
        view.addSubview(dimmedView)
        view.addSubview(containerView)
        dimmedView.translatesAutoresizingMaskIntoConstraints = false
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(containerStackViewJoinConv)
        containerView.addSubview(containerViewTextField)
        containerViewTextField.addSubview(otpStackView)
        containerView.addSubview(buttonJoinWithQRCodeGT)
        
        otpStackView.delegate = self
        
        NSLayoutConstraint.activate([
            // set dimmedView edges to superview
            dimmedView.topAnchor.constraint(equalTo: view.topAnchor),
            dimmedView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: 0),
            dimmedView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            dimmedView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            containerView.widthAnchor.constraint(equalToConstant: view.bounds.width-40),
            containerView.heightAnchor.constraint(equalToConstant: 310),
            containerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            containerView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            containerStackViewJoinConv.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 20),
            containerStackViewJoinConv.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            containerStackViewJoinConv.widthAnchor.constraint(equalToConstant: view.bounds.width-60),
            
            containerViewTextField.topAnchor.constraint(equalTo: containerStackViewJoinConv.bottomAnchor, constant: 20),
            containerViewTextField.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            containerViewTextField.widthAnchor.constraint(equalToConstant: 290),
            containerViewTextField.heightAnchor.constraint(equalToConstant: 60),
            
            buttonJoinWithQRCodeGT.topAnchor.constraint(equalTo: containerViewTextField.bottomAnchor, constant: 10.0),
            buttonJoinWithQRCodeGT.centerXAnchor.constraint(equalTo: containerView.centerXAnchor)
        ])
        
        // Set dynamic constraints
        // First, set container to default height
        // after panning, the height can expand
        containerViewHeightConstraint = containerView.heightAnchor.constraint(equalToConstant: defaultHeight)
        
        // By setting the height to default height, the container will be hide below the bottom anchor view
        // Later, will bring it up by set it to 0
        // set the constant to default height to bring it down again
        //containerViewBottomConstraint = containerView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: defaultHeight)
        // Activate constraints
        containerViewHeightConstraint?.isActive = true
        //containerViewBottomConstraint?.isActive = true
    }
    
    func setupPanGestureJoinConvVC() {
        // add pan gesture recognizer to the view controller's view (the whole screen)
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(self.handlePanGestureJoinConversationVC(gesture:)))
        // change to false to immediately listen on gesture movement
        panGesture.delaysTouchesBegan = false
        panGesture.delaysTouchesEnded = false
        view.addGestureRecognizer(panGesture)
    }
    
    // MARK: Pan gesture handler
    @objc func handlePanGestureJoinConversationVC(gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: view)
        // Drag to top will be minus value and vice versa
        
        // Get drag direction
        let isDraggingDown = translation.y > 0
        
        // New height is based on value of dragging plus current container height
        let newHeight = currentContainerHeight - translation.y
        
        // Handle based on gesture state
        switch gesture.state {
        case .changed:
            // This state will occur when user is dragging
            if newHeight < maximumContainerHeight {
                // Keep updating the height constraint
                containerViewHeightConstraint?.constant = newHeight
                // refresh layout
                view.layoutIfNeeded()
            }
        case .ended:
            // This happens when user stop drag,
            // so we will get the last height of container
            
            // Condition 1: If new height is below min, dismiss controller
            if newHeight < dismissibleHeight {
                self.animateDismissViewJoinConversation()
            }
            else if newHeight < defaultHeight {
                // Condition 2: If new height is below default, animate back to default
                animateContainerHeightJoinConversationVC(defaultHeight)
            }
            else if newHeight < maximumContainerHeight && isDraggingDown {
                // Condition 3: If new height is below max and going down, set to default height
                animateContainerHeightJoinConversationVC(defaultHeight)
            }
            else if newHeight > defaultHeight && !isDraggingDown {
                // Condition 4: If new height is below max and going up, set to max height at top
                animateContainerHeightJoinConversationVC(maximumContainerHeight)
            }
        default:
            break
        }
    }
    
    @objc func closeJoinConversationVCDimmedView() {
        animateDismissViewJoinConversation()
    }
    
    @objc func buttonJoinWithQRCodeGTTapped(_ sender: UIButton) {
        
        weak var pvc = self.parent
        pvc?.self.removeTopChildViewController()
        self.dismiss(animated: false, completion: {
            let vc = GTJoinConversationWithQRCodeVC()
            vc.delegate = self
            vc.modalPresentationStyle = .overCurrentContext
            pvc?.present(vc, animated: true)
        })
    }
    
    func animateContainerHeightJoinConversationVC(_ height: CGFloat) {
        UIView.animate(withDuration: 0.4) {
            // Update container height
            self.containerViewHeightConstraint?.constant = height
            // Call this to trigger refresh constraint
            self.view.layoutIfNeeded()
        }
        // Save current height
        currentContainerHeight = height
    }
    
    // MARK: Present and dismiss animation
    func animatePresentContainerJoinConversationVC() {
        // update bottom constraint in animation block
        UIView.animate(withDuration: 0.3) {
            self.containerViewBottomConstraint?.constant = 0
            // call this to trigger refresh constraint
            self.view.layoutIfNeeded()
        }
    }
    
    func animateShowDimmedViewJoinConversationVC() {
        dimmedView.alpha = 0
        UIView.animate(withDuration: 0.4) {
            self.dimmedView.alpha = self.maxDimmedAlpha
        }
    }
    
    func animateDismissViewJoinConversation() {
        // hide blur view
        dimmedView.alpha = maxDimmedAlpha
        UIView.animate(withDuration: 0.4) {
            self.dimmedView.alpha = 0
        } completion: { _ in
            // once done, dismiss without animation
            //self.dismiss(animated: false)
            self.removeFromParentViewController()
        }
        // hide main view by updating bottom constraint in animation block
        UIView.animate(withDuration: 0.3) {
            self.containerViewBottomConstraint?.constant = self.defaultHeight
            // call this to trigger refresh constraint
            self.view.layoutIfNeeded()
        }
    }
    
    @objc func keyboardWillShowJoinConversation(notification: NSNotification) {
        
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            if view.frame.origin.y == 0 {
                self.view.frame.origin.y -= (keyboardSize.height-getViewRelativeHeight(275.0))
            }
        }
    }

    @objc func keyboardWillHideJoinConversationVC(notification: NSNotification) {
        if view.frame.origin.y != 0 {
            self.view.frame.origin.y = 0
        }
    }
    
    func didChangeValidityGT(isValid: Bool) {
        
        let enteredcode = otpStackView.getOneTimePass()
        
        if enteredcode.count == 5 {
            
            self.coversationCode = enteredcode
            
            self.conversationViewModel.getConversationUsersByConversationCode(convCode: self.coversationCode) { conversations in
                
                guard let conversations = conversations else { return }
                
                if !conversations.isEmpty {
                    
                    setConversationCodeGT(conversationCode: self.coversationCode)
                    self.labelInvalidConversationCodeGT.isHidden = true
                    self.removeFromParentViewController()
                    self.delegate?.dismissGTJoinConversationWithCodeVC(true, self.coversationCode)
                } else {
                    self.labelInvalidConversationCodeGT.isHidden = false
                }
            }
        }
    }
}

extension GTJoinConversationWithCodeVC: GTJoinConversationWithQRCodeVCDelegate {
    
    func dismissGTJoinConversationWithQRCodeVC(_ dismiss: Bool, _ conversationcode: String) {
        
        setConversationCodeGT(conversationCode: conversationcode)
        self.delegate?.dismissGTJoinConversationWithCodeVC(true, conversationcode)
    }
}
