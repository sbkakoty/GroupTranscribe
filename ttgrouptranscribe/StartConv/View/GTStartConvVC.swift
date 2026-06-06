//
//  GTStartConvVC.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 07/12/22.
//

import UIKit
import FirebaseFirestore
import AVFoundation
import Alamofire

class GTStartConvVC: UIViewController, UITextFieldDelegate, CAAnimationDelegate {
    
    private static var uuid = UIDevice.current.identifierForVendor!.uuidString
    
    var conversationCode: String?
    
    let defaultLocalizer = LocalizeUtilsGT.defaultLocalizer
    private var lastKeyboardOffset: CGFloat = 0.0
    
    private var conversationViewModel = ConversationViewModel()
    private var conversationChatViewModel = ConversationChatViewModel()
    private var conversationUserCount: Int = 1
    
    private var totalSecond = Int()
    private var timer:Timer?
    private var counter = 0
    private var activityTimer = Timer()
    
    private var chatUsers = [ChatUser]()
    private var chatUsersAvatarColor: [UserAvatarColor]?
    private var chatMessages = [ChatMessage]()
    private var sourceLanguageCode: String?
    private var targetLanguageCode = "en"
    
    private var audioData = NSMutableData()
    private var isRecording: Bool = false
    private var animator: UIViewPropertyAnimator!
    private var audioRecorder: AVAudioRecorder?
    
    private lazy var masterView: UIView = {
        let view = UINib(nibName: "MasterViewStartConv", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! UIView
        view.frame = UIScreen.main.bounds
        view.tag = 1
        view.backgroundColor = UIColor(hex: getBackgroundColorGT())!
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    let conversationCreateTimeLabel: UILabel = {
        let label = UILabel()
        label.tag = 21
        label.textAlignment = .center
        label.textColor = UIColor(hex: "#A092AB")
        label.font = UIFont.preferredFont(forTextStyle: .body)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let conversationCreatedByLabel: UILabel = {
        let label = UILabel()
        label.tag = 22
        label.textAlignment = .center
        label.textColor = UIColor(hex: "#A092AB")
        label.font = UIFont.preferredFont(forTextStyle: .body)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var spinnerViewGT: SpinnerViewGT = {
        let view = SpinnerViewGT()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
        return view
    }()
    
    private lazy var bottomActionPanel: UIView = {
        let customView = UIView()
        customView.translatesAutoresizingMaskIntoConstraints = false
        customView.backgroundColor = UIColor(hex: "#FFFFFF")!
        return customView
    }()
    
    lazy private var buttonKeyboardInputGT: UIButton = {
        let button = UIButton(type: .system)
        button.tintColor = UIColor(hex: "#000000")
        button.setImage(UIImage(named: "img_keyboard")?.withRenderingMode(.alwaysTemplate), for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(buttonKeyboardInputGTTapped), for: .touchUpInside)
        button.isUserInteractionEnabled = true
        return button
    }()
    
    lazy private var buttonInviteGT: UIButton = {
        let button = UIButton(type: .system)
        button.tintColor = UIColor(hex: "#000000")
        button.setImage(UIImage(named: "img_invite")?.withRenderingMode(.alwaysTemplate), for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(buttonInviteGTTapped), for: .touchUpInside)
        button.isUserInteractionEnabled = true
        return button
    }()
    
    lazy private var buttonMicGT: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(named: "img_mic")?.withRenderingMode(.alwaysTemplate), for: .normal)
        button.backgroundColor = UIColor(hex: "#EAE1EB")
        button.tintColor = .white
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(buttonMicGTTapped), for: .touchUpInside)
        button.isUserInteractionEnabled = true
        button.layer.cornerRadius = 16
        button.alpha = 0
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
    
    private lazy var textFieldChatMessage: UITextField = {
        let view = UITextField()
        view.font = UIFont.preferredFont(forTextStyle: .body)
        view.textColor = UIColor(hex: getContentColorGT(), alpha: 0.9)
        view.textAlignment = .left
        view.layer.borderColor = UIColor(hex: "#A092AB")?.cgColor
        view.layer.borderWidth = 1
        view.layer.cornerRadius = 24
        view.translatesAutoresizingMaskIntoConstraints = false
        view.alpha = 0
        view.delegate = self
        view.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 42, height: view.frame.height))
        view.leftViewMode = .always
        view.rightView = UIView(frame: CGRect(x: 0, y: 0, width: 42, height: view.frame.height))
        view.rightViewMode = .always
        return view
    }()
    
