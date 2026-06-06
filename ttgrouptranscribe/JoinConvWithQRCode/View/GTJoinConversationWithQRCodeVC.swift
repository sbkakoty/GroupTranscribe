//
//  GTJoinConversationWithQRCodeVC.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 07/12/22.
//

import AVFoundation
import UIKit

protocol GTJoinConversationWithQRCodeVCDelegate {
    func dismissGTJoinConversationWithQRCodeVC(_ dismiss: Bool, _ conversationcode: String)
}

class GTJoinConversationWithQRCodeVC: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
    
    var delegate: GTJoinConversationWithQRCodeVCDelegate?

    private var captureSession: AVCaptureSession!
    private var previewLayer: AVCaptureVideoPreviewLayer!
    private var qrCodeFrameView: UIView?
    
    let defaultLocalizer = LocalizeUtilsGT.defaultLocalizer
    
    private var conversationViewModel = ConversationViewModel()
    
    private lazy var masterView: UIView = {
        let view = UINib(nibName: "MasterViewJoinWithQRCode", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! UIView
        view.frame = UIScreen.main.bounds
        view.tag = 1
        view.backgroundColor = UIColor(hex: getBackgroundColorGT())!
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    lazy private var buttonCloseJoinWithQRCodeGT: UIButton = {
        let button = UIButton(type: .system)
        button.tintColor = UIColor(hex: "#000000")
        button.setImage(UIImage(named: "img_close")?.withRenderingMode(.alwaysTemplate), for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(closeJoinWithQRCodeVC), for: .touchUpInside)
        return button
    }()
    
    lazy private var buttonJoinWithQRCodeGT: UIButton = {
        let button = UIButton(frame: CGRect(x: 0, y: 0, width: 100, height: 44))
        button.titleLabel?.font = UIFont.preferredFont(forTextStyle: .title3).boldFont()
        button.layer.cornerRadius = 22.5
        button.backgroundColor = UIColor(hex: "#A12EE8")
        button.titleLabel?.font = UIFont.preferredFont(forTextStyle: .title3)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(buttonJoinWithQRCodeGTTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var QRCodeBackImageViewGT: UIImageView = {
        let view = UIImageView()
        view.image = UIImage(named: "img_qrcodeback")?.withRenderingMode(.alwaysOriginal)
        view.contentMode = .scaleAspectFit
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var bottomActionPanel: UIView = {
        let customView = UIView()
        customView.translatesAutoresizingMaskIntoConstraints = false
        customView.backgroundColor = UIColor(hex: "#FFFFFF")!
        return customView
    }()
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        if (captureSession?.isRunning == false) {
            captureSession.startRunning()
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)

        if (captureSession?.isRunning == true) {
            captureSession.stopRunning()
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupConstraintsJoinConversationVC()
        setUpBottomActionPanelJoinWithQRCodeVC()
        
        captureSession = AVCaptureSession()
    }
    
    func setupConstraintsJoinConversationVC() {
        
        self.presentingViewController?.dismiss(animated: true, completion: nil)
        self.navigationController?.isNavigationBarHidden = true
        view.addSubview(masterView)
        masterView.addSubview(buttonCloseJoinWithQRCodeGT)
        masterView.addSubview(QRCodeBackImageViewGT)
        
        let safeArea = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            masterView.topAnchor.constraint(equalTo: view.topAnchor),
            masterView.leftAnchor.constraint(equalTo: safeArea.leftAnchor),
            masterView.rightAnchor.constraint(equalTo: safeArea.rightAnchor),
            masterView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            buttonCloseJoinWithQRCodeGT.topAnchor.constraint(equalTo: masterView.topAnchor, constant: 30),
            buttonCloseJoinWithQRCodeGT.rightAnchor.constraint(equalTo: masterView.rightAnchor),
            buttonCloseJoinWithQRCodeGT.heightAnchor.constraint(equalToConstant: 55.0),
            buttonCloseJoinWithQRCodeGT.widthAnchor.constraint(equalToConstant: 55.0),
            
            QRCodeBackImageViewGT.topAnchor.constraint(equalTo: buttonCloseJoinWithQRCodeGT.bottomAnchor, constant: 10.0),
            QRCodeBackImageViewGT.rightAnchor.constraint(equalTo: masterView.rightAnchor, constant: 10.0),
            QRCodeBackImageViewGT.widthAnchor.constraint(equalToConstant: masterView.bounds.width-20),
            QRCodeBackImageViewGT.heightAnchor.constraint(equalToConstant: masterView.bounds.height-20)
        ])
    }
    
    func setUpBottomActionPanelJoinWithQRCodeVC() {
        
        buttonJoinWithQRCodeGT.setTitle(self.defaultLocalizer.stringForKey(key: "buttonJoin"), for: .normal)
        masterView.addSubview(bottomActionPanel)
        bottomActionPanel.addSubview(buttonJoinWithQRCodeGT)
        
        NSLayoutConstraint.activate([
            bottomActionPanel.bottomAnchor.constraint(equalTo: masterView.bottomAnchor),
            bottomActionPanel.widthAnchor.constraint(equalTo: masterView.widthAnchor),
            bottomActionPanel.centerXAnchor.constraint(equalTo: masterView.centerXAnchor),
            bottomActionPanel.heightAnchor.constraint(equalToConstant: 100),
            
            buttonJoinWithQRCodeGT.centerXAnchor.constraint(equalTo: bottomActionPanel.centerXAnchor),
            buttonJoinWithQRCodeGT.centerYAnchor.constraint(equalTo: bottomActionPanel.centerYAnchor),
            buttonJoinWithQRCodeGT.widthAnchor.constraint(equalToConstant: 90),
            buttonJoinWithQRCodeGT.heightAnchor.constraint(equalToConstant: 45),
        ])
    }
    
    @objc func buttonJoinWithQRCodeGTTapped(_ sender: UIButton) {
        
        guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else { return }
        let videoInput: AVCaptureDeviceInput

        do {
            videoInput = try AVCaptureDeviceInput(device: videoCaptureDevice)
        } catch {
            return
        }
        
        if (captureSession?.isRunning == false) {
            captureSession.startRunning()
        }
        
        if captureSession.inputs.isEmpty {
            self.captureSession.addInput(videoInput)
        }

        let metadataOutput = AVCaptureMetadataOutput()

        if captureSession.outputs.isEmpty {
            captureSession.addOutput(metadataOutput)
            
            if metadataOutput.availableMetadataObjectTypes.contains(.qr) {
                metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
                metadataOutput.metadataObjectTypes = [.qr]
            } else {
                failedCaptureSession()
                return
            }
            
            masterView.backgroundColor = UIColor(hex: "#000000")
            bottomActionPanel.backgroundColor = UIColor(hex: "#000000")
            buttonCloseJoinWithQRCodeGT.tintColor = UIColor(hex: "#FFFFFF")
            previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
            previewLayer.frame = CGRect(x: 0, y: 90, width: masterView.layer.bounds.width, height: masterView.layer.bounds.height-190)
            previewLayer.videoGravity = .resizeAspectFill
            masterView.layer.addSublayer(previewLayer)
            
            // Initialize QR Code Frame to highlight the QR code
            qrCodeFrameView = UIView()

            if let qrCodeFrameView = qrCodeFrameView {
                qrCodeFrameView.layer.borderColor = UIColor.green.cgColor
                qrCodeFrameView.layer.borderWidth = 2
                view.addSubview(qrCodeFrameView)
                view.bringSubviewToFront(qrCodeFrameView)
            }
        }
    }
    
    func failedCaptureSession() {
        
        let alert = UIAlertController(title: self.defaultLocalizer.stringForKey(key: "alertScanningTitle"), message: self.defaultLocalizer.stringForKey(key: "alertScanningMessage"), preferredStyle: .alert)
        let okAction = UIAlertAction(title: NSLocalizedString("alertButtonOK", comment: ""), style: .default , handler:{ (UIAlertAction) in
            
            if (self.captureSession?.isRunning == true) {
                self.captureSession.stopRunning()
            }
            
            self.dismiss(animated: true)
        })
        
        alert.addAction(okAction)
        present(alert, animated: true)
    }
    
    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        
        captureSession.stopRunning()
        
        if let metadataObject = metadataObjects.first {
            guard let readableObject = metadataObject as? AVMetadataMachineReadableCodeObject else { return }
            if readableObject.type == AVMetadataObject.ObjectType.qr {
                let barCodeObject = previewLayer?.transformedMetadataObject(for: readableObject)
                print(barCodeObject!.bounds)
                qrCodeFrameView?.frame = CGRect(x: barCodeObject!.bounds.origin.x, y: barCodeObject!.bounds.origin.y + 90, width: barCodeObject!.bounds.width, height: barCodeObject!.bounds.height)
                
                guard let stringValue = readableObject.stringValue else { return }
                AudioServicesPlaySystemSound(SystemSoundID(kSystemSoundID_Vibrate))
                
                self.conversationViewModel.getConversationUsersByConversationCode(convCode: stringValue) { conversations in
                    
                    guard let conversations = conversations else { return }
                    
                    if !conversations.isEmpty {
                        self.dismiss(animated: false, completion: {
                            
                            setConversationCodeGT(conversationCode: stringValue)
                            self.delegate?.dismissGTJoinConversationWithQRCodeVC(true, stringValue)
                        })
                    } else {
                        self.dismiss(animated: true)
                    }
                }
            }
        }
    }

    override var prefersStatusBarHidden: Bool {
        return true
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }
    
    @objc func closeJoinWithQRCodeVC(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
}

extension AVCaptureVideoPreviewLayer {
    func rectOfInterestConverted(parentRect: CGRect, fromLayerRect: CGRect) -> CGRect {
        let parentWidth = parentRect.width
        let parentHeight = parentRect.height
        let newX = (parentWidth - fromLayerRect.maxX)/parentWidth
        let newY = 1 - (parentHeight - fromLayerRect.minY)/parentHeight
        let width = 1 - (fromLayerRect.minX/parentWidth + newX)
        let height = (fromLayerRect.maxY/parentHeight) - newY

        return CGRect(x: newX, y: newY, width: width, height: height)
    }
}
