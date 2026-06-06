//
//  GTRegisterVC.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 29/11/22.
//

import UIKit
import CoreBluetooth

class GTRegisterVC: UIViewController, UITextFieldDelegate {

    var centralManager: CBCentralManager?
    var peripheral: CBPeripheral?
    var isiOSBluetoothOn = false
    
    private var compactConstraints: [NSLayoutConstraint] = []
    private var regularConstraints: [NSLayoutConstraint] = []
    private var sharedConstraints: [NSLayoutConstraint] = []
    
    let defaultLocalizer = LocalizeUtilsGT.defaultLocalizer
    private var lastKeyboardOffset: CGFloat = 0.0
    private var selectedLanguageName: String?
    
    private lazy var masterView: UIView = {
        let view = UINib(nibName: "MasterViewSignupGT", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! UIView
        view.frame = UIScreen.main.bounds
        view.tag = 1
        view.backgroundColor = UIColor(hex: getBackgroundColorGT())!
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var cardViewSignup: UIView = {
        let view = UIView()
        view.tag = 2
        view.backgroundColor = UIColor(hex: "#FFFFFF")!
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.borderColor = UIColor(hex: "#F8EEFF")?.cgColor
        view.layer.cornerRadius = 20.0
        view.layer.shadowColor = UIColor.gray.cgColor
        view.layer.shadowOffset = CGSize(width: 0.0, height: 0.0)
        view.layer.shadowRadius = 10.0
        view.layer.shadowOpacity = 0.1
        return view
    }()
    
    private lazy var cardViewSignupTitleImage: UIImageView = {
        let view = UIImageView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.image = UIImage(named: "img_bubble")
        view.contentMode = .scaleAspectFit
        return view
    }()
    
    private lazy var cardViewSignupTitleLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textColor = UIColor(hex: getContentColorGT())!
        view.textAlignment = .center
        view.font = UIFont.preferredFont(forTextStyle: .title2)
        view.adjustsFontForContentSizeCategory = true
        return view
    }()
    
    private lazy var cardViewSignupCaptionLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textColor = UIColor(hex: getContentColorGT())!
        view.numberOfLines = 3
        view.lineBreakMode = .byWordWrapping
        view.textAlignment = .center
        view.font = UIFont.preferredFont(forTextStyle: .body)
        view.adjustsFontForContentSizeCategory = true
        return view
    }()
    