    lazy private var buttonSendMessageGT: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(named: "img_send_message")?.withRenderingMode(.alwaysTemplate), for: .normal)
        button.backgroundColor = UIColor(hex: "#EAE1EB")
        button.tintColor = .white
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(buttonSendMessageGTTapped), for: .touchUpInside)
        button.isUserInteractionEnabled = true
        button.layer.cornerRadius = 16
        button.alpha = 0
        return button
    }()
    
    private lazy var layout: LayoutChatMessage = {
        let layout = LayoutChatMessage()
        layout.estimatedItemSize = UICollectionViewFlowLayout.automaticSize
        layout.minimumInteritemSpacing = 0
        layout.minimumLineSpacing = 0
        return layout
    }()
    
    private lazy var collectionViewChatGT: UICollectionView = {
        let view = UICollectionView()
        view.backgroundColor = UIColor(hex: getBackgroundColorGT())
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private var refresher: UIRefreshControl?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let fullDirPath = getDocumentsDirectory().appendingPathComponent("audio_files")
        let audioFileURL = fullDirPath.appendingPathComponent("\(UUID().uuidString).m4a") as URL
        
        do {
            try FileManager.default.createDirectory(atPath: fullDirPath.path, withIntermediateDirectories: true, attributes: nil)
        } catch {
            print(error.localizedDescription)
        }
        
        // Setup audio session
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(AVAudioSession.Category.playAndRecord, mode: .default)
        } catch _ {
            print("AVAudioSession Error")
        }
        
        // Define the recorder setting
        let recorderSetting = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 12000,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        
        audioRecorder = try? AVAudioRecorder(url: audioFileURL, settings: recorderSetting)
        audioRecorder?.delegate = self
        audioRecorder?.isMeteringEnabled = true
        audioRecorder?.prepareToRecord()
        
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShowStartConversation), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHideStartConversationVC), name: UIResponder.keyboardWillHideNotification, object: nil)
        
        setupConstraintsStartConversationVC()
        setUpBottomActionPanelStartConvVC()
        
        startNewConversation()
        
        timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(tickStartConversation), userInfo: nil, repeats: true)
        
        // tap gesture on dimmed view to dismiss
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.viewTappedStartConversationVC))
        masterView.addGestureRecognizer(tapGesture)
        
        let tapGesture2 = UITapGestureRecognizer(target: self, action: #selector(resetTimer))
        bottomActionPanel.addGestureRecognizer(tapGesture2)
        
        activityTimer = Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { [weak self] activityTimer in
            self?.notifyInactivityStartConversationVC(activityTimer)
        }
    }
    
    func startNewConversation() {
        
        self.navigationItem.setHidesBackButton(true, animated: false)
        
        let timestamp = NSDate().timeIntervalSince1970
        let myTimeInterval = TimeInterval(timestamp)
        let time = NSDate(timeIntervalSince1970: TimeInterval(myTimeInterval))
        
        conversationCode = randomStringGT(length: 5)
        
        conversationViewModel.addNewConversation(conversationcode: conversationCode, hostname: getUserNameGT(), hostuuid: GTStartConvVC.uuid, createdat: time, isactive: true) { success, err in
            
            if success {
                
                setConversationCodeGT(conversationCode: self.conversationCode!)
                
                let formatter = DateFormatter()
                formatter.dateFormat = "HH:mm"
                let createdAtStr = formatter.string(from: Date())
                
                self.conversationCreateTimeLabel.text = createdAtStr
                self.conversationCreatedByLabel.text = "\(getUserNameGT()) create a conversation"
                
                self.joinConversation()
                
                self.setNavBarStartConvVC(title: self.conversationCode)
                
                self.buttonKeyboardInputGT.isUserInteractionEnabled = true
                self.buttonInviteGT.isUserInteractionEnabled = true
                self.buttonJoinGT.isUserInteractionEnabled = true
            } else {
                
                self.startNewConversation()
            }
        }
    }
    
    func joinConversation() {
        
        let timestamp = NSDate().timeIntervalSince1970
        let myTimeInterval = TimeInterval(timestamp)
        let time = NSDate(timeIntervalSince1970: TimeInterval(myTimeInterval))
        
        self.conversationChatViewModel.joinConversation(conversationcode: getConversationCodeGT(), username: getUserNameGT(), uuid: GTStartConvVC.uuid, joinedat: time){ success, err in
            if let err = err {
                print("Error writing document in joinConversation: \(err)")
                return
            }
        }
    }
    
    func getConversationActiveUsers() {
        
        spinnerViewGT.isHidden = false
        self.navigationItem.setHidesBackButton(true, animated: false)
        
        conversationViewModel.getConversationActiveUsers(convCode: getConversationCodeGT()) { users in
            
            self.spinnerViewGT.isHidden = true
            
            guard let users = users else { return }
            
            var chatUsers: [ChatUser]?
            var userCount: Int = 0
            
            for user in users {
                
                if !user.uuid!.isEmpty && user.uuid == GTStartConvVC.uuid {
                    setUserNameGT(userName: user.username!)
                }
                
                if !user.uuid!.isEmpty && !user.username!.isEmpty {
                    chatUsers?.append(user)
                    userCount += 1
                }
            }
            
            self.conversationUserCount = userCount
            self.conversationCode = getConversationCodeGT()
            
            self.setNavBarStartConvVC(title: self.conversationCode)
        }
    }
    
    func getConversationUsersAvatarColors() {
        
        self.navigationItem.setHidesBackButton(true, animated: false)
        
        conversationChatViewModel.getConversationUsersAvatarColors(convCode: getConversationCodeGT()) { usersAvatarColor in
            
            self.chatUsersAvatarColor = usersAvatarColor!
        }
    }
    
    func getConversationNewlyJoinedUsers() {
        
        conversationChatViewModel.getConversationNewlyJoinedUsers(convCode: getConversationCodeGT()) { newlyJoinedUsers in
            
            for newlyJoinedUser in newlyJoinedUsers! {
                if (newlyJoinedUser.uuid != GTStartConvVC.uuid) {
                    let formatter = DateFormatter()
                    formatter.dateFormat = "dd MMM, yyyy HH:mm"
                    let joinedAt = formatter.date(from: newlyJoinedUser.joinedat!)
                    formatter.dateFormat = "yyyy-MM-dd"
                    let currentDateStr = formatter.string(from: Date())
                    let joinedDateStr = formatter.string(from: joinedAt!)
                    //let currentDate = formatter.date(from: currentDateStr)
                    //let resignedDate = formatter.date(from: joinedDateStr)
                    
                    if currentDateStr == joinedDateStr && !self.chatMessages.contains(where: {$0.uuid == newlyJoinedUser.uuid! && $0.username == newlyJoinedUser.username! && $0.joined == true}) {
                        
                        self.chatMessages.append(ChatMessage(messageInUserLanguage: "", messageInEnglish: "", conversationcode: "", hostname: "", hostuuid: "", uuid: newlyJoinedUser.uuid!, username: newlyJoinedUser.username!, createdat: joinedAt!, joined: true, joinedat: newlyJoinedUser.joinedat!, leave: false, leftat: ""))
                        self.collectionViewChatGT.reloadData()
                        self.scrollCollectionViewToBottom()
                     }
                }
            }
        }
    }
    
    func getConversationResignedUsers() {
        
        conversationChatViewModel.getConversationResignedUsers(convCode: getConversationCodeGT()) { resignedUsers in
            
            for resignedUser in resignedUsers! {
                if (resignedUser.uuid != GTStartConvVC.uuid) {
                    let formatter = DateFormatter()
                    formatter.dateFormat = "dd MMM, yyyy HH:mm"
                    let resignedAt = formatter.date(from: resignedUser.resignedat!)
                    formatter.dateFormat = "yyyy-MM-dd"
                    let currentDateStr = formatter.string(from: Date())
                    let resignedDateStr = formatter.string(from: resignedAt!)
                    //let currentDate = formatter.date(from: currentDateStr)
                    //let resignedDate = formatter.date(from: resignedDateStr)
                    
                    if currentDateStr == resignedDateStr && !self.chatMessages.contains(where: {$0.uuid == resignedUser.uuid! && $0.username == resignedUser.username! && $0.leave == true}) {
                        
                        self.chatMessages.append(ChatMessage(messageInUserLanguage: "", messageInEnglish: "", conversationcode: "", hostname: "", hostuuid: "", uuid: resignedUser.uuid!, username: resignedUser.username!, createdat: resignedAt!, joined: false, joinedat: "", leave: true, leftat: resignedUser.resignedat!))
                        
                        self.collectionViewChatGT.reloadData()
                        self.scrollCollectionViewToBottom()
                     }
                }
            }
        }
    }
    
    func setNavBarStartConvVC(title: String?) {
        
        let navTitle = UILabel()
        navTitle.text = ""
        navTitle.font = UIFont.preferredFont(forTextStyle: .title1)
        navTitle.textColor = UIColor(hex: "#000000")!
        self.navigationItem.titleView = navTitle
        
        let leftButton = UIBarButtonItem()
        let leftButtonView = UIImageView(frame: CGRect(x: 0, y: 5, width: 10, height: 16))
        leftButtonView.image = UIImage(named: "img_back")?.withRenderingMode(.alwaysTemplate)
        leftButtonView.tintColor = UIColor(hex: "#000000")!
        
        let leftLabel = UILabel(frame: CGRect(x: 32, y: 0, width: 90, height: 28))
        leftLabel.text = title
        leftLabel.font = UIFont.preferredFont(forTextStyle: .title2)
        leftLabel.textColor = UIColor(hex: "#000000")!
        leftLabel.adjustsFontForContentSizeCategory = false
        
        let leftView = UIButton(frame: CGRect(x: 0, y: 0, width: 170, height: 25))
        leftView.addSubview(leftButtonView)
        leftView.addSubview(leftLabel)
        leftView.addTarget(self, action: #selector(leaveStartConvVC), for: .touchUpInside)
        leftButton.customView = leftView
        
        let rightTimeLabel = UILabel(frame: CGRect(x: 0, y: 0, width: 80, height: 28))
        rightTimeLabel.tag = 100
        rightTimeLabel.text = "00:00:00"
        rightTimeLabel.textColor = UIColor(hex: "#999999")
        rightTimeLabel.textAlignment = .center
        rightTimeLabel.font = UIFont.preferredFont(forTextStyle: .body)
        rightTimeLabel.adjustsFontForContentSizeCategory = false
        rightTimeLabel.isUserInteractionEnabled = false
        
        let counterBadgeTapGesture = UITapGestureRecognizer(target: self, action: #selector(counterBadgeLabelTapped(tapGestureRecognizer:)))
        let rightImageView = UIImageView(frame: CGRect(x: 80, y: 0, width: 28, height: 28))
        rightImageView.image = UIImage(named: "img_person")?.withRenderingMode(.alwaysTemplate)
        rightImageView.tintColor = UIColor(hex: "#000000")!
        rightImageView.isUserInteractionEnabled = true
        rightImageView.addGestureRecognizer(counterBadgeTapGesture)
        
        let counterBadge = CALayer()
        counterBadge.backgroundColor = UIColor(hex: "#2F36EE")?.cgColor
        counterBadge.frame = CGRect(x: 93, y: 8, width: 22, height: 22)
        counterBadge.cornerRadius = 12
        
        let counterBadgeLabel = UILabel(frame: CGRect(x: 94, y: 8, width: 20, height: 20))
        counterBadgeLabel.tag = 101
        counterBadgeLabel.text = "\(self.conversationUserCount)"
        counterBadgeLabel.textColor = UIColor(hex: "#FFFFFF")
        counterBadgeLabel.textAlignment = .center
        counterBadgeLabel.font = UIFont.preferredFont(forTextStyle: .body)
        counterBadgeLabel.adjustsFontForContentSizeCategory = false
        counterBadgeLabel.isUserInteractionEnabled = true
        counterBadgeLabel.addGestureRecognizer(counterBadgeTapGesture)
        
        let rightView = UIButton(frame: CGRect(x: 0, y: 0, width: 114, height: 28))
        rightView.addSubview(rightTimeLabel)
        rightView.layer.addSublayer(counterBadge)
        rightView.addSubview(rightImageView)
        rightView.addSubview(counterBadgeLabel)
        
        let rightButton = UIBarButtonItem()
        rightButton.customView = rightView
        self.navigationItem.leftBarButtonItem  = leftButton
        self.navigationItem.rightBarButtonItem = rightButton
        
        self.navigationController?.navigationBar.semanticContentAttribute = .forceLeftToRight
        
        timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(tickStartConversation), userInfo: nil, repeats: true)
    }
    
    func setupConstraintsStartConversationVC() {
        
        self.view.backgroundColor = UIColor(hex: getBackgroundColorGT())
        self.masterView.backgroundColor = UIColor(hex: getBackgroundColorGT())
        view.addSubview(masterView)
        masterView.addSubview(conversationCreateTimeLabel)
        masterView.addSubview(conversationCreatedByLabel)
        masterView.addSubview(spinnerViewGT)
        
        collectionViewChatGT = UICollectionView(frame: CGRect(x: 10, y: 60, width: UIScreen.main.bounds.width-20, height: UIScreen.main.bounds.height), collectionViewLayout: layout)
        collectionViewChatGT.register(UINib(nibName: "GTChatMessageCell", bundle: nil), forCellWithReuseIdentifier: "chatMessageCell")
        collectionViewChatGT.backgroundColor = UIColor(hex: getBackgroundColorGT())
        collectionViewChatGT.contentInset.top = 0
        collectionViewChatGT.contentInset.bottom = 215
        collectionViewChatGT.contentInsetAdjustmentBehavior = .always
        collectionViewChatGT.showsVerticalScrollIndicator = false
        
        self.layout.delegate = self
        self.collectionViewChatGT.delegate = self
        self.collectionViewChatGT.dataSource = self
        
        refresher = UIRefreshControl()
        refresher?.addTarget(self, action: #selector(reloadStartConversationData), for: .valueChanged)
        collectionViewChatGT.refreshControl = refresher
        collectionViewChatGT.alwaysBounceVertical = true
        masterView.addSubview(collectionViewChatGT)
        
        let safeArea = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            masterView.topAnchor.constraint(equalTo: safeArea.topAnchor),
            masterView.leftAnchor.constraint(equalTo: safeArea.leftAnchor),
            masterView.rightAnchor.constraint(equalTo: safeArea.rightAnchor),
            masterView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            conversationCreateTimeLabel.topAnchor.constraint(equalTo: masterView.topAnchor),
            conversationCreateTimeLabel.centerXAnchor.constraint(equalTo: masterView.centerXAnchor),
            conversationCreateTimeLabel.widthAnchor.constraint(equalToConstant: masterView.bounds.width),
            
            conversationCreatedByLabel.topAnchor.constraint(equalTo: conversationCreateTimeLabel.bottomAnchor, constant: 10),
            conversationCreatedByLabel.centerXAnchor.constraint(equalTo: masterView.centerXAnchor),
            conversationCreatedByLabel.widthAnchor.constraint(equalToConstant: masterView.bounds.width),
            
            spinnerViewGT.centerXAnchor.constraint(equalTo: masterView.centerXAnchor),
            spinnerViewGT.centerYAnchor.constraint(equalTo: masterView.centerYAnchor),
            spinnerViewGT.widthAnchor.constraint(equalToConstant: 22),
            spinnerViewGT.heightAnchor.constraint(equalToConstant: 22),
        ])
    }
    
    func setUpBottomActionPanelStartConvVC() {
        
        buttonJoinGT.setTitle(self.defaultLocalizer.stringForKey(key: "buttonJoin"), for: .normal)
        masterView.addSubview(bottomActionPanel)
        bottomActionPanel.addSubview(buttonKeyboardInputGT)
        bottomActionPanel.addSubview(textFieldChatMessage)
        bottomActionPanel.addSubview(buttonSendMessageGT)
        bottomActionPanel.addSubview(buttonInviteGT)
        bottomActionPanel.addSubview(buttonMicGT)
        bottomActionPanel.addSubview(buttonJoinGT)
        
        NSLayoutConstraint.activate([
            bottomActionPanel.bottomAnchor.constraint(equalTo: masterView.bottomAnchor),
            bottomActionPanel.widthAnchor.constraint(equalTo: masterView.widthAnchor),
            bottomActionPanel.centerXAnchor.constraint(equalTo: masterView.centerXAnchor),
            bottomActionPanel.heightAnchor.constraint(equalToConstant: 100),
            
            buttonKeyboardInputGT.leftAnchor.constraint(equalTo: bottomActionPanel.leftAnchor, constant: 10),
            buttonKeyboardInputGT.centerYAnchor.constraint(equalTo: bottomActionPanel.centerYAnchor),
            buttonKeyboardInputGT.widthAnchor.constraint(equalToConstant: 28),
            buttonKeyboardInputGT.heightAnchor.constraint(equalToConstant: 28),
            
            buttonInviteGT.centerXAnchor.constraint(equalTo: bottomActionPanel.centerXAnchor, constant: -20),
            buttonInviteGT.centerYAnchor.constraint(equalTo: bottomActionPanel.centerYAnchor),
            buttonInviteGT.widthAnchor.constraint(equalToConstant: 28),
            buttonInviteGT.heightAnchor.constraint(equalToConstant: 28),
            
            textFieldChatMessage.leftAnchor.constraint(equalTo: buttonKeyboardInputGT.rightAnchor, constant: 10),
            textFieldChatMessage.centerYAnchor.constraint(equalTo: bottomActionPanel.centerYAnchor),
            textFieldChatMessage.widthAnchor.constraint(equalToConstant: masterView.bounds.width-138),
            textFieldChatMessage.heightAnchor.constraint(equalToConstant: 48),
            
            buttonSendMessageGT.rightAnchor.constraint(equalTo: textFieldChatMessage.rightAnchor, constant: -5),
            buttonSendMessageGT.centerYAnchor.constraint(equalTo: bottomActionPanel.centerYAnchor),
            buttonSendMessageGT.widthAnchor.constraint(equalToConstant: 32),
            buttonSendMessageGT.heightAnchor.constraint(equalToConstant: 32),
            
            buttonMicGT.leftAnchor.constraint(equalTo: textFieldChatMessage.leftAnchor, constant: 5),
            buttonMicGT.centerYAnchor.constraint(equalTo: bottomActionPanel.centerYAnchor),
            buttonMicGT.widthAnchor.constraint(equalToConstant: 32),
            buttonMicGT.heightAnchor.constraint(equalToConstant: 32),
            
            buttonJoinGT.rightAnchor.constraint(equalTo: bottomActionPanel.rightAnchor, constant: -10),
            buttonJoinGT.centerYAnchor.constraint(equalTo: bottomActionPanel.centerYAnchor),
            buttonJoinGT.widthAnchor.constraint(equalToConstant: 70),
            buttonJoinGT.heightAnchor.constraint(equalToConstant: 45),
        ])
    }
    
    @objc func viewTappedStartConversationVC() {
        
        animateViewStartConversation()
    }
    
    func animateViewStartConversation() {
        UIView.animate(withDuration: 0.6) {
            self.textFieldChatMessage.alpha = 0
            self.buttonSendMessageGT.alpha = 0
            self.buttonMicGT.alpha = 0
        } completion: { _ in
            
            self.buttonInviteGT.alpha = 1
        }
        // hide main view by updating bottom constraint in animation block
        UIView.animate(withDuration: 0.5) {
            self.textFieldChatMessage.resignFirstResponder()
            if self.bottomActionPanel.frame.origin.y != (self.masterView.bounds.height-100) {
                self.bottomActionPanel.frame.origin.y += self.lastKeyboardOffset
            }
        }
    }
    
    @objc func tickStartConversation(_ timer: Timer) {
        
        if let foundView =  self.navigationItem.rightBarButtonItem?.customView!.viewWithTag(100) as? UILabel {
            
            let (h,m,s) = convertSecondsToHoursMinutesSeconds(counter)
            let hours = h > 9 ? "\(h)" : "0\(h)"
            let minutes = m > 9 ? "\(m)" : "0\(m)"
            let seconds = s > 9 ? "\(s)" : "0\(s)"
            let dateString = "\(hours):\(minutes):\(seconds)"
            foundView.text = dateString
        }
        
        counter += 1
    }

    @objc func leaveStartConvVC(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @objc func counterBadgeLabelTapped(tapGestureRecognizer: UITapGestureRecognizer)
    {
        self.removeTopChildViewController()
        buttonKeyboardInputGT.alpha = 1
        buttonInviteGT.alpha = 1
        buttonJoinGT.alpha = 1
        let vc = GTViewParticipantsVC()
        vc.view.frame = CGRect(x: 0, y: 0, width: self.view.bounds.width, height: self.view.bounds.height-100)
        self.addChildViewController(vc)
    }
    
    @objc func buttonKeyboardInputGTTapped(_ sender: UIButton) {
        
        self.removeTopChildViewController()
        textFieldChatMessage.becomeFirstResponder()
        buttonInviteGT.alpha = 0
        textFieldChatMessage.alpha = 1
        buttonSendMessageGT.alpha = 1
        buttonMicGT.alpha = 1
    }
    
    @objc func buttonInviteGTTapped(_ sender: UIButton) {
        
        self.removeTopChildViewController()
        textFieldChatMessage.resignFirstResponder()
        textFieldChatMessage.alpha = 0
        buttonSendMessageGT.alpha = 0
        buttonMicGT.alpha = 0
        buttonKeyboardInputGT.alpha = 0
        buttonInviteGT.alpha = 0
        let vc = GTInviteVC()
        vc.delegate = self
        vc.view.frame = CGRect(x: 0, y: 0, width: self.view.bounds.width, height: self.view.bounds.height-100)
        self.addChildViewController(vc)
    }
    
    @objc func buttonJoinGTTapped(_ sender: UIButton) {
        
        showHideBottomActionButtons()
        self.removeTopChildViewController()
        textFieldChatMessage.resignFirstResponder()
        textFieldChatMessage.alpha = 0
        buttonSendMessageGT.alpha = 0
        buttonMicGT.alpha = 0
        let vc = GTJoinConversationWithCodeVC()
        vc.delegate = self
        vc.view.frame = CGRect(x: 0, y: 0, width: self.view.bounds.width, height: self.view.bounds.height)
        self.addChildViewController(vc)
    }
    
    func startAnimationStartConversationVC(_ reversed: Bool = false) {
        
        buttonMicGT.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
        
        animator = UIViewPropertyAnimator(duration: 2.0, curve: .linear)
        animator.addAnimations {
            self.buttonMicGT.transform = CGAffineTransform(scaleX: 1, y: 1)
        }
        animator.addCompletion { _ in
            self.startAnimationStartConversationVC(!reversed)
        }
        animator.startAnimation()
    }

    func stopAnimationStartConversation() {
        animator.stopAnimation(true)
        buttonMicGT.resignFirstResponder()
        buttonMicGT.layer.removeAllAnimations()
        buttonMicGT.transform = CGAffineTransform(scaleX: 1, y: 1)
    }
    
    @objc func buttonMicGTTapped(_ sender: UIButton) {
        
        isRecording = !isRecording
        if isRecording {
            buttonMicGT.backgroundColor = UIColor(hex: "#A12EE8")
            
            if let recorder = audioRecorder {
                let audioSession = AVAudioSession.sharedInstance()
                                
                do {
                    try audioSession.setActive(true)
                } catch _ {
                }
                
                // Start recording
                recorder.record()
            }
            startAnimationStartConversationVC(true)
        } else {
            if let recorder = audioRecorder {
                if recorder.isRecording {
                    audioRecorder?.stop()
                    let audioSession = AVAudioSession.sharedInstance()
                    do {
                        try audioSession.setActive(false)
                    } catch _ {
                    }
                }
            }
            buttonMicGT.backgroundColor = UIColor(hex: "#EAE1EB")
            stopAnimationStartConversation()
        }
    }
    
    @objc func buttonSendMessageGTTapped(_ sender: UIButton) {
        
        sender.backgroundColor = UIColor(hex: "#A12EE8")
        
        let timestamp = NSDate().timeIntervalSince1970
        let myTimeInterval = TimeInterval(timestamp)
        let time = NSDate(timeIntervalSince1970: TimeInterval(myTimeInterval))
        let message = textFieldChatMessage.text
        
        if !message!.isEmpty {
            
            conversationChatViewModel.sendConversationMessage(conversationcode: getConversationCodeGT(), createdat: time, message: textFieldChatMessage.text, uuid: GTStartConvVC.uuid) { success, err in
            
            sender.backgroundColor = UIColor(hex: "#EAE1EB")
            
            if err != nil {
                let alert = UIAlertController(title: self.defaultLocalizer.stringForKey(key: "alertTitleSendMessage"), message: self.defaultLocalizer.stringForKey(key: "alertMessageSendMessage"), preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: self.defaultLocalizer.stringForKey(key: "alertButtonOK"), style: .default))
                self.present(alert, animated: true)
            } else {
                self.textFieldChatMessage.text = ""
                self.textFieldChatMessage.resignFirstResponder()
                self.buttonInviteGT.alpha = 1
                self.textFieldChatMessage.alpha = 0
                self.buttonSendMessageGT.alpha = 0
                self.buttonMicGT.alpha = 0
                if self.bottomActionPanel.frame.origin.y != (self.masterView.bounds.height-100) {
                    self.bottomActionPanel.frame.origin.y += self.lastKeyboardOffset
                }
                
                self.getConversationActiveUsers()
                self.getConversationUsersAvatarColors()
                self.getConversationMessages()
                self.getConversationNewlyJoinedUsers()
                self.getConversationResignedUsers()
            }
        }
        }
    }
    
    @objc func reloadStartConversationData(_ sender: UIRefreshControl) {
        
        getConversationMessages()
        getConversationNewlyJoinedUsers()
        getConversationResignedUsers()
    }
    
    @objc func notifyInactivityStartConversationVC(_ activitytimer: Timer) {
        
        let alert = UIAlertController(title: self.defaultLocalizer.stringForKey(key: "alertTitleSessionTimeout"), message: self.defaultLocalizer.stringForKey(key: "alertMessageSessionTimeout"), preferredStyle: .alert)
        
        let okAction = UIAlertAction(title: self.defaultLocalizer.stringForKey(key: "alertButtonOK"), style: .default , handler:{ UIAlertAction in
            
            let timestamp = NSDate().timeIntervalSince1970
            let myTimeInterval = TimeInterval(timestamp)
            let time = NSDate(timeIntervalSince1970: TimeInterval(myTimeInterval))
            
            self.conversationChatViewModel.leaveConversation(conversationcode: getConversationCodeGT(), username: getUserNameGT(), uuid: GTStartConvVC.uuid, resignedat: time){ success, err in
                if let err = err {
                    print("Error writing document in leaveConversation: \(err)")
                    return
                }
            }
            
            DispatchQueue.main.async {
                activitytimer.invalidate()
                self.navigationController?.popViewController(animated: true)
            }
        })
        
        alert.addAction(okAction)
        present(alert, animated: true)
    }
    
    @objc func resetTimer() {
       
        activityTimer.invalidate()
        activityTimer = Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { [weak self] activityTimer in
            self?.notifyInactivityStartConversationVC(activityTimer)
        }
    }
    
    @objc func keyboardWillShowStartConversation(notification: NSNotification) {
        
        buttonKeyboardInputGT.tintColor = UIColor(hex: "#2F36EE")
        
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            if bottomActionPanel.frame.origin.y == masterView.bounds.height-100 {
                lastKeyboardOffset = keyboardSize.height
                self.bottomActionPanel.frame.origin.y -= (keyboardSize.height)
            }
        }
    }

    @objc func keyboardWillHideStartConversationVC(notification: NSNotification) {
        
        buttonKeyboardInputGT.tintColor = UIColor(hex: "#000000")
        
        if bottomActionPanel.frame.origin.y != (masterView.bounds.height-100) {
            self.textFieldChatMessage.text = ""
            self.bottomActionPanel.frame.origin.y += lastKeyboardOffset
        }
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        resetTimer()
        return true
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        
        textField.text = ""
        textField.resignFirstResponder()
        animateViewStartConversation()
        return true
    }
    
    private func getConversationMessages() {
        
        conversationChatViewModel.getConversationMessages(convCode: getConversationCodeGT()) { (messages) in
            
            guard let messages: [ChatMessage] = messages else { return }
            
            self.chatMessages = messages
            
            if !self.chatMessages.isEmpty {
            
                self.translateChatMessages()
            }
        }
    }
    
    private func translateChatMessages() {
        
        var sourceMessageCount: Int = 0
        var loopCounter: Int = 0
        
        sourceMessageCount = self.chatMessages.count
        
        self.chatMessages.forEach { chatMessage in
            self.conversationChatViewModel.getUserNameByUUID(conversationcode: chatMessage.conversationcode, uuid: chatMessage.uuid) { username in
                
                guard let username = username else { return }
                
                chatMessage.username = username
                
                self.traslateChatMessage(textToTranslate: chatMessage.messageInUserLanguage!) { translatedMessage in
                    
                    guard let translatedMessage = translatedMessage else {
                        chatMessage.messageInEnglish = chatMessage.messageInUserLanguage!
                        return
                    }
                    
                    chatMessage.messageInEnglish = translatedMessage
                    
                    if loopCounter == sourceMessageCount {
                        
                        self.chatMessages.sort(by: { $0.createdat!.compare($1.createdat!) == .orderedAscending
                        })
                        
                        DispatchQueue.main.async {
                            
                            if ((self.refresher?.isRefreshing) != nil) {
                                self.refresher?.endRefreshing()
                            }
                            
                            if !self.chatMessages.isEmpty {
                                self.collectionViewChatGT.reloadData()
                                self.scrollCollectionViewToBottom()
                            }
                        }
                    }
                }
            }
            
            loopCounter += 1
        }
    }
    
    private func traslateChatMessage(textToTranslate: String, completion: @escaping (_ messageInEnglish: String?) -> Void) {
        self.translate(textToTranslate: textToTranslate) { translatedText in
            
            guard let translatedText = translatedText else {
                completion(textToTranslate)
                return
            }
            
            if translatedText.isEmpty {
                completion(textToTranslate)
            } else {
                completion(translatedText)
            }
        }
    }
    
    private func translate(textToTranslate: String?, completion: @escaping (_ translations: String?) -> Void) {
     
        let url = URL(string: "http://188.166.159.58/translator")
        let session = URLSession.shared
        // prepare json data
        let json: [String: Any] = [
            "text": textToTranslate!,
            "language": self.targetLanguageCode
        ]

        let jsonData = try? JSONSerialization.data(withJSONObject: json)
        
        // Set the URLRequest to POST and to the specified URL
        var urlRequest = URLRequest(url: url!)
        urlRequest.httpMethod = "POST"
        urlRequest.httpBody = jsonData
        
        // Send a POST request to the URL, with the data we created earlier
        let dataTask = session.dataTask(with: urlRequest){ responseData, response, error in
            if error == nil {
                let decoder = JSONDecoder()

                do {
                    let decoded = try decoder.decode(TranslatedText.self, from: responseData!)
                    guard let success = decoded.success else {
                        completion(textToTranslate)
                        return
                    }
                    
                    if success {
                        guard let translatedText = decoded.message else {
                            completion(textToTranslate)
                            return
                        }
                        
                        DispatchQueue.main.async {
                            completion(translatedText)
                        }
                    }
                } catch {
                    completion(textToTranslate)
                }
            }
        }
        
        dataTask.resume()
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        
        resetTimer()
    }
    
    private func scrollCollectionViewToBottom() {
        
        collectionViewChatGT.performBatchUpdates({
            let item = self.collectionView(self.collectionViewChatGT, numberOfItemsInSection: 0) - 1
            let lastItemIndex = IndexPath(item: item, section: 0)
            self.collectionViewChatGT.scrollToItem(at: lastItemIndex, at: .top, animated: false)
        }, completion: nil)
    }
    
    private func leaveConversation() {
        
        let timestamp = NSDate().timeIntervalSince1970
        let myTimeInterval = TimeInterval(timestamp)
        let time = NSDate(timeIntervalSince1970: TimeInterval(myTimeInterval))
        
        conversationChatViewModel.leaveConversation(conversationcode: getConversationCodeGT(), username: getUserNameGT(), uuid: UIDevice.current.identifierForVendor!.uuidString, resignedat: time){ success, err in
            if let err = err {
                print("Error writing document in leaveConversation: \(err)")
                return
            }
            
            print("leaveConversation(conversationcode: \(getConversationCodeGT()), username: \(getUserNameGT()), uuid: \(UIDevice.current.identifierForVendor!.uuidString), resignedat: \(time))")
        }
    }
    
    func getDocumentsDirectory() -> URL {
      let urlList = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
      return urlList.first!
    }
    
    func speechToText(url: URL?) {
        
        if FileManager.default.fileExists(atPath: url!.path) {
            if let cert = NSData(contentsOfFile: url!.path) {
                let data = cert as Data
                let url = URL(string: "http://188.166.159.58/speech-text")

                // generate boundary string using a unique per-app string
                let boundary = UUID().uuidString
                let fileName = "\(UUID().uuidString).m4a"
                let session = URLSession.shared

                // Set the URLRequest to POST and to the specified URL
                var urlRequest = URLRequest(url: url!)
                urlRequest.httpMethod = "POST"

                // Set Content-Type Header to multipart/form-data, this is equivalent to submitting form data with file upload in a web browser
                // And the boundary is also set here
                urlRequest.setValue("multipart/form-data; boundary=--\(boundary)", forHTTPHeaderField: "content-Type")
                urlRequest.setValue("\(data.count)", forHTTPHeaderField: "content-length")

                var postData = Data()

                // Add the image data to the raw http request data
                postData.append("----\(boundary)\n".data(using: String.Encoding.utf8, allowLossyConversion: true)!)
                postData.append("Content-Disposition: form-data; name=\"language\"\n\n".data(using: String.Encoding.utf8, allowLossyConversion: true)!)
                postData.append("en\n".data(using: String.Encoding.utf8, allowLossyConversion: true)!)
                postData.append("----\(boundary)\n".data(using: String.Encoding.utf8, allowLossyConversion: true)!)
                
                postData.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(fileName)\"\n".data(using: String.Encoding.utf8, allowLossyConversion: true)!)
                postData.append("Content-Type: audio/x-m4a\n\n".data(using: String.Encoding.utf8, allowLossyConversion: true)!)
                postData.append(data)
                postData.append("\n".data(using: String.Encoding.utf8, allowLossyConversion: true)!)
                postData.append("----\(boundary)--".data(using: String.Encoding.utf8, allowLossyConversion: true)!)
                urlRequest.httpBody = postData as Data
                
                //print(String(decoding: urlRequest.httpBody!, as: UTF8.self))
                
                // Send a POST request to the URL, with the data we created earlier
                let dataTask = session.dataTask(with: urlRequest){ responseData, response, error in
                    if error == nil {
                        let decoder = JSONDecoder()

                        do {
                            let decoded = try decoder.decode(SpeechToText.self, from: responseData!)
                            guard let success = decoded.success else {
                                
                                DispatchQueue.main.async {
                                    self.textFieldChatMessage.text = "Operation Not Success! Try Again Later."
                                }
                                return
                            }
                            
                            if success {
                                guard let message = decoded.message else {
                                    
                                    DispatchQueue.main.async {
                                        self.textFieldChatMessage.text = "Operation Not Success! Try Again Later."
                                    }
                                    return
                                }
                                
                                DispatchQueue.main.async {
                                    self.textFieldChatMessage.text = message
                                }
                            } else {
                                
                                DispatchQueue.main.async {
                                    self.textFieldChatMessage.text = "Operation Not Success! Try Again Later."
                                }
                            }
                        } catch {
                            
                            DispatchQueue.main.async {
                                self.textFieldChatMessage.text = "Operation Not Success! Try Again Later."
                            }
                            print("Failed to decode JSON")
                        }
                    }
                }
                
                dataTask.resume()
            }
        }
    }
    
    deinit {
        leaveConversation()
        chatUsers.removeAll()
        chatMessages.removeAll()
        timer?.invalidate()
        activityTimer.invalidate()
    }
}

