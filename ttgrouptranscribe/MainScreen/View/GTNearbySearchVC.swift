//
//  GTNearbySearchVC.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 02/12/22.
//

import UIKit
import CoreBluetooth

protocol GTNearbySearchVCDelegate {
    func dismissGTNearbySearchVC(_ dismiss: Bool, _ conversationcode: String)
}

class GTNearbySearchVC: UIViewController {
    
    var delegate: GTNearbySearchVCDelegate?
    
    let defaultLocalizer = LocalizeUtilsGT.defaultLocalizer
    private var visibleDevices = Array<NearbyDeviceGT>()
    private var cachedDevices = Array<NearbyDeviceGT>()
    private var cachedPeripheralNames = Dictionary<String, String>()
    private var timer = Timer()
    
    private var peripheralManager = CBPeripheralManager()
    private var centralManager: CBCentralManager?
    
    private var conversationCodes: [String] = []
    private var conversationViewModel = ConversationViewModel()
    private var conversationChatViewModel = ConversationChatViewModel()
    
    private lazy var expandViewGT: UIImageView = {
        let view = UIImageView()
        view.image = UIImage(named: "img_expand")
        view.contentMode = .scaleAspectFit
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var labelNearbySessionGT: UILabel = {
        let view = UILabel()
        view.text = defaultLocalizer.stringForKey(key: "nearbySearchTitle")
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textColor = UIColor(hex: getContentColorGT())
        view.textAlignment = .left
        view.font = UIFont.preferredFont(forTextStyle: .body).boldFont()
        view.adjustsFontForContentSizeCategory = false
        return view
    }()
    
    private lazy var switchNearbySessionGT: UISwitch = {
        let view = UISwitch(frame: CGRect(origin: CGPoint.zero, size: CGSize(width: 35, height: 35)))
        view.addTarget(self, action: #selector(switchNearbySessionTapped), for: .valueChanged)
        view.translatesAutoresizingMaskIntoConstraints = false
        view.setOn(false, animated: false)
        return view
    }()
    
    private lazy var viewDeviderGT: UIView = {
        let view = UIView()
        view.layer.backgroundColor = UIColor(hex: "#DDDDDD", alpha: 1)?.cgColor
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
        return view
    }()
    
    private lazy var spinnerViewGT: SpinnerViewGT = {
        let view = SpinnerViewGT()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
        return view
    }()
    
    private lazy var labelNearbySearchGT: UILabel = {
        let view = UILabel()
        view.text = defaultLocalizer.stringForKey(key: "nearbySearchSubTitle")
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textColor = UIColor(hex: getContentColorGT(), alpha: 0.7)
        view.textAlignment = .left
        view.font = UIFont.preferredFont(forTextStyle: .body)
        view.adjustsFontForContentSizeCategory = false
        view.isHidden = true
        return view
    }()
    
    private lazy var containerView: UIView = {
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
    
    private lazy var tableViewGT: UITableView = {
        let view = UITableView(frame: CGRect(x: 20, y: 20, width: UIScreen.main.bounds.width-40, height: 300))
        view.isHidden = true
        view.backgroundColor = UIColor.white
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    // Constants
    let defaultHeight: CGFloat = 300
    let dismissibleHeight: CGFloat = 200
    let maximumContainerHeight: CGFloat = UIScreen.main.bounds.height - 100
    // keep current new height, initial is default height
    var currentContainerHeight: CGFloat = 300
    
    // Dynamic container constraint
    var containerViewHeightConstraint: NSLayoutConstraint?
    var containerViewBottomConstraint: NSLayoutConstraint?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.tableViewGT.register(UINib(nibName: "NearbySessionCell", bundle: nil), forCellReuseIdentifier: "nearbySessionCell")
        self.tableViewGT.rowHeight = 53.0
        self.tableViewGT.estimatedRowHeight = 53.0
        self.tableViewGT.separatorStyle = .none
        
        tableViewGT.delegate = self
        tableViewGT.dataSource = self
        
        setupConstraintsNearbySearchVC()
        
        // tap gesture on dimmed view to dismiss
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.closeNearbySearchVCDimmedView))
        dimmedView.addGestureRecognizer(tapGesture)
        
        setupPanGestureNearbySearchVC()
        
        /*centralManager = CBCentralManager(delegate: self, queue: DispatchQueue.main)*/
        peripheralManager = CBPeripheralManager(delegate: self, queue: nil)
        
        scheduledTimerWithTimeInterval()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        
        super.viewWillAppear(animated)
        updateAdvertisingDataNearbySearch()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        animateShowDimmedViewNearbySearchVC()
        animatePresentContainerNearbySearchVC()
    }
    
    func scheduledTimerWithTimeInterval(){
        
        timer = Timer.scheduledTimer(timeInterval: 10, target: self, selector: #selector(clearPeripheralDevices), userInfo: nil, repeats: true)
    }
    
    @objc func clearPeripheralDevices(){
        
        visibleDevices = cachedDevices
        cachedDevices.removeAll()
        DispatchQueue.main.async {
            self.tableViewGT.reloadData()
        }
    }
    
    func updateAdvertisingDataNearbySearch() {
        
        if (peripheralManager.isAdvertising) {
            peripheralManager.stopAdvertising()
        }
        
        let userData = GTUserData()
        let advertisementData = String(userData.UUID.replacingOccurrences(of: "-", with: "").prefix(8).lowercased())
        
        conversationViewModel.addAdvertisingUUID(advertisinguuid: advertisementData, uuid: UIDevice.current.identifierForVendor!.uuidString) { success, err in
            
            if let err = err {
                print("Error writing document: \(err)")
                return
            }
            
            self.peripheralManager.startAdvertising([CBAdvertisementDataServiceUUIDsKey:[GTConstants.SERVICE_UUID], CBAdvertisementDataLocalNameKey: advertisementData])
        }
    }
    
    func addOrUpdatePeripheralList(device: NearbyDeviceGT, list: inout Array<NearbyDeviceGT>) {
        
        if !list.contains(where: { $0.peripheral.identifier == device.peripheral.identifier }) {
            
            list.append(device)
            
            let advertisinguuid = device.name
            
            conversationViewModel.getNearbyDeviceUUIDByAdvertisingUUID(advertisinguuid: advertisinguuid) { uuid, err in
                if let err = err {
                    print("Error writing document: \(err)")
                    return
                }
                
                if let nearbydeviceuuid = uuid {
                    self.conversationViewModel.getConversationByUUID(uuid: nearbydeviceuuid) { conversations in
                        
                        var convCode: [String] = []
                        
                        conversations?.forEach { conversation in
                            convCode.append(conversation.conversationcode!)
                        }
                        
                        self.conversationCodes = Array(Set(convCode))
                        
                        DispatchQueue.main.async {
                            self.tableViewGT.reloadData()
                        }
                    }
                }
            }
        }
        else if list.contains(where: { $0.peripheral.identifier == device.peripheral.identifier
            && $0.name == "unknown"}) && device.name != "unknown" {
            for index in 0..<list.count {
                
                if (list[index].peripheral.identifier == device.peripheral.identifier) {
                    
                    list[index].name = device.name
                    
                    let advertisinguuid = device.name
                    
                    conversationViewModel.getNearbyDeviceUUIDByAdvertisingUUID(advertisinguuid: advertisinguuid) { uuid, err in
                        if let err = err {
                            print("Error writing document: \(err)")
                            return
                        }
                        if let nearbydeviceuuid = uuid {
                            
                            var convCount: Int = 0
                            var convCounter: Int = 1
                            
                            self.conversationViewModel.getConversationByUUID(uuid: nearbydeviceuuid) { conversations in
                                
                                guard let conversations = conversations else { return }
                                
                                var convCode: [String] = []
                                convCount = conversations.count
                                conversations.forEach { conversation in
                                    convCode.append(conversation.conversationcode!)
                                    
                                    if convCount == convCounter {
                                        
                                        let uniqueConvCode: [String] = Array(Set(convCode))
                                        
                                        for i in 0..<uniqueConvCode.count {
                                            self.conversationChatViewModel.conversationHasMessages(convCode: uniqueConvCode[i]) { hasMessage in
                                                
                                                guard let hasMessage = hasMessage else { return }
                                                
                                                if hasMessage {
                                                    convCode.append(conversation.conversationcode!)
                                                }
                                            }
                                        }
                                        
                                        self.conversationCodes = Array(Set(convCode))
                                        
                                        DispatchQueue.main.async {
                                            self.tableViewGT.reloadData()
                                        }
                                    }
                                    
                                    convCounter += 1
                                }
                            }
                        }
                    }
                    break
                }
            }
            
        }
    }
    
    func startScanning() -> Void {
        // Remove prior data
        // Start Scanning
        centralManager = CBCentralManager(delegate: self, queue: DispatchQueue.main)
        
        visibleDevices = cachedDevices
        cachedDevices.removeAll()
        DispatchQueue.main.async {
            self.tableViewGT.reloadData()
        }
    }
    
    func stopScanning() -> Void {
        centralManager?.stopScan()
    }
    
    func setupConstraintsNearbySearchVC() {
       
        view.addSubview(dimmedView)
        view.addSubview(containerView)
        dimmedView.translatesAutoresizingMaskIntoConstraints = false
        containerView.translatesAutoresizingMaskIntoConstraints = false
        
        containerView.addSubview(expandViewGT)
        containerView.addSubview(labelNearbySessionGT)
        containerView.addSubview(switchNearbySessionGT)
        containerView.addSubview(viewDeviderGT)
        containerView.addSubview(spinnerViewGT)
        containerView.addSubview(labelNearbySearchGT)
        containerView.addSubview(tableViewGT)
        
        // Set static constraints
        NSLayoutConstraint.activate([
            // set dimmedView edges to superview
            dimmedView.topAnchor.constraint(equalTo: view.topAnchor),
            dimmedView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: 0),
            dimmedView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            dimmedView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: 0),
            
            expandViewGT.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            expandViewGT.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 5.0),
            
            labelNearbySessionGT.topAnchor.constraint(equalTo: expandViewGT.bottomAnchor, constant: 20.0),
            labelNearbySessionGT.leftAnchor.constraint(equalTo: containerView.leftAnchor, constant: 20.0),
            
            switchNearbySessionGT.topAnchor.constraint(equalTo: expandViewGT.bottomAnchor, constant: 20.0),
            switchNearbySessionGT.rightAnchor.constraint(equalTo: containerView.rightAnchor, constant: -20.0),
            switchNearbySessionGT.widthAnchor.constraint(equalToConstant: 55),
            switchNearbySessionGT.heightAnchor.constraint(equalToConstant: 55),
            
            viewDeviderGT.topAnchor.constraint(equalTo: switchNearbySessionGT.bottomAnchor, constant: 1.0),
            viewDeviderGT.leftAnchor.constraint(equalTo: containerView.leftAnchor, constant: 20),
            viewDeviderGT.rightAnchor.constraint(equalTo: containerView.rightAnchor, constant: -20),
            viewDeviderGT.heightAnchor.constraint(equalToConstant: 1),
            viewDeviderGT.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            
            spinnerViewGT.topAnchor.constraint(equalTo: viewDeviderGT.bottomAnchor, constant: 20.0),
            spinnerViewGT.leftAnchor.constraint(equalTo: containerView.leftAnchor, constant: 20.0),
            spinnerViewGT.widthAnchor.constraint(equalToConstant: 22),
            spinnerViewGT.heightAnchor.constraint(equalToConstant: 22),
            
            labelNearbySearchGT.topAnchor.constraint(equalTo: viewDeviderGT.bottomAnchor, constant: 20.0),
            labelNearbySearchGT.leftAnchor.constraint(equalTo: spinnerViewGT.rightAnchor, constant: 20.0),
            
            tableViewGT.topAnchor.constraint(equalTo: spinnerViewGT.bottomAnchor, constant: 20.0),
            tableViewGT.leftAnchor.constraint(equalTo: containerView.leftAnchor, constant: 20.0),
            //tableViewGT.rightAnchor.constraint(equalTo: containerView.rightAnchor, constant: -20.0),
            tableViewGT.widthAnchor.constraint(equalToConstant: UIScreen.main.bounds.width-40),
            tableViewGT.heightAnchor.constraint(equalToConstant: 160.0),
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
    
    func setupPanGestureNearbySearchVC() {
        // add pan gesture recognizer to the view controller's view (the whole screen)
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(self.handlePanGestureNearbySearchVC(gesture:)))
        // change to false to immediately listen on gesture movement
        panGesture.delaysTouchesBegan = false
        panGesture.delaysTouchesEnded = false
        view.addGestureRecognizer(panGesture)
    }
    
    // MARK: Pan gesture handler
    @objc func handlePanGestureNearbySearchVC(gesture: UIPanGestureRecognizer) {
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
                self.animateDismissViewNearbySearch()
            }
            else if newHeight < defaultHeight {
                // Condition 2: If new height is below default, animate back to default
                animateContainerHeightNearbySearchVC(defaultHeight)
            }
            else if newHeight < maximumContainerHeight && isDraggingDown {
                // Condition 3: If new height is below max and going down, set to default height
                animateContainerHeightNearbySearchVC(defaultHeight)
            }
            else if newHeight > defaultHeight && !isDraggingDown {
                // Condition 4: If new height is below max and going up, set to max height at top
                animateContainerHeightNearbySearchVC(maximumContainerHeight)
            }
        default:
            break
        }
    }
    
    @objc func closeNearbySearchVCDimmedView() {
        animateDismissViewNearbySearch()
    }
    
    func animateContainerHeightNearbySearchVC(_ height: CGFloat) {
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
    func animatePresentContainerNearbySearchVC() {
        // update bottom constraint in animation block
        UIView.animate(withDuration: 0.3) {
            self.containerViewBottomConstraint?.constant = 0
            // call this to trigger refresh constraint
            self.view.layoutIfNeeded()
        }
    }
    
    func animateShowDimmedViewNearbySearchVC() {
        dimmedView.alpha = 0
        UIView.animate(withDuration: 0.4) {
            self.dimmedView.alpha = self.maxDimmedAlpha
        }
    }
    
    func animateDismissViewNearbySearch() {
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
    
    @objc func switchNearbySessionTapped(_ sender: UISwitch) {
        if sender.isOn {
            viewDeviderGT.isHidden = false
            spinnerViewGT.isHidden = false
            labelNearbySearchGT.isHidden = false
            tableViewGT.isHidden = false
            self.startScanning()
        } else {
            viewDeviderGT.isHidden = true
            spinnerViewGT.isHidden = true
            labelNearbySearchGT.isHidden = true
            tableViewGT.isHidden = true
            self.stopScanning()
        }
    }
}

extension GTNearbySearchVC: GTJoinConversationWithCodeVCDelegate {
    
    func dismissGTJoinConversationWithCodeVC(_ dismiss: Bool, _ conversationcode: String) {
        self.delegate?.dismissGTNearbySearchVC(true, conversationcode)
    }
}

extension GTNearbySearchVC: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        setConversationCodeGT(conversationCode: conversationCodes[indexPath.row])
        
        weak var pvc = self.parent
        pvc?.self.removeTopChildViewController()
        self.dismiss(animated: false, completion: {
            let vc = GTEnterConvRoomVC()
            vc.conversationCode = self.conversationCodes[indexPath.row]
            pvc?.navigationController?.pushViewController(vc, animated: true)
        })
    }
}

