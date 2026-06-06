//
//  GTMainScreenWithConvVC.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 04/12/22.
//

import UIKit
import CoreBluetooth

class GTMainScreenWithConvVC: UIViewController {
    
    private static var uuid = UIDevice.current.identifierForVendor!.uuidString
    private var colors: [String] = ["#C7127E", "#2FA9EE", "#EE2F2F", "#F3B514"]
    
    private var peripheralManager = CBPeripheralManager()
    private var centralManager: CBCentralManager?
    
    private var compactConstraints: [NSLayoutConstraint] = []
    private var regularConstraints: [NSLayoutConstraint] = []
    private var sharedConstraints: [NSLayoutConstraint] = []
    
    let defaultLocalizer = LocalizeUtilsGT.defaultLocalizer
    private var lastKeyboardOffset: CGFloat = 0.0
    
    private var conversationViewModel = ConversationViewModel()
    private var conversationChatViewModel = ConversationChatViewModel()
    
    private var conversationUsers: [ConversationUser] = []
    private var UUID: [String] = []
    private var convervationCode: [String] = []
    private var userNames: [String] = []
    private var convervationTime: [String] = []
    
    private lazy var masterView: UIView = {
        let view = UINib(nibName: "MasterViewMainScreenWithConv", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! UIView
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
    
    private lazy var layout: ConversationViewFlowLayout = {
        let layout = ConversationViewFlowLayout()
        layout.estimatedItemSize = UICollectionViewFlowLayout.automaticSize
        layout.minimumInteritemSpacing = 0
        layout.minimumLineSpacing = 0
        return layout
    }()
    
    private lazy var collectionViewGT: UICollectionView = {
        let view = UICollectionView()
        view.backgroundColor = UIColor.white
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private var refresher: UIRefreshControl?
    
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
        peripheralManager = CBPeripheralManager(delegate: self, queue: nil)
        
        getConversationByUUID()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        
        super.viewWillAppear(animated)
        
        updateAdvertisingDataMainScreenWithConversation()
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
        leftView.addTarget(self, action: #selector(settingsButtonPressedMainScreenWithConversation), for: .touchUpInside)
        leftButton.customView = leftView
        
        self.navigationItem.leftBarButtonItem  = leftButton
        
        self.navigationController?.navigationBar.semanticContentAttribute = .forceLeftToRight
    }
    
    func setUpUIMainScreenVC() {
        
        setNavBarMainScreenVC(title: "")
        
        collectionViewGT = UICollectionView(frame: CGRect(x: 10, y: 10, width: UIScreen.main.bounds.width-20, height: UIScreen.main.bounds.height), collectionViewLayout: layout)
        collectionViewGT.register(UINib(nibName: "MainScreenWithConvCell", bundle: nil), forCellWithReuseIdentifier: "conversationCell")
        collectionViewGT.backgroundColor = UIColor(hex: getBackgroundColorGT())
        collectionViewGT.contentInset.top = 0
        collectionViewGT.contentInset.bottom = 175
        collectionViewGT.contentInsetAdjustmentBehavior = .always
        collectionViewGT.showsVerticalScrollIndicator = false
        
        self.layout.delegate = self
        self.collectionViewGT.delegate = self
        self.collectionViewGT.dataSource = self
        
        refresher = UIRefreshControl()
        refresher?.addTarget(self, action: #selector(reloadMainScreenData), for: .valueChanged)
        collectionViewGT.refreshControl = refresher
        collectionViewGT.alwaysBounceVertical = true
        masterView.addSubview(collectionViewGT)
        
        view.backgroundColor = UIColor(hex: getBackgroundColorGT())
        masterView.backgroundColor = UIColor(hex: getBackgroundColorGT())
        masterView.addSubview(spinnerViewGT)
        view.addSubview(masterView)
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
            buttonStartGT.heightAnchor.constraint(equalToConstant: 45),
        ])
    }
    
    func setUpConstraintsMainScreenVC() {
        let safeArea = view.safeAreaLayoutGuide
        
        sharedConstraints.append(contentsOf: [
            masterView.topAnchor.constraint(equalTo: safeArea.topAnchor),
            masterView.leftAnchor.constraint(equalTo: safeArea.leftAnchor),
            masterView.rightAnchor.constraint(equalTo: safeArea.rightAnchor),
            masterView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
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
            
            spinnerViewGT.centerXAnchor.constraint(equalTo: masterView.centerXAnchor),
            spinnerViewGT.centerYAnchor.constraint(equalTo: masterView.centerYAnchor),
            spinnerViewGT.widthAnchor.constraint(equalToConstant: 22),
            spinnerViewGT.heightAnchor.constraint(equalToConstant: 22),
        ])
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

    func getConversationByUUID() {
        
        var convCount: Int = 0
        var convCounter: Int = 1
        
        spinnerViewGT.isHidden = false
        
        conversationViewModel.getConversationByUUID(uuid: UIDevice.current.identifierForVendor!.uuidString) { conversations in
            
            self.spinnerViewGT.isHidden = true
            
            guard let conversations = conversations else { return }
            
            var convCode: [String] = []
            var convTime: [String] = []
            convCount = conversations.count
            
            conversations.forEach { conversation in
                convCode.append(conversation.conversationcode!)
                convTime.append(conversation.createdat!)
                
                if convCount == convCounter {
                    
                    self.conversationUsers = [ConversationUser]()
                    
                    //let uniqueConvCode: [String] = Array(Set(convCode))
                    
                    for i in 0..<convCode.count {
                        self.conversationChatViewModel.conversationHasMessages(convCode: convCode[i]) { hasMessage in
                            
                            guard let hasMessage = hasMessage else { return }
                            
                            if hasMessage {
                                
                                self.conversationViewModel.getConversationUsers(convCode: convCode[i]) { conversationUsers in
                                    
                                    guard let conversationUsers = conversationUsers else { return }
                                    
                                    var convUUID: [String] = []
                                    var convUserNames: [String] = []
                                    var uniqueUUIDs: [String] = []
                                    var uniqueUserNames: [String] = []
                                    
                                    conversationUsers.forEach { conversationUser in
                                        
                                        if !conversationUser.username!.isEmpty && !conversationUser.uuid!.isEmpty {
                                            convUUID.append(conversationUser.uuid!)
                                            convUserNames.append(conversationUser.username!)
                                        }
                                    }
                                    
                                    uniqueUUIDs = Array(Set(convUUID))
                                    uniqueUserNames = Array(Set(convUserNames))
                                    
                                    if !uniqueUserNames.isEmpty {
                                        
                                        if !self.conversationUsers.contains(where: {$0.conversationcode == convCode[i]}) {
                                            
                                            self.conversationUsers.append(ConversationUser(conversationcode: convCode[i], createdat: convTime[i], uuid: uniqueUUIDs, usernames: uniqueUserNames))
                                        }
                                    }
                                    
                                    self.conversationUsers.sort(by: { $0.createdat!.compare($1.createdat!) == .orderedDescending
                                    })
                                    
                                    if ((self.refresher?.isRefreshing) != nil) {
                                        self.refresher?.endRefreshing()
                                    }
                                    self.collectionViewGT.reloadData()
                                }
                            }
                        }
                    }
                }
                
                convCounter += 1
            }
        }
    }
    
    @objc func reloadMainScreenData(_ sender: UIRefreshControl) {
        
        getConversationByUUID()
    }
    
    @objc func settingsButtonPressedMainScreenWithConversation(_ sender: UIButton) {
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
    
    func updateAdvertisingDataMainScreenWithConversation() {
        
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

extension GTMainScreenWithConvVC: GTNearbySearchVCDelegate {
    
    func dismissGTNearbySearchVC(_ dismiss: Bool, _ conversationcode: String) {
        if dismiss {
            
            let vc = GTEnterConvRoomVC()
            vc.conversationCode = conversationcode
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}

extension GTMainScreenWithConvVC: GTJoinConversationWithCodeVCDelegate {
    
    func dismissGTJoinConversationWithCodeVC(_ dismiss: Bool, _ conversationcode: String) {
        
        setConversationCodeGT(conversationCode: conversationcode)
        let vc = GTEnterConvRoomVC()
        vc.conversationCode = conversationcode
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

extension GTMainScreenWithConvVC: GTJoinConversationWithQRCodeVCDelegate {
    
    func dismissGTJoinConversationWithQRCodeVC(_ dismiss: Bool, _ conversationcode: String) {
        
        setConversationCodeGT(conversationCode: conversationcode)
        let vc = GTEnterConvRoomVC()
        vc.conversationCode = conversationcode
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

extension GTMainScreenWithConvVC : CBPeripheralManagerDelegate {
    
    func peripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) {
        
        if (peripheral.state == .poweredOn){
            
            updateAdvertisingDataMainScreenWithConversation()
        }
    }
}

extension GTMainScreenWithConvVC : CBCentralManagerDelegate {
    
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if (central.state == .poweredOn){
            
            self.centralManager?.scanForPeripherals(withServices: [GTConstants.SERVICE_UUID], options: [CBCentralManagerScanOptionAllowDuplicatesKey : true])
            
            peripheralManager = CBPeripheralManager(delegate: self, queue: nil)
        }
    }
    
    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber) {
        
    }
}

extension GTMainScreenWithConvVC: UICollectionViewDataSource {
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        
        return conversationUsers.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        var userNameText: String = ""
        var circleColor: [String] = []
        var circleText: [String] = []
        
        let cell = self.collectionViewGT.dequeueReusableCell(withReuseIdentifier: "conversationCell", for: indexPath) as! MainScreenWithConvCell
        
        let array: [String] = Array(Set(conversationUsers[indexPath.item].usernames!))
        
        for i in 0..<array.count {
            
            if i <= 3 {
                userNameText = userNameText + ", " + array[i]
                circleText.append(String(array[i].prefix(1).uppercased()))
            } else {
                userNameText = userNameText + "... " + "+\(array.count-3) more"
            }
        }
        
        circleColor = randomColorsGT(size: circleText.count, colorSets: self.colors)
        
        cell.setUpViewsMainScreenVCCell()
        cell.drawCircleMainScreen(circleColor: circleColor, circleText: circleText)
        let dateText = conversationUsers[indexPath.item].createdat!
        cell.setDataMainscreenVC(dateText: dateText, userNameText:  String(userNameText.dropFirst(2)))
        
        return cell
    }
}

extension GTMainScreenWithConvVC: UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        let conversationCode = conversationUsers[indexPath.item].conversationcode!
        setConversationCodeGT(conversationCode: conversationCode)
        
        let vc = GTEnterConvRoomVC()
        vc.conversationCode = conversationCode
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

extension GTMainScreenWithConvVC: ConversationViewFlowLayoutDelegate {
    
    func collectionView(_ collectionView: UICollectionView, heightForLabelAtIndexPath indexPath: IndexPath, cellWidth: CGFloat) -> CGFloat {
        
        var userNameText: String = ""
        
        for i in 0..<conversationUsers[indexPath.item].usernames!.count{
            if i <= 3 {
                userNameText = userNameText + ", " + conversationUsers[indexPath.item].usernames![i]
            }
        }
        
        if conversationUsers[indexPath.item].usernames!.count > 4 {
            userNameText = userNameText + "... " + "+\(conversationUsers[indexPath.item].usernames!.count-3) more"
        }
        
        let dateLabelHeight = requiredDateLabelHeight(text: conversationUsers[indexPath.item].createdat!, cellWidth: cellWidth) + 5
        let userNameLabelHeight = calculateUserNameLabelHeight(text: String(userNameText.dropFirst(2)), cellWidth: cellWidth) + 5
        return (dateLabelHeight + userNameLabelHeight + 85)
    }
    
    func requiredDateLabelHeight(text:String , cellWidth : CGFloat) -> CGFloat {

        let font = UIFont.preferredFont(forTextStyle: .body)
        let label:UILabel = UILabel(frame: CGRect(x: 0, y: 0, width: cellWidth-35, height: .greatestFiniteMagnitude))
        label.numberOfLines = 2
        label.lineBreakMode = .byWordWrapping
        label.font = font
        label.text = text
        label.sizeToFit()
        return label.frame.height
    }
    
    func calculateUserNameLabelHeight(text:String , cellWidth : CGFloat) -> CGFloat {

        let font = UIFont.preferredFont(forTextStyle: .title2)
        let label:UILabel = UILabel(frame: CGRect(x: 0, y: 0, width: cellWidth-35, height: .greatestFiniteMagnitude))
        label.numberOfLines = 5
        label.lineBreakMode = .byWordWrapping
        label.font = font
        label.text = text
        label.sizeToFit()
        return label.frame.height
    }
}