extension GTStartConvVC: GTJoinConversationWithCodeVCDelegate {
    
    func dismissGTJoinConversationWithCodeVC(_ dismiss: Bool, _ conversationcode: String) {
        
        conversationCode = conversationcode
        setConversationCodeGT(conversationCode: conversationcode)
        chatMessages.removeAll()
        collectionViewChatGT.reloadData()
        conversationCreateTimeLabel.removeFromSuperview()
        conversationCreatedByLabel.removeFromSuperview()
        
        getConversationActiveUsers()
        getConversationUsersAvatarColors()
        joinConversation()
        getConversationMessages()
        getConversationNewlyJoinedUsers()
        getConversationResignedUsers()
    }
}

extension GTStartConvVC: GTJoinConversationWithQRCodeVCDelegate {
    
    func dismissGTJoinConversationWithQRCodeVC(_ dismiss: Bool, _ conversationcode: String) {
        
        conversationCode = conversationcode
        setConversationCodeGT(conversationCode: conversationcode)
        chatMessages.removeAll()
        collectionViewChatGT.reloadData()
        conversationCreateTimeLabel.removeFromSuperview()
        conversationCreatedByLabel.removeFromSuperview()
        
        getConversationActiveUsers()
        getConversationUsersAvatarColors()
        joinConversation()
        getConversationMessages()
        getConversationNewlyJoinedUsers()
        getConversationResignedUsers()
    }
}

