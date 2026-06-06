//
//  MainScreenViewController.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 30/11/22.
//

import UIKit
import CoreBluetooth

class GTMainScreenVC: UIViewController {
    
    private static var uuid = UIDevice.current.identifierForVendor!.uuidString
    
    private var peripheralManager = CBPeripheralManager()
    private var centralManager: CBCentralManager?
    
    private var compactConstraints: [NSLayoutConstraint] = []
    private var regularConstraints: [NSLayoutConstraint] = []
    private var sharedConstraints: [NSLayoutConstraint] = []
    
    let defaultLocalizer = LocalizeUtilsGT.defaultLocalizer
    private var lastKeyboardOffset: CGFloat = 0.0
    
    private var conversationViewModel = ConversationViewModel()
    
    private lazy var masterView: UIView = {
        let view = UINib(nibName: "MasterViewMainGT", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! UIView
        view.frame = UIScreen.main.bounds
        view.tag = 1
        view.backgroundColor = UIColor(hex: getBackgroundColorGT())!
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var spinnerViewGT: SpinnerViewGT = {
        let view = SpinnerViewGT()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
        return view
    }()
    
    private lazy var headerImageViewGT: UIImageView = {
        let view = UIImageView()
        view.image = UIImage(named: "img_mainscreen_header")?.withRenderingMode(.alwaysOriginal)
        view.contentMode = .scaleAspectFit
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var labelHeaderGT: UILabel = {
        let view = UILabel()
        view.text = self.defaultLocalizer.stringForKey(key: "headerLabel")
        view.textColor = UIColor(hex: getContentColorGT())
        view.textAlignment = .center
        view.numberOfLines = 3
        view.lineBreakMode = .byWordWrapping
        view.font = UIFont.preferredFont(forTextStyle: .title3).boldFont()
        view.adjustsFontForContentSizeCategory = false
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var labelSubHeaderGT: UILabel = {
        let view = UILabel()
        view.text = self.defaultLocalizer.stringForKey(key: "subHeaderLabel")
        view.textColor = UIColor(hex: getContentColorGT())
        view.textAlignment = .center
        view.numberOfLines = 3
        view.lineBreakMode = .byWordWrapping
        view.font = UIFont.preferredFont(forTextStyle: .body)
        view.adjustsFontForContentSizeCategory = false
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var containerStackView: UIStackView = {
        let view = UIStackView(arrangedSubviews: [labelHeaderGT, labelSubHeaderGT])
        view.axis = .vertical
        view.spacing = 20.0
        view.backgroundColor = UIColor(hex: "#F7F3FA")!
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var bottomActionPanel: UIView = {
        let customView = UIView()
        customView.translatesAutoresizingMaskIntoConstraints = false
        customView.backgroundColor = UIColor(hex: "#FFFFFF")!
        return customView
    }()
    
    lazy private var buttonNearbySearchGT: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(named: "img_antena")?.withRenderingMode(.alwaysTemplate), for: .normal)
        button.tintColor = UIColor(hex: "#000000")
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(buttonNearbySearchGTTapped), for: .touchUpInside)
        return button
    }()
    
    lazy private var buttonCameraGT: UIButton = {
        let button = UIButton(type: .system)
        button.tintColor = UIColor(hex: "#000000")
        button.setImage(UIImage(named: "img_camera")?.withRenderingMode(.alwaysTemplate), for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(buttonCameraGTTapped), for: .touchUpInside)
        return button
    }()
    
    lazy private var buttonJoinGT: UIButton = {
        let button = UIButton(frame: CGRect(x: 0, y: 0, width: 100, height: 44))
        button.titleLabel?.font = UIFont.preferredFont(forTextStyle: .title3).boldFont()
        button.layer.cornerRadius = 22.5
        button.backgroundColor = UIColor(hex: "#A12EE8")
        button.titleLabel?.font = UIFont.preferredFont(forTextStyle: .title3)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(buttonJoinGTTapped), for: .touchUpInside)
        return button
    }()
    
    lazy private var buttonStartGT: UIButton = {
        let button = UIButton(frame: CGRect(x: 0, y: 0, width: 100, height: 44))
        button.titleLabel?.font = UIFont.preferredFont(forTextStyle: .title3).boldFont()
        button.layer.cornerRadius = 22.5
        button.backgroundColor = UIColor(hex: "#2F36EE")
        button.titleLabel?.font = UIFont.preferredFont(forTextStyle: .title3)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(buttonStartGTTapped), for: .touchUpInside)
        return button
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        
        setUpUIMainScreenVC()
        
        setUpConstraintsMainScreenVC()
        NSLayoutConstraint.activate(sharedConstraints)
        layoutTraitMainScreenVC(traitCollection: UIScreen.main.traitCollection)
        
        setUpBottomActionPanelMainScreenVC()
        
        var userData = GTUserData()
        let name : String = getUserNameGT()
        let UUID : String = UIDevice.current.identifierForVendor!.uuidString
        userData.name = name
        userData.UUID = UUID
        userData.saveData()
        
        centralManager = CBCentralManager(delegate: self, queue: DispatchQueue.main)
        
        getConversationByUUID()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        
        super.viewWillAppear(animated)
        updateAdvertisingDataMainScreen()
    }
    
    func setNavBarMainScreenVC(title: String?) {
        
        self.navigationItem.setHidesBackButton(true, animated: false)
        let navTitle = UILabel()
        navTitle.text = ""
        navTitle.font = UIFont.preferredFont(forTextStyle: .title1)
        navTitle.textColor = UIColor(hex: getContentColorGT())!
        navTitle.numberOfLines = 2
        navTitle.lineBreakMode = .byTruncatingTail
        navTitle.sizeToFit()
        navTitle.textAlignment = .center
        self.navigationItem.titleView = navTitle
        
        let leftButton = UIBarButtonItem()
        let leftButtonView = UIImageView(frame: CGRect(x: 0, y: 0, width: 28, height: 28))
        leftButtonView.image = UIImage(named: "img_gear")?.withRenderingMode(.alwaysTemplate)
        leftButtonView.tintColor = UIColor(hex: "#000000")!
        
        let leftView = UIButton(frame: CGRect(x: 0, y: 0, width: 102, height: 25))
        leftView.addSubview(leftButtonView)
        leftView.addTarget(self, action: #selector(settingsButtonPressedMainScreenVC), for: .touchUpInside)
        leftButton.customView = leftView
        
        self.navigationItem.leftBarButtonItem  = leftButton
        
        self.navigationController?.navigationBar.semanticContentAttribute = .forceLeftToRight
    }
    
    func setUpUIMainScreenVC() {
        
        setNavBarMainScreenVC(title: "")
        
        self.view.backgroundColor = UIColor(hex: getBackgroundColorGT())
        self.masterView.backgroundColor = UIColor(hex: getBackgroundColorGT())
        masterView.addSubview(headerImageViewGT)
        masterView.addSubview(containerStackView)
        masterView.addSubview(spinnerViewGT)
        self.view.addSubview(masterView)
    }
    
    func setUpBottomActionPanelMainScreenVC() {
        
        buttonJoinGT.setTitle(self.defaultLocalizer.stringForKey(key: "buttonJoin"), for: .normal)
        buttonStartGT.setTitle(self.defaultLocalizer.stringForKey(key: "buttonStart"), for: .normal)
        masterView.addSubview(bottomActionPanel)
        bottomActionPanel.addSubview(buttonNearbySearchGT)
        bottomActionPanel.addSubview(buttonCameraGT)
        bottomActionPanel.addSubview(buttonJoinGT)
        bottomActionPanel.addSubview(buttonStartGT)
        
        NSLayoutConstraint.activate([
            bottomActionPanel.bottomAnchor.constraint(equalTo: masterView.bottomAnchor),
            bottomActionPanel.widthAnchor.constraint(equalTo: masterView.widthAnchor),
            bottomActionPanel.centerXAnchor.constraint(equalTo: masterView.centerXAnchor),
            bottomActionPanel.heightAnchor.constraint(equalToConstant: 100),
            
            buttonNearbySearchGT.leftAnchor.constraint(equalTo: bottomActionPanel.leftAnchor, constant: 20.0),
            buttonNearbySearchGT.centerYAnchor.constraint(equalTo: bottomActionPanel.centerYAnchor),
            buttonNearbySearchGT.widthAnchor.constraint(equalToConstant: 28),
            buttonNearbySearchGT.heightAnchor.constraint(equalToConstant: 28),
            
            buttonCameraGT.leftAnchor.constraint(equalTo: buttonNearbySearchGT.rightAnchor, constant: 25.0),
            buttonCameraGT.centerYAnchor.constraint(equalTo: bottomActionPanel.centerYAnchor),
            buttonCameraGT.widthAnchor.constraint(equalToConstant: 28),
            buttonCameraGT.heightAnchor.constraint(equalToConstant: 28),
            
            buttonJoinGT.centerXAnchor.constraint(equalTo: bottomActionPanel.centerXAnchor),
            buttonJoinGT.centerYAnchor.constraint(equalTo: bottomActionPanel.centerYAnchor),
            buttonJoinGT.widthAnchor.constraint(equalToConstant: 90),
            buttonJoinGT.heightAnchor.constraint(equalToConstant: 45),
            
            buttonStartGT.rightAnchor.constraint(equalTo: bottomActionPanel.rightAnchor, constant: -20.0),
            buttonStartGT.centerYAnchor.constraint(equalTo: bottomActionPanel.centerYAnchor),
            buttonStartGT.widthAnchor.constraint(equalToConstant: 90),
            buttonStartGT.heightAnchor.constraint(equalToConstant: 45)
        ])
    }
    
    func setUpConstraintsMainScreenVC() {
        let safeArea = view.safeAreaLayoutGuide
        
        sharedConstraints.append(contentsOf: [
            masterView.topAnchor.constraint(equalTo: safeArea.topAnchor),
            masterView.leftAnchor.constraint(equalTo: safeArea.leftAnchor),
            masterView.rightAnchor.constraint(equalTo: safeArea.rightAnchor),
            masterView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            headerImageViewGT.topAnchor.constraint(equalTo: masterView.topAnchor, constant: 20),
            headerImageViewGT.centerXAnchor.constraint(equalTo: masterView.centerXAnchor),
            
            containerStackView.topAnchor.constraint(equalTo: headerImageViewGT.bottomAnchor, constant: 1),
            containerStackView.centerXAnchor.constraint(equalTo: masterView.centerXAnchor),
            containerStackView.widthAnchor.constraint(equalToConstant: masterView.bounds.width-40),
            
            spinnerViewGT.centerXAnchor.constraint(equalTo: masterView.centerXAnchor),
            spinnerViewGT.centerYAnchor.constraint(equalTo: masterView.centerYAnchor),
            spinnerViewGT.widthAnchor.constraint(equalToConstant: 22),
            spinnerViewGT.heightAnchor.constraint(equalToConstant: 22),
        ])
        
        regularConstraints.append(contentsOf: [
            masterView.topAnchor.constraint(equalTo: safeArea.topAnchor),
            masterView.leftAnchor.constraint(equalTo: safeArea.leftAnchor),
            masterView.rightAnchor.constraint(equalTo: safeArea.rightAnchor),
            masterView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            headerImageViewGT.topAnchor.constraint(equalTo: masterView.topAnchor, constant: 20),
            headerImageViewGT.centerXAnchor.constraint(equalTo: masterView.centerXAnchor),
            
            containerStackView.topAnchor.constraint(equalTo: headerImageViewGT.bottomAnchor, constant: 1),
            containerStackView.centerXAnchor.constraint(equalTo: masterView.centerXAnchor),
            containerStackView.widthAnchor.constraint(equalToConstant: masterView.bounds.width-40),
            
            spinnerViewGT.centerXAnchor.constraint(equalTo: masterView.centerXAnchor),
            spinnerViewGT.centerYAnchor.constraint(equalTo: masterView.centerYAnchor),
            spinnerViewGT.widthAnchor.constraint(equalToConstant: 22),
            spinnerViewGT.heightAnchor.constraint(equalToConstant: 22),
        ])
        
        compactConstraints.append(contentsOf: [
            masterView.topAnchor.constraint(equalTo: safeArea.topAnchor),
            masterView.leftAnchor.constraint(equalTo: safeArea.leftAnchor),
            masterView.rightAnchor.constraint(equalTo: safeArea.rightAnchor),
            masterView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            headerImageViewGT.topAnchor.constraint(equalTo: masterView.topAnchor, constant: 20),
            headerImageViewGT.centerXAnchor.constraint(equalTo: masterView.centerXAnchor),
            
            containerStackView.topAnchor.constraint(equalTo: headerImageViewGT.bottomAnchor, constant: 1),
            containerStackView.centerXAnchor.constraint(equalTo: masterView.centerXAnchor),
            containerStackView.widthAnchor.constraint(equalToConstant: masterView.bounds.width-40),
            
            spinnerViewGT.centerXAnchor.constraint(equalTo: masterView.centerXAnchor),
            spinnerViewGT.centerYAnchor.constraint(equalTo: masterView.centerYAnchor),
            spinnerViewGT.widthAnchor.constraint(equalToConstant: 22),
            spinnerViewGT.heightAnchor.constraint(equalToConstant: 22),
        ])
    }
    
    func getConversationByUUID() {
        
        spinnerViewGT.isHidden = false
        
        conversationViewModel.getConversationByUUID(uuid: UIDevice.current.identifierForVendor!.uuidString) { conversations in
            
            if conversations!.count > 0 {
                
                self.spinnerViewGT.isHidden = true
                let vc = GTMainScreenWithConvVC()
                self.navigationController?.pushViewController(vc, animated: false)
            }
        }
    }
    
    func layoutTraitMainScreenVC(traitCollection:UITraitCollection) {
        if (!sharedConstraints[0].isActive) {
           NSLayoutConstraint.activate(sharedConstraints)
        }
        if traitCollection.horizontalSizeClass == .compact && traitCollection.verticalSizeClass == .regular {
            if regularConstraints.count > 0 && regularConstraints[0].isActive {
                NSLayoutConstraint.deactivate(regularConstraints)
            }
            NSLayoutConstraint.activate(compactConstraints)
        } else {
            if compactConstraints.count > 0 && compactConstraints[0].isActive {
                NSLayoutConstraint.deactivate(compactConstraints)
            }
            NSLayoutConstraint.activate(regularConstraints)
        }
    }

    @objc func settingsButtonPressedMainScreenVC(_ sender: UIButton) {
        let vc = GTSettingsScreenVC()
        self.navigationController?.pushViewController(vc, animated: false)
    }
    
    @objc func buttonNearbySearchGTTapped(_ sender: UIButton) {
        
        self.self.removeTopChildViewController()
        let vc = GTNearbySearchVC()
        vc.delegate = self
        vc.view.frame = CGRect(x: 0, y: 0, width: self.view.bounds.width, height: self.view.bounds.height-100)
        self.addChildViewController(vc)
    }
    
    @objc func buttonCameraGTTapped(_ sender: UIButton) {
        
        self.self.removeTopChildViewController()
        let vc = GTJoinConversationWithQRCodeVC()
        vc.delegate = self
        vc.modalPresentationStyle = .overCurrentContext
        self.present(vc, animated: true)
    }
    
    @objc func buttonJoinGTTapped(_ sender: UIButton) {
        
        self.self.removeTopChildViewController()
        let vc = GTJoinConversationWithCodeVC()
        vc.delegate = self
        vc.view.frame = CGRect(x: 0, y: 0, width: self.view.bounds.width, height: self.view.bounds.height-100)
        self.addChildViewController(vc)
    }
    
    @objc func buttonStartGTTapped(_ sender: UIButton) {
        
        self.self.removeTopChildViewController()
        let vc = GTStartConvVC()
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func updateAdvertisingDataMainScreen() {
        
        if (peripheralManager.isAdvertising) {
            peripheralManager.stopAdvertising()
        }
        
        let userData = GTUserData()
        let advertisementData = String(userData.UUID.replacingOccurrences(of: "-", with: "").prefix(8).lowercased())
        
        self.peripheralManager.startAdvertising([CBAdvertisementDataServiceUUIDsKey:[GTConstants.SERVICE_UUID], CBAdvertisementDataLocalNameKey: advertisementData])
        
        conversationViewModel.addAdvertisingUUID(advertisinguuid: advertisementData, uuid: UIDevice.current.identifierForVendor!.uuidString) { success, err in
            
            if let err = err {
                print("Error writing document: \(err)")
                return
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

extension GTMainScreenVC: GTNearbySearchVCDelegate {
    
    func dismissGTNearbySearchVC(_ dismiss: Bool, _ conversationcode: String) {
        if dismiss {
            
            let vc = GTEnterConvRoomVC()
            vc.conversationCode = conversationcode
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}

extension GTMainScreenVC: GTJoinConversationWithCodeVCDelegate {
    
    func dismissGTJoinConversationWithCodeVC(_ dismiss: Bool, _ conversationcode: String) {
        setConversationCodeGT(conversationCode: conversationcode)
        let vc = GTEnterConvRoomVC()
        vc.conversationCode = conversationcode
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

extension GTMainScreenVC: GTJoinConversationWithQRCodeVCDelegate {
    
    func dismissGTJoinConversationWithQRCodeVC(_ dismiss: Bool, _ conversationcode: String) {
        setConversationCodeGT(conversationCode: conversationcode)
        let vc = GTEnterConvRoomVC()
        vc.conversationCode = conversationcode
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

extension GTMainScreenVC : CBPeripheralManagerDelegate {
    
    func peripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) {
        
        if (peripheral.state == .poweredOn){
            
            updateAdvertisingDataMainScreen()
        }
    }
}

extension GTMainScreenVC: CBCentralManagerDelegate {
    
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if (central.state == .poweredOn){
            
            self.centralManager?.scanForPeripherals(withServices: [GTConstants.SERVICE_UUID], options: [CBCentralManagerScanOptionAllowDuplicatesKey : true])
            
            peripheralManager = CBPeripheralManager(delegate: self, queue: nil)
        }
    }
    
    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber) {
        
    }
}
