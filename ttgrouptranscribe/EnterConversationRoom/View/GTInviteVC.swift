//
//  GTInviteVC.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 07/12/22.
//

import UIKit

protocol GTInviteVCDelegate {
    func showHideBottomActionButtons()
}

class GTInviteVC: UIViewController {
    
    var delegate: GTInviteVCDelegate?
    
    let defaultLocalizer = LocalizeUtilsGT.defaultLocalizer
    
    let defaultHeight: CGFloat = 430
    let dismissibleHeight: CGFloat = 200
    let maximumContainerHeight: CGFloat = UIScreen.main.bounds.height - 100
    // keep current new height, initial is default height
    private var currentContainerHeight: CGFloat = 430
    
    // Dynamic container constraint
    private var containerViewHeightConstraint: NSLayoutConstraint?
    private var containerViewBottomConstraint: NSLayoutConstraint?
    
    private lazy var QRCodeContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.clipsToBounds = true
        view.layer.cornerRadius = 16
        view.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        return view
    }()
    
    let maxDimmedAlpha: CGFloat = 0.6
    lazy var dimmedView: UIView = {
        let view = UIView()
        view.backgroundColor = .black
        view.alpha = maxDimmedAlpha
        return view
    }()
    
    private lazy var expandViewGT: UIImageView = {
        let view = UIImageView()
        view.image = UIImage(named: "img_expand")
        view.contentMode = .scaleAspectFit
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var QRCodeImageViewGT: UIImageView = {
        let view = UIImageView()
        view.contentMode = .scaleAspectFit
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var labelTextCodeGT: UILabel = {
        let view = UILabel()
        view.textColor = UIColor(hex: "#A12EE8")
        view.textAlignment = .center
        view.font = UIFont.preferredFont(forTextStyle: .largeTitle).boldFont()
        view.adjustsFontForContentSizeCategory = false
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isUserInteractionEnabled = true
        return view
    }()
    
    private lazy var labelScanQRCodeTitleGT: UILabel = {
        let view = UILabel()
        view.text = self.defaultLocalizer.stringForKey(key: "scanQRCodeTitle")
        view.textColor = UIColor(hex: "#000000")
        view.textAlignment = .center
        view.font = UIFont.preferredFont(forTextStyle: .body).boldFont()
        view.adjustsFontForContentSizeCategory = false
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var labelScanQRCodeSubTitleGT: UILabel = {
        let view = UILabel()
        view.text = self.defaultLocalizer.stringForKey(key: "scanQRCodeSubTitle")
        view.textColor = UIColor(hex: getContentColorGT())
        view.textAlignment = .center
        view.numberOfLines = 2
        view.font = UIFont.preferredFont(forTextStyle: .body)
        view.adjustsFontForContentSizeCategory = false
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        animateShowDimmedViewInviteVC()
        animatePresentContainerInviteVC()
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        
        let QRCodeImage = generateQRCodeInviteVC(from: getConversationCodeGT())
        QRCodeImageViewGT.image = QRCodeImage
        labelTextCodeGT.text = getConversationCodeGT()
        
        setupConstraintsInviteVC()
        
        let tapGestureTextCode = UITapGestureRecognizer(target: self, action: #selector(self.labelTextCodeGTTapped))
        labelTextCodeGT.addGestureRecognizer(tapGestureTextCode)
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.closeActionInviteVCDimmedView))
        dimmedView.addGestureRecognizer(tapGesture)
        
        setupPanGestureInviteVC()
    }
    
    func setupConstraintsInviteVC() {
        
        view.addSubview(dimmedView)
        view.addSubview(QRCodeContainerView)
        dimmedView.translatesAutoresizingMaskIntoConstraints = false
        QRCodeContainerView.translatesAutoresizingMaskIntoConstraints = false
        QRCodeContainerView.addSubview(expandViewGT)
        QRCodeContainerView.addSubview(labelScanQRCodeTitleGT)
        QRCodeContainerView.addSubview(QRCodeImageViewGT)
        QRCodeContainerView.addSubview(labelTextCodeGT)
        QRCodeContainerView.addSubview(labelScanQRCodeSubTitleGT)
        
        NSLayoutConstraint.activate([
            
            dimmedView.topAnchor.constraint(equalTo: view.topAnchor),
            dimmedView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: 0),
            dimmedView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            dimmedView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            QRCodeContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            QRCodeContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            QRCodeContainerView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: 0),
            
            expandViewGT.centerXAnchor.constraint(equalTo: QRCodeContainerView.centerXAnchor),
            expandViewGT.topAnchor.constraint(equalTo: QRCodeContainerView.topAnchor, constant: 5.0),
            
            labelScanQRCodeTitleGT.topAnchor.constraint(equalTo: expandViewGT.bottomAnchor, constant: 20.0),
            labelScanQRCodeTitleGT.leftAnchor.constraint(equalTo: QRCodeContainerView.leftAnchor, constant: 20.0),
            labelScanQRCodeTitleGT.rightAnchor.constraint(equalTo: QRCodeContainerView.rightAnchor, constant: -20.0),
            labelScanQRCodeTitleGT.centerXAnchor.constraint(equalTo: QRCodeContainerView.centerXAnchor),
            
            QRCodeImageViewGT.topAnchor.constraint(equalTo: labelScanQRCodeTitleGT.bottomAnchor, constant: 20.0),
            QRCodeImageViewGT.centerXAnchor.constraint(equalTo: QRCodeContainerView.centerXAnchor),
            QRCodeImageViewGT.widthAnchor.constraint(equalToConstant: 230.0),
            QRCodeImageViewGT.heightAnchor.constraint(equalToConstant: 230.0),
            
            labelTextCodeGT.topAnchor.constraint(equalTo: QRCodeImageViewGT.bottomAnchor, constant: 20.0),
            labelTextCodeGT.centerXAnchor.constraint(equalTo: QRCodeContainerView.centerXAnchor),
            
            labelScanQRCodeSubTitleGT.topAnchor.constraint(equalTo: labelTextCodeGT.bottomAnchor, constant: 10.0),
            labelScanQRCodeSubTitleGT.leftAnchor.constraint(equalTo: QRCodeContainerView.leftAnchor, constant: 20.0),
            labelScanQRCodeSubTitleGT.rightAnchor.constraint(equalTo: QRCodeContainerView.rightAnchor, constant: -20.0),
            labelScanQRCodeSubTitleGT.centerXAnchor.constraint(equalTo: QRCodeContainerView.centerXAnchor),
        ])
        
        // Set dynamic constraints
        // First, set container to default height
        // after panning, the height can expand
        containerViewHeightConstraint = QRCodeContainerView.heightAnchor.constraint(equalToConstant: defaultHeight)
        
        // By setting the height to default height, the container will be hide below the bottom anchor view
        // Later, will bring it up by set it to 0
        // set the constant to default height to bring it down again
        //containerViewBottomConstraint = QRCodeContainerView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: defaultHeight)
        // Activate constraints
        containerViewHeightConstraint?.isActive = true
        //containerViewBottomConstraint?.isActive = true
    }
    
    func animateContainerHeightInviteVC(_ height: CGFloat) {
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
    func animatePresentContainerInviteVC() {
        // update bottom constraint in animation block
        UIView.animate(withDuration: 0.3) {
            self.containerViewBottomConstraint?.constant = 0
            // call this to trigger refresh constraint
            self.view.layoutIfNeeded()
        }
    }
    
    func animateShowDimmedViewInviteVC() {
        dimmedView.alpha = 0
        UIView.animate(withDuration: 0.4) {
            self.dimmedView.alpha = self.maxDimmedAlpha
        }
    }
    
    func animateDismissViewInviteVC() {
        // hide blur view
        dimmedView.alpha = maxDimmedAlpha
        UIView.animate(withDuration: 0.4) {
            self.dimmedView.alpha = 0
            self.delegate?.showHideBottomActionButtons()
        } completion: { _ in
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
    
    func setupPanGestureInviteVC() {
        // add pan gesture recognizer to the view controller's view (the whole screen)
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(self.handlePanGestureInviteVC(gesture:)))
        // change to false to immediately listen on gesture movement
        panGesture.delaysTouchesBegan = false
        panGesture.delaysTouchesEnded = false
        view.addGestureRecognizer(panGesture)
    }
    
    // MARK: Pan gesture handler
    @objc func handlePanGestureInviteVC(gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: view)
        // Drag to top will be minus value and vice versa
        print("Pan gesture y offset: \(translation.y)")
        
        // Get drag direction
        let isDraggingDown = translation.y > 0
        print("Dragging direction: \(isDraggingDown ? "going down" : "going up")")
        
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
                self.animateDismissViewInviteVC()
            }
            else if newHeight < defaultHeight {
                // Condition 2: If new height is below default, animate back to default
                animateContainerHeightInviteVC(defaultHeight)
            }
            else if newHeight < maximumContainerHeight && isDraggingDown {
                // Condition 3: If new height is below max and going down, set to default height
                animateContainerHeightInviteVC(defaultHeight)
            }
            else if newHeight > defaultHeight && !isDraggingDown {
                // Condition 4: If new height is below max and going up, set to max height at top
                animateContainerHeightInviteVC(maximumContainerHeight)
            }
        default:
            break
        }
    }
    
    @objc func closeActionInviteVCDimmedView() {
        
        animateDismissViewInviteVC()
    }
    
    func generateQRCodeInviteVC(from string: String) -> UIImage? {
        let data = string.data(using: String.Encoding.ascii)

        if let filter = CIFilter(name: "CIQRCodeGenerator") {
            filter.setValue(data, forKey: "inputMessage")
            let transform = CGAffineTransform(scaleX: 3, y: 3)

            if let output = filter.outputImage?.transformed(by: transform) {
                return UIImage(ciImage: output)
            }
        }

        return nil
    }
    
    @objc func labelTextCodeGTTapped(_ sender: UITapGestureRecognizer) {
        
        // write to clipboard
        UIPasteboard.general.string = labelTextCodeGT.text!
        
        if let coppiedText = UIPasteboard.general.string {
            let alert = UIAlertController(title: nil, message: self.defaultLocalizer.stringForKey(key: "alertCopyCodeMessage"), preferredStyle: .alert)
            present(alert, animated: true)
            print(coppiedText)
            
            let when = DispatchTime.now() + 4
            DispatchQueue.main.asyncAfter(deadline: when){
              alert.dismiss(animated: true, completion: nil)
            }
        }
    }
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */
}