extension GTStartConvVC: UICollectionViewDataSource {
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        
        return chatMessages.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = self.collectionViewChatGT.dequeueReusableCell(withReuseIdentifier: "chatMessageCell", for: indexPath) as! GTChatMessageCell
        
        cell.backgroundColor = UIColor(hex: getBackgroundColorGT())
        
        if chatMessages[indexPath.row].joined == false && chatMessages[indexPath.row].leave == false {
            
            let font = UIFont.preferredFont(forTextStyle: .title3)
            
            let messagecontainerHeight = heightForViewGT(text: self.chatMessages[indexPath.row].messageInUserLanguage!, font: font, width: cell.bounds.width-120)
            
            cell.removeJoinStatusContainer()
            cell.removeLeaveStatusContainer()
            
            if self.chatMessages[indexPath.row].uuid == GTStartConvVC.uuid {
                if let foundView = cell.viewWithTag(12) {
                    foundView.removeFromSuperview()
                }
                cell.setUpOutgoingMessageViews(cellWidth: self.masterView.bounds.width, containerHeight: messagecontainerHeight)
            } else {
                if let foundView = cell.viewWithTag(13) {
                    foundView.removeFromSuperview()
                }
                cell.setUpIncommingMessageViews(cellWidth: self.masterView.bounds.width, containerHeight: messagecontainerHeight)
            }
            
            var avatarColor: String?
            
            if let selectedIndex = chatUsersAvatarColor?.firstIndex(where: { $0.uuid == self.chatMessages[indexPath.row].uuid }) {
                avatarColor = (chatUsersAvatarColor?[selectedIndex].avatarcolor)!
            } else {
                avatarColor = "#EE2F2F"
            }
            
            cell.drawCircleChatMessage(circleText: self.chatMessages[indexPath.row].username!.prefix(1).uppercased(), circleColor: avatarColor!)
            cell.userNameLabel.text = self.chatMessages[indexPath.row].username!
            cell.messageInUserLanguageLabel.text = self.chatMessages[indexPath.row].messageInUserLanguage!
            cell.messageInEnglishLabel.text = self.chatMessages[indexPath.row].messageInEnglish!
        }
        