    private lazy var cardViewSignupUserNameLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textColor = UIColor(hex: getContentColorGT())!
        view.font = UIFont.preferredFont(forTextStyle: .title3)
        view.adjustsFontForContentSizeCategory = true
        return view
    }()
    
    private lazy var cardViewSignupUserNameTextField: UITextField = {
        let view = UITextField()
        view.tag = 10
        // Create a padding view for padding on left
        view.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 5, height: view.frame.height))
        view.leftViewMode = .always
        // Create a padding view for padding on right
        view.rightView = UIView(frame: CGRect(x: 0, y: 0, width: 5, height: view.frame.height))
        view.rightViewMode = .always
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textColor = UIColor(hex: getContentColorGT())!
        view.font = UIFont.preferredFont(forTextStyle: .body)
        view.adjustsFontForContentSizeCategory = true
        view.borderStyle = .none
        view.layer.masksToBounds = true
        view.delegate = self
        
        return view
    }()
    
    private lazy var cardViewSignupUserNameErrorLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textColor = UIColor.red
        view.font = UIFont.systemFont(ofSize: 11.0)
        view.adjustsFontForContentSizeCategory = true
        return view
    }()
    
    private lazy var bottomLineUserName: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor(hex: "#DDDDDD")?.cgColor
        return view
    }()
    
    private lazy var cardViewSignupLanguageLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textColor = UIColor(hex: getContentColorGT())!
        view.font = UIFont.preferredFont(forTextStyle: .body)
        view.adjustsFontForContentSizeCategory = true
        return view
    }()
    
    private lazy var cardViewSignupLanguageTextField: UITextField = {
        let view = UITextField()
        view.tag = 11
        // Create a padding view for padding on left
        view.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 5, height: view.frame.height))
        view.leftViewMode = .always
        // Create a padding view for padding on right
        let imageView = UIImageView(frame: CGRect(x: 0, y: 0, width: 8, height: 12))
        imageView.translatesAutoresizingMaskIntoConstraints = true
        imageView.image = UIImage(named: "textFieldRighArrow")
        imageView.contentMode = .scaleAspectFit
        let rightView = UIView(frame: CGRect(x: 0, y: 0, width: 8, height: view.frame.height))
        rightView.addSubview(imageView)
        view.rightView = rightView
        view.rightViewMode = .always
        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(LanguageTextFieldRightImageTapped(tapGestureRecognizer:)))
        rightView.isUserInteractionEnabled = true
        rightView.addGestureRecognizer(tapGestureRecognizer)
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textColor = UIColor(hex: getContentColorGT())!
        view.font = UIFont.preferredFont(forTextStyle: .body)
        view.adjustsFontForContentSizeCategory = true
        view.borderStyle = .none
        view.layer.masksToBounds = true
        view.delegate = self
        view.addTarget(self, action: #selector(cardViewSignupLanguageTextFieldTap), for: .allTouchEvents)
        
        return view
    }()
    
    private lazy var cardViewSignupLanguageErrorLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textColor = UIColor.red
        view.font = UIFont.systemFont(ofSize: 11.0)
        view.adjustsFontForContentSizeCategory = true
        return view
    }()
    
    private lazy var bottomLineLanguage: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor(hex: "#DDDDDD")?.cgColor
        return view
    }()
    
    private lazy var languageTextFieldRightImage: UIImageView = {
        let view = UIImageView(frame: CGRect(x: 0, y: 0, width: 8, height: 12))
        view.translatesAutoresizingMaskIntoConstraints = true
        view.image = UIImage(named: "textFieldRighArrow")
        view.contentMode = .scaleAspectFit
        return view
    }()
    
    lazy private var buttonDone: UIButton = {
        let button = UIButton(frame: CGRect(x: 10, y: 0, width: masterView.bounds.width, height: 44))
        button.titleLabel?.font = UIFont.preferredFont(forTextStyle: .title3).boldFont()
        button.layer.cornerRadius = 15
        button.backgroundColor = UIColor(hex: "#EAE1EB")
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(buttonDoneTap), for: .touchUpInside)
        return button
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShowSignupVC), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHideSignupVC), name: UIResponder.keyboardWillHideNotification, object: nil)
        
        if getUserNameGT().count > 0 {
            cardViewSignupUserNameTextField.text = getUserNameGT()
        }
        
        if(getLanguageGT().count > 0) {
            defaultLocalizer.setSelectedLanguage(lang: getLanguageGT())
        }
        else
        {
            defaultLocalizer.setSelectedLanguage(lang: "en")
        }
        
        if(getContentColorGT().count == 0)
        {
            setContentColorGT(contentColor: "#000000")
        }
        
        if(getBackgroundColorGT().count == 0)
        {
            setBackgroundColorGT(themeColor: "#F7F3FA")
        }
        
        if(getMenuBackColorGT().count == 0)
        {
            setMenuBackColorGT(menuBackColor: "#474747")
        }
        
        let countries = CountryManager.shared.getCountries()
        if let selectedIndex = countries.firstIndex(where: { $0.languageCode == getLanguageGT() }) {
            let country = countries[selectedIndex]
            cardViewSignupLanguageTextField.text =  country.isoCode.getFlag() + " " + country.languageName
        }
        
        setUpUISignupVC()
        
        setUpConstraintsSignupVC()
        NSLayoutConstraint.activate(sharedConstraints)
        layoutTraitSignupVC(traitCollection: UIScreen.main.traitCollection)
        
        centralManager = CBCentralManager(delegate: self, queue: nil)
    }
    
    func setNavBarSignupVC(title: String?) {
        
        self.navigationItem.setHidesBackButton(true, animated: false)
        let navTitle = UILabel()
        navTitle.text = title!
        navTitle.font = UIFont.preferredFont(forTextStyle: .title2)
        navTitle.textColor = UIColor(hex: getContentColorGT())!
        navTitle.numberOfLines = 2
        navTitle.lineBreakMode = .byTruncatingTail
        navTitle.sizeToFit()
        navTitle.textAlignment = .center
        self.navigationItem.titleView = navTitle
        
        self.navigationController?.navigationBar.semanticContentAttribute = .forceLeftToRight
    }
    
    func setUpUISignupVC() {
        
        setNavBarSignupVC(title: self.defaultLocalizer.stringForKey(key: "navBarTitleSignupVC"))
        
        cardViewSignupUserNameErrorLabel.text = ""
        cardViewSignupLanguageErrorLabel.text = ""
        
        cardViewSignupTitleLabel.text = self.defaultLocalizer.stringForKey(key: "cardViewSignupVCTitle")
        cardViewSignupCaptionLabel.text = self.defaultLocalizer.stringForKey(key: "cardViewSignupVCCaption")
        cardViewSignupUserNameLabel.text = self.defaultLocalizer.stringForKey(key: "UserNameLabel")
        cardViewSignupUserNameTextField.attributedPlaceholder = NSAttributedString.init(string: self.defaultLocalizer.stringForKey(key: "UserNamePlaceHolder"), attributes: [NSAttributedString.Key.foregroundColor : UIColor(hex: "#999999")!,  NSAttributedString.Key.font: UIFont.preferredFont(forTextStyle: .body)])
        cardViewSignupLanguageLabel.text = self.defaultLocalizer.stringForKey(key: "LanguageLabel")
        cardViewSignupLanguageTextField.attributedPlaceholder = NSAttributedString.init(string: self.defaultLocalizer.stringForKey(key: "LanguagePlaceHolder"), attributes: [NSAttributedString.Key.foregroundColor : UIColor(hex: "#999999")!,  NSAttributedString.Key.font: UIFont.preferredFont(forTextStyle: .body)])
        buttonDone.setTitle(self.defaultLocalizer.stringForKey(key: "buttonDoneLabel"), for: .normal)
        
        self.view.backgroundColor = UIColor(hex: getBackgroundColorGT())
        self.masterView.backgroundColor = UIColor(hex: getBackgroundColorGT())
        self.view.addSubview(masterView)
        
        setUpCardViewSignupVC()
    }
    
    func setUpCardViewSignupVC() {
        
        masterView.addSubview(cardViewSignup)
        cardViewSignup.addSubview(cardViewSignupTitleImage)
        cardViewSignup.addSubview(cardViewSignupTitleLabel)
        cardViewSignup.addSubview(cardViewSignupCaptionLabel)
        cardViewSignup.addSubview(cardViewSignupUserNameLabel)
        cardViewSignupUserNameTextField.addSubview(bottomLineUserName)
        cardViewSignup.addSubview(cardViewSignupUserNameTextField)
        cardViewSignup.addSubview(cardViewSignupUserNameErrorLabel)
        cardViewSignup.addSubview(cardViewSignupLanguageLabel)
        cardViewSignupLanguageTextField.addSubview(bottomLineLanguage)
        cardViewSignup.addSubview(cardViewSignupLanguageTextField)
        cardViewSignup.addSubview(cardViewSignupLanguageErrorLabel)
        cardViewSignup.addSubview(buttonDone)
        
        cardViewSignup.leftAnchor.constraint(equalTo: masterView.leftAnchor, constant: 20).isActive = true
        cardViewSignup.rightAnchor.constraint(equalTo: masterView.rightAnchor, constant: -20).isActive = true
        cardViewSignup.widthAnchor.constraint(equalToConstant: masterView.bounds.width-40).isActive = true
        cardViewSignup.heightAnchor.constraint(equalToConstant: 460).isActive = true
        cardViewSignup.centerYAnchor.constraint(equalTo: masterView.centerYAnchor, constant: -25).isActive = true
        
        cardViewSignupTitleImage.topAnchor.constraint(equalTo: cardViewSignup.topAnchor, constant: 20.0).isActive = true
        cardViewSignupTitleImage.centerXAnchor.constraint(equalTo: cardViewSignup.centerXAnchor).isActive = true
        
        cardViewSignupTitleLabel.topAnchor.constraint(equalTo: cardViewSignupTitleImage.bottomAnchor, constant: 10.0).isActive = true
        cardViewSignupTitleLabel.centerXAnchor.constraint(equalTo: cardViewSignup.centerXAnchor).isActive = true
        
        cardViewSignupCaptionLabel.leftAnchor.constraint(equalTo: cardViewSignup.leftAnchor, constant: 15).isActive = true
        cardViewSignupCaptionLabel.rightAnchor.constraint(equalTo: cardViewSignup.rightAnchor, constant: -15).isActive = true
        cardViewSignupCaptionLabel.topAnchor.constraint(equalTo: cardViewSignupTitleLabel.bottomAnchor, constant: 10.0).isActive = true
        
        cardViewSignupUserNameLabel.leftAnchor.constraint(equalTo: cardViewSignup.leftAnchor, constant: 15).isActive = true
        cardViewSignupUserNameLabel.rightAnchor.constraint(equalTo: cardViewSignup.rightAnchor, constant: -15).isActive = true
        cardViewSignupUserNameLabel.topAnchor.constraint(equalTo: cardViewSignupCaptionLabel.bottomAnchor, constant: 10.0).isActive = true
        
        cardViewSignupUserNameTextField.leftAnchor.constraint(equalTo: cardViewSignup.leftAnchor, constant: 10).isActive = true
        cardViewSignupUserNameTextField.rightAnchor.constraint(equalTo: cardViewSignup.rightAnchor, constant: -10).isActive = true
        cardViewSignupUserNameTextField.topAnchor.constraint(equalTo: cardViewSignupUserNameLabel.bottomAnchor, constant: 3.0).isActive = true
        cardViewSignupUserNameTextField.heightAnchor.constraint(equalToConstant: 55.0).isActive = true
        
        bottomLineUserName.leftAnchor.constraint(equalTo: cardViewSignupUserNameTextField.leftAnchor, constant: 5).isActive = true
        bottomLineUserName.rightAnchor.constraint(equalTo: cardViewSignupUserNameTextField.rightAnchor, constant: -5).isActive = true
        bottomLineUserName.bottomAnchor.constraint(equalTo: cardViewSignupUserNameTextField.bottomAnchor, constant: -1).isActive = true
        bottomLineUserName.heightAnchor.constraint(equalToConstant: 1.0).isActive = true
        
        cardViewSignupUserNameErrorLabel.leftAnchor.constraint(equalTo: cardViewSignup.leftAnchor, constant: 15).isActive = true
        cardViewSignupUserNameErrorLabel.rightAnchor.constraint(equalTo: cardViewSignup.rightAnchor, constant: -15).isActive = true
        cardViewSignupUserNameErrorLabel.topAnchor.constraint(equalTo: cardViewSignupUserNameTextField.bottomAnchor, constant: 1.0).isActive = true
        cardViewSignupUserNameErrorLabel.heightAnchor.constraint(equalToConstant: 10.0).isActive = true
        
        cardViewSignupLanguageLabel.leftAnchor.constraint(equalTo: cardViewSignup.leftAnchor, constant: 15).isActive = true
        cardViewSignupLanguageLabel.rightAnchor.constraint(equalTo: cardViewSignup.rightAnchor, constant: -15).isActive = true
        cardViewSignupLanguageLabel.topAnchor.constraint(equalTo: cardViewSignupUserNameErrorLabel.bottomAnchor, constant: 1.0).isActive = true
        
        cardViewSignupLanguageTextField.leftAnchor.constraint(equalTo: cardViewSignup.leftAnchor, constant: 10).isActive = true
        cardViewSignupLanguageTextField.rightAnchor.constraint(equalTo: cardViewSignup.rightAnchor, constant: -10).isActive = true
        cardViewSignupLanguageTextField.topAnchor.constraint(equalTo: cardViewSignupLanguageLabel.bottomAnchor, constant: 3.0).isActive = true
        cardViewSignupLanguageTextField.heightAnchor.constraint(equalToConstant: 55.0).isActive = true
        
        bottomLineLanguage.leftAnchor.constraint(equalTo: cardViewSignupLanguageTextField.leftAnchor, constant: 5).isActive = true
        bottomLineLanguage.rightAnchor.constraint(equalTo: cardViewSignupLanguageTextField.rightAnchor, constant: -5).isActive = true
        bottomLineLanguage.bottomAnchor.constraint(equalTo: cardViewSignupLanguageTextField.bottomAnchor, constant: -1).isActive = true
        bottomLineLanguage.heightAnchor.constraint(equalToConstant: 1.0).isActive = true
        
        cardViewSignupLanguageErrorLabel.leftAnchor.constraint(equalTo: cardViewSignup.leftAnchor, constant: 15).isActive = true
        cardViewSignupLanguageErrorLabel.rightAnchor.constraint(equalTo: cardViewSignup.rightAnchor, constant: -15).isActive = true
        cardViewSignupLanguageErrorLabel.topAnchor.constraint(equalTo: cardViewSignupLanguageTextField.bottomAnchor, constant: 1.0).isActive = true
        cardViewSignupLanguageErrorLabel.heightAnchor.constraint(equalToConstant: 10.0).isActive = true
        
        buttonDone.topAnchor.constraint(equalTo: cardViewSignupLanguageErrorLabel.bottomAnchor, constant: 9.0).isActive = true
        buttonDone.leftAnchor.constraint(equalTo: cardViewSignupLanguageTextField.leftAnchor).isActive = true
        buttonDone.rightAnchor.constraint(equalTo: cardViewSignupLanguageTextField.rightAnchor).isActive = true
        buttonDone.heightAnchor.constraint(equalToConstant: 44).isActive = true
    }
    
    func setUpConstraintsSignupVC() {
        let safeArea = view.safeAreaLayoutGuide
        
        sharedConstraints.append(contentsOf: [
            masterView.topAnchor.constraint(equalTo: safeArea.topAnchor),
            masterView.leftAnchor.constraint(equalTo: safeArea.leftAnchor),
            masterView.rightAnchor.constraint(equalTo: safeArea.rightAnchor),
            masterView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
        
        regularConstraints.append(contentsOf: [
            masterView.topAnchor.constraint(equalTo: safeArea.topAnchor),
            masterView.leftAnchor.constraint(equalTo: safeArea.leftAnchor),
            masterView.rightAnchor.constraint(equalTo: safeArea.rightAnchor),
            masterView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
        
        compactConstraints.append(contentsOf: [
            masterView.topAnchor.constraint(equalTo: safeArea.topAnchor),
            masterView.leftAnchor.constraint(equalTo: safeArea.leftAnchor),
            masterView.rightAnchor.constraint(equalTo: safeArea.rightAnchor),
            masterView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
    }
    
    func layoutTraitSignupVC(traitCollection:UITraitCollection) {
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
    
    @objc func cardViewSignupLanguageTextFieldTap(_ sender: UITextField) {
        
        if cardViewSignupUserNameTextField.text == "" {
            cardViewSignupUserNameErrorLabel.text = "User Name is empty!"
            cardViewSignupUserNameTextField.becomeFirstResponder()
        } else {
            if presentedViewController == nil {
                cardViewSignupUserNameTextField.resignFirstResponder()
                let countryPicker = CountryPickerViewController()
                countryPicker.selectedCountry = "US"
                countryPicker.delegate = self
                self.present(countryPicker, animated: false)
            }
        }
    }
    
    @objc func LanguageTextFieldRightImageTapped(tapGestureRecognizer: UITapGestureRecognizer)
    {
        if cardViewSignupUserNameTextField.text == "" {
            cardViewSignupUserNameErrorLabel.text = "User Name is empty!"
            cardViewSignupUserNameTextField.becomeFirstResponder()
        } else {
            if presentedViewController == nil {
                cardViewSignupUserNameTextField.resignFirstResponder()
                let countryPicker = CountryPickerViewController()
                countryPicker.selectedCountry = "US"
                countryPicker.delegate = self
                self.present(countryPicker, animated: false)
            }
        }
    }
    
    @objc func buttonDoneTap(_ sender: UIButton) {
        
        if cardViewSignupUserNameTextField.text == "" {
            cardViewSignupUserNameErrorLabel.text = "User Name is empty!"
            cardViewSignupUserNameTextField.becomeFirstResponder()
        }
        else if cardViewSignupLanguageTextField.text == "" {
            cardViewSignupLanguageErrorLabel.text = "Language is empty!"
            cardViewSignupLanguageTextField.becomeFirstResponder()
        } else {
            setUserNameGT(userName: cardViewSignupUserNameTextField.text!)
            setUUIDGT(UUID: UIDevice.current.identifierForVendor!.uuidString)
            self.viewDidLoad()
            self.viewWillAppear(true)
            
            if isiOSBluetoothOn {
                let vc = GTMainScreenVC()
                self.navigationController?.popViewController(animated: false)
                self.navigationController?.pushViewController(vc, animated: false)
            }
        }
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        if textField.tag == 10 {
            return true
        }else{
            return false
        }
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()

        // Do not add a line break
        return true
    }
    
    @objc func keyboardWillShowSignupVC(notification: NSNotification) {
        
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            if view.frame.origin.y == 0 {
                self.view.frame.origin.y -= (keyboardSize.height-170)
            }
        }
    }

    @objc func keyboardWillHideSignupVC(notification: NSNotification) {
        if view.frame.origin.y != 0 {
            self.view.frame.origin.y = 0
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

extension GTRegisterVC: CBCentralManagerDelegate {
    
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if (central.state == .poweredOn){
            
            if getUserNameGT().count > 0 && getLanguageGT().count > 0 {
                let vc = GTMainScreenVC()
                self.navigationController?.popViewController(animated: false)
                self.navigationController?.pushViewController(vc, animated: false)
            }
            
        }
    }
    
    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber) {

    }
}

extension GTRegisterVC: CountryPickerDelegate {
    
    func countryPicker(didSelect country: Country) {
        setLanguageGT(languageCode: country.languageCode)
        setLanguageNameGT(languageName: country.languageName)
        selectedLanguageName = country.languageName
        cardViewSignupLanguageTextField.text = country.isoCode.getFlag() + " " + country.languageName
        
        buttonDone.backgroundColor = UIColor(hex: "#A12EE8")
    }
}