extension GTNearbySearchVC: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        //return visibleDevices.count
        return conversationCodes.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "nearbySessionCell", for: indexPath as IndexPath) as! NearbySessionCell
        
        cell.labelName?.text = conversationCodes[indexPath.row]
        
        return cell
    }
}

extension GTNearbySearchVC : CBPeripheralManagerDelegate {
    
    func peripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) {
        
        if (peripheral.state == .poweredOn){
            
            updateAdvertisingDataNearbySearch()
        }
    }
}

extension GTNearbySearchVC : CBCentralManagerDelegate {
    
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if (central.state == .poweredOn){
            
            self.centralManager?.scanForPeripherals(withServices: [GTConstants.SERVICE_UUID], options: [CBCentralManagerScanOptionAllowDuplicatesKey : true])
            
        }
    }
    
    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber) {
        
        var peripheralName = cachedPeripheralNames[peripheral.identifier.description] ?? "unknown"
        
        if let advertisementName = advertisementData[CBAdvertisementDataLocalNameKey] as? String {
            peripheralName = advertisementName
            cachedPeripheralNames[peripheral.identifier.description] = peripheralName
        }
        
        let device = NearbyDeviceGT(peripheral: peripheral, name: peripheralName)
        
        self.addOrUpdatePeripheralList(device: device, list: &visibleDevices)
        self.addOrUpdatePeripheralList(device: device, list: &cachedDevices)
    }
}