        if chatMessages[indexPath.row].joined == true && chatMessages[indexPath.row].uuid != GTStartConvVC.uuid {
            //print("\(chatMessages[indexPath.row].username!) join to conversation")
            
            cell.removeMessageContainer()
            cell.removeLeaveStatusContainer()
            cell.setUpJoinStatusContainer(cellWidth: self.masterView.bounds.width)
            
            cell.userJoinedInConversationLabel.text =  "\(chatMessages[indexPath.row].username!) join to conversation"
        }
        
        if chatMessages[indexPath.row].leave == true && chatMessages[indexPath.row].uuid != GTStartConvVC.uuid {
            
            cell.removeMessageContainer()
            cell.removeJoinStatusContainer()
            cell.setUpLeaveStatusContainer(cellWidth: self.masterView.bounds.width)
            
            let formatter = DateFormatter()
            formatter.dateFormat = "dd MMM, yyyy HH:mm"
            let resignedAt = formatter.date(from: chatMessages[indexPath.row].leftat!)
            formatter.dateFormat = "HH:mm"
            let resignedTimeStr = formatter.string(from: resignedAt!)
            
            //print("\(chatMessages[indexPath.row].username!) left")
            
            cell.userLeftConversationTimeLabel.text = resignedTimeStr
            cell.userLeftConversationLabel.text =  "\(chatMessages[indexPath.row].username!) left"
        }
        
        return cell
    }
}

extension GTStartConvVC: GTInviteVCDelegate {
    
    func showHideBottomActionButtons() {
        
        self.buttonKeyboardInputGT.alpha = 1
        self.buttonInviteGT.alpha = 1
    }
}

extension GTStartConvVC: UICollectionViewDelegate {
    
}

extension GTStartConvVC: LayoutChatMessageDelegate {
    
    func collectionView(_ collectionView: UICollectionView, heightForLabelAtIndexPath indexPath: IndexPath, cellWidth: CGFloat) -> CGFloat {
        
        var messagecontainerHeight: CGFloat?
        
        let font = UIFont.preferredFont(forTextStyle: .title3)
        
        if chatMessages[indexPath.row].joined == true {
            
            messagecontainerHeight = heightForViewGT(text: "\(chatMessages[indexPath.row].username!) join to conversation", font: font, width: cellWidth)
            messagecontainerHeight = messagecontainerHeight!+20
        }
        
        if chatMessages[indexPath.row].joined == false && chatMessages[indexPath.row].leave == false {
            messagecontainerHeight = heightForViewGT(text: chatMessages[indexPath.item].messageInUserLanguage!, font: font, width: cellWidth)
            
            messagecontainerHeight = (messagecontainerHeight!*2)+120
        }
        
        if chatMessages[indexPath.row].leave == true {
            
            messagecontainerHeight = heightForViewGT(text: "\(chatMessages[indexPath.row].username!) left", font: font, width: cellWidth)
            messagecontainerHeight = (messagecontainerHeight!*2)+20
        }
        
        return messagecontainerHeight!
    }
    
    func requiredLabelHeight(text:String , cellWidth : CGFloat) -> CGFloat {

        let font = UIFont.preferredFont(forTextStyle: .body)
        let label:UILabel = UILabel(frame: CGRect(x: 0, y: 0, width: cellWidth-35, height: .greatestFiniteMagnitude))
        label.numberOfLines = 2
        label.lineBreakMode = .byWordWrapping
        label.font = font
        label.text = text
        label.sizeToFit()
        return label.frame.height
    }
}

extension GTStartConvVC: AVAudioRecorderDelegate {
  func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
    if flag {
        
        print("Audio URL: \(recorder.url)")
        speechToText(url: recorder.url)
    } else {
      print("The recording cannot be completed successfully")
    }
  }

  func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
    print("There is an error during encoding: \(String(describing: error?.localizedDescription))")
  }
}
