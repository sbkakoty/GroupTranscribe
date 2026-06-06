//
//  SettingsScreenVC.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 01/12/22.
//

import UIKit

class GTSettingsScreenVC: UIViewController, UITextFieldDelegate {
    
    private var compactConstraints: [NSLayoutConstraint] = []
    private var regularConstraints: [NSLayoutConstraint] = []
    private var sharedConstraints: [NSLayoutConstraint] = []
    
    let defaultLocalizer = LocalizeUtilsGT.defaultLocalizer
    private var lastKeyboardOffset: CGFloat = 0.0
    private var selectedLanguageName: String?
    
    private lazy var masterView: UIView = {
        let view = UINib(nibName: "MasterViewSettingsGT", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! UIView
        view.frame = UIScreen.main.bounds
        view.tag = 1
        view.backgroundColor = UIColor(hex: getBackgroundColorGT())!
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var settingsScreenUserNameLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textColor = UIColor(hex: getContentColorGT())!
        view.font = UIFont.preferredFont(forTextStyle: .title3)
        view.adjustsFontForContentSizeCategory = true
        return view
    }()
    
    private lazy var settingsScreenUserNameTextField: UITextField = {
        let view = UITextField()
        view.tag = 10
        // Create a padding view for padding on left
        view.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 5, height: view.frame.height))
        view.leftViewMode = .always
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textColor = UIColor(hex: getContentColorGT())!
        view.font = UIFont.preferredFont(forTextStyle: .body)
        view.adjustsFontForContentSizeCategory = true
        view.borderStyle = .none
        view.layer.masksToBounds = true
        view.delegate = self
        //view.isUserInteractionEnabled = false
        
        return view
    }()
    
    private lazy var settingsScreenUserNameErrorLabel: UILabel = {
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
    
    private lazy var settingsScreenLanguageLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textColor = UIColor(hex: getContentColorGT())!
        view.font = UIFont.preferredFont(forTextStyle: .body)
        view.adjustsFontForContentSizeCategory = true
        return view
    }()
    
    private lazy var settingsScreenLanguageTextField: UITextField = {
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
        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(LanguageTextFieldRightViewTapped(tapGestureRecognizer:)))
        rightView.isUserInteractionEnabled = true
        rightView.addGestureRecognizer(tapGestureRecognizer)
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textColor = UIColor(hex: getContentColorGT())!
        view.font = UIFont.preferredFont(forTextStyle: .body)
        view.adjustsFontForContentSizeCategory = true
        view.borderStyle = .none
        view.layer.masksToBounds = true
        view.delegate = self
        view.addTarget(self, action: #selector(settingsScreenLanguageTextFieldTap), for: .allTouchEvents)
        view.isUserInteractionEnabled = false
        
        return view
    }()
    
    private lazy var settingsScreenLanguageErrorLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textColor = UIColor.red
        view.font = UIFont.systemFont(ofSize: 11.0)
        view.adjustsFontForContentSizeCategory = true
        return view
    }()
    
    private lazy var settingsScreenBottomLineLanguage: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor(hex: "#DDDDDD")?.cgColor
        return view
    }()
    
    private lazy var settingsScreenLanguageTextFieldRightImage: UIImageView = {
        let view = UIImageView(frame: CGRect(x: 0, y: 0, width: 8, height: 12))
        view.translatesAutoresizingMaskIntoConstraints = true
        view.image = UIImage(named: "textFieldRighArrow")
        view.contentMode = .scaleAspectFit
        return view
    }()
    
    lazy private var settingsScreenButtonUpdate: UIButton = {
        let button = UIButton(frame: CGRect(x: 10, y: 0, width: masterView.bounds.width, height: 44))
        button.titleLabel?.font = UIFont.preferredFont(forTextStyle: .title3).boldFont()
        button.layer.cornerRadius = 15
        button.backgroundColor = UIColor(hex: "#A12EE8")
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(buttonUpdateTap), for: .touchUpInside)
        return button
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        
        setUpUISettingsScreenVC()
        
        setUpConstraintsSettingsScreenVC()
        NSLayoutConstraint.activate(sharedConstraints)
        layoutTraitSettingsScreenVC(traitCollection: UIScreen.main.traitCollection)
    }
    
    func setNavBarSettingsScreenVC(title: String?) {
        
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
        let leftButtonView = UIImageView(frame: CGRect(x: 0, y: 2, width: 12, height: 20))
        leftButtonView.image = UIImage(named: "img_back")?.withRenderingMode(.alwaysTemplate)
        leftButtonView.tintColor = UIColor(hex: getContentColorGT())!
        
        let leftView = UIButton(frame: CGRect(x: 0, y: 0, width: 102, height: 25))
        leftView.addSubview(leftButtonView)
        leftView.addTarget(self, action: #selector(leaveSettingsVC), for: .touchUpInside)
        leftButton.customView = leftView
        
        self.navigationItem.leftBarButtonItem  = leftButton
        
        self.navigationController?.navigationBar.semanticContentAttribute = .forceLeftToRight
    }
    
    func setUpUISettingsScreenVC() {
        
        setNavBarSettingsScreenVC(title: "")
        
        self.view.backgroundColor = UIColor(hex: getBackgroundColorGT())
        self.masterView.backgroundColor = UIColor(hex: getBackgroundColorGT())
        self.view.addSubview(masterView)
        
        setUpSettingsScreenContentView()
    }
    
    func setUpSettingsScreenContentView() {
        
        settingsScreenUserNameErrorLabel.text = ""
        settingsScreenLanguageErrorLabel.text = ""
        
        if getUserNameGT().count > 0 {
            settingsScreenUserNameTextField.text = getUserNameGT()
        }
        if getLanguageNameGT().count > 0 {
            let countries = CountryManager.shared.getCountries()
            if let selectedIndex = countries.firstIndex(where: { $0.languageCode == getLanguageGT() }) {
                let country = countries[selectedIndex]
                settingsScreenLanguageTextField.text =  country.isoCode.getFlag() + " " + country.languageName
            }
        }
        
        let userNameTextFieldRightView = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: view.frame.height))
        let buttonEdit = UIButton(frame: userNameTextFieldRightView.bounds)
        buttonEdit.setTitle(self.defaultLocalizer.stringForKey(key: "buttonEditLabel"), for: .normal)
        buttonEdit.titleLabel?.font = UIFont.preferredFont(forTextStyle: .body)
        buttonEdit.titleLabel?.textAlignment = .right
        buttonEdit.setTitleColor(UIColor.blue, for: .normal)
        buttonEdit.addTarget(self, action: #selector(settingsScreenEditButtonTapped), for: .touchUpInside)
        buttonEdit.isUserInteractionEnabled = true
        userNameTextFieldRightView.addSubview(buttonEdit)
        settingsScreenUserNameTextField.rightView = userNameTextFieldRightView
        settingsScreenUserNameTextField.rightViewMode = .always
        
        /*let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(userNameTextFieldRightViewTapped(tapGestureRecognizer:)))
        userNameTextFieldRightView.isUserInteractionEnabled = true
        userNameTextFieldRightView.addGestureRecognizer(tapGestureRecognizer)*/
        
        settingsScreenUserNameLabel.text = self.defaultLocalizer.stringForKey(key: "UserNameLabel")
        settingsScreenUserNameTextField.attributedPlaceholder = NSAttributedString.init(string: self.defaultLocalizer.stringForKey(key: "UserNamePlaceHolder"), attributes: [NSAttributedString.Key.foregroundColor : UIColor(hex: "#999999")!,  NSAttributedString.Key.font: UIFont.preferredFont(forTextStyle: .body)])
        settingsScreenLanguageLabel.text = self.defaultLocalizer.stringForKey(key: "LanguageLabel")
        settingsScreenLanguageTextField.attributedPlaceholder = NSAttributedString.init(string: self.defaultLocalizer.stringForKey(key: "LanguagePlaceHolder"), attributes: [NSAttributedString.Key.foregroundColor : UIColor(hex: "#999999")!,  NSAttributedString.Key.font: UIFont.preferredFont(forTextStyle: .body)])
        settingsScreenButtonUpdate.setTitle(self.defaultLocalizer.stringForKey(key: "buttonUpdateLabel"), for: .normal)
        
        masterView.addSubview(settingsScreenUserNameLabel)
        settingsScreenUserNameTextField.addSubview(bottomLineUserName)
        masterView.addSubview(settingsScreenUserNameTextField)
        masterView.addSubview(settingsScreenUserNameErrorLabel)
        masterView.addSubview(settingsScreenLanguageLabel)
        settingsScreenLanguageTextField.addSubview(settingsScreenBottomLineLanguage)
        masterView.addSubview(settingsScreenLanguageTextField)
        masterView.addSubview(settingsScreenLanguageErrorLabel)
        masterView.addSubview(settingsScreenButtonUpdate)
        
        settingsScreenUserNameLabel.leftAnchor.constraint(equalTo: masterView.leftAnchor, constant: 15).isActive = true
        settingsScreenUserNameLabel.rightAnchor.constraint(equalTo: masterView.rightAnchor, constant: -15).isActive = true
        settingsScreenUserNameLabel.topAnchor.constraint(equalTo: masterView.topAnchor, constant: 20.0).isActive = true
        
        settingsScreenUserNameTextField.leftAnchor.constraint(equalTo: masterView.leftAnchor, constant: 10).isActive = true
        settingsScreenUserNameTextField.rightAnchor.constraint(equalTo: masterView.rightAnchor, constant: -10).isActive = true
        settingsScreenUserNameTextField.topAnchor.constraint(equalTo: settingsScreenUserNameLabel.bottomAnchor, constant: 3.0).isActive = true
        settingsScreenUserNameTextField.heightAnchor.constraint(equalToConstant: 55.0).isActive = true
        
        bottomLineUserName.leftAnchor.constraint(equalTo: settingsScreenUserNameTextField.leftAnchor, constant: 5).isActive = true
        bottomLineUserName.rightAnchor.constraint(equalTo: settingsScreenUserNameTextField.rightAnchor, constant: -5).isActive = true
        bottomLineUserName.bottomAnchor.constraint(equalTo: settingsScreenUserNameTextField.bottomAnchor, constant: -1).isActive = true
        bottomLineUserName.heightAnchor.constraint(equalToConstant: 1.0).isActive = true
        
        settingsScreenUserNameErrorLabel.leftAnchor.constraint(equalTo: masterView.leftAnchor, constant: 15).isActive = true
        settingsScreenUserNameErrorLabel.rightAnchor.constraint(equalTo: masterView.rightAnchor, constant: -15).isActive = true
        settingsScreenUserNameErrorLabel.topAnchor.constraint(equalTo: settingsScreenUserNameTextField.bottomAnchor, constant: 1.0).isActive = true
        settingsScreenUserNameErrorLabel.heightAnchor.constraint(equalToConstant: 10.0).isActive = true
        
        settingsScreenLanguageLabel.leftAnchor.constraint(equalTo: masterView.leftAnchor, constant: 15).isActive = true
        settingsScreenLanguageLabel.rightAnchor.constraint(equalTo: masterView.rightAnchor, constant: -15).isActive = true
        settingsScreenLanguageLabel.topAnchor.constraint(equalTo: settingsScreenUserNameErrorLabel.bottomAnchor, constant: 1.0).isActive = true
        
        settingsScreenLanguageTextField.leftAnchor.constraint(equalTo: masterView.leftAnchor, constant: 10).isActive = true
        settingsScreenLanguageTextField.rightAnchor.constraint(equalTo: masterView.rightAnchor, constant: -10).isActive = true
        settingsScreenLanguageTextField.topAnchor.constraint(equalTo: settingsScreenLanguageLabel.bottomAnchor, constant: 3.0).isActive = true
        settingsScreenLanguageTextField.heightAnchor.constraint(equalToConstant: 55.0).isActive = true
        
        settingsScreenBottomLineLanguage.leftAnchor.constraint(equalTo: settingsScreenLanguageTextField.leftAnchor, constant: 5).isActive = true
        settingsScreenBottomLineLanguage.rightAnchor.constraint(equalTo: settingsScreenLanguageTextField.rightAnchor, constant: -5).isActive = true
        settingsScreenBottomLineLanguage.bottomAnchor.constraint(equalTo: settingsScreenLanguageTextField.bottomAnchor, constant: -1).isActive = true
        settingsScreenBottomLineLanguage.heightAnchor.constraint(equalToConstant: 1.0).isActive = true
        
        settingsScreenLanguageErrorLabel.leftAnchor.constraint(equalTo: masterView.leftAnchor, constant: 15).isActive = true
        settingsScreenLanguageErrorLabel.rightAnchor.constraint(equalTo: masterView.rightAnchor, constant: -15).isActive = true
        settingsScreenLanguageErrorLabel.topAnchor.constraint(equalTo: settingsScreenLanguageTextField.bottomAnchor, constant: 1.0).isActive = true
        settingsScreenLanguageErrorLabel.heightAnchor.constraint(equalToConstant: 10.0).isActive = true
        
        settingsScreenButtonUpdate.topAnchor.constraint(equalTo: settingsScreenLanguageErrorLabel.bottomAnchor, constant: 9.0).isActive = true
        settingsScreenButtonUpdate.leftAnchor.constraint(equalTo: settingsScreenLanguageTextField.leftAnchor).isActive = true
        settingsScreenButtonUpdate.rightAnchor.constraint(equalTo: settingsScreenLanguageTextField.rightAnchor).isActive = true
        settingsScreenButtonUpdate.heightAnchor.constraint(equalToConstant: 44).isActive = true
    }
    
    func setUpConstraintsSettingsScreenVC() {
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
    
    func layoutTraitSettingsScreenVC(traitCollection:UITraitCollection) {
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
    
    @objc func LanguageTextFieldRightViewTapped(tapGestureRecognizer: UITapGestureRecognizer)
    {
        if settingsScreenUserNameTextField.text == "" {
            settingsScreenUserNameErrorLabel.text = "User Name is empty!"
            settingsScreenUserNameTextField.becomeFirstResponder()
        } else {
            if presentedViewController == nil {
                settingsScreenUserNameTextField.resignFirstResponder()
                let countryPicker = CountryPickerViewController()
                countryPicker.selectedCountry = "US"
                countryPicker.delegate = self
                self.present(countryPicker, animated: false)
            }
        }
    }
    
    @objc func settingsScreenLanguageTextFieldTap(_ sender: UITextField) {
        
        if settingsScreenUserNameTextField.text == "" {
            settingsScreenUserNameErrorLabel.text = "User Name is empty!"
            settingsScreenUserNameTextField.becomeFirstResponder()
        } else {
            if presentedViewController == nil {
                settingsScreenUserNameTextField.resignFirstResponder()
                let countryPicker = CountryPickerViewController()
                countryPicker.selectedCountry = "US"
                countryPicker.delegate = self
                self.present(countryPicker, animated: false)
            }
        }
    }
    
    @objc func buttonUpdateTap(_ sender: UIButton) {
        
        if settingsScreenUserNameTextField.text == "" {
            settingsScreenUserNameErrorLabel.text = "User Name is empty!"
            settingsScreenUserNameTextField.becomeFirstResponder()
        }
        else if settingsScreenLanguageTextField.text == "" {
            settingsScreenLanguageErrorLabel.text = "Language is empty!"
            settingsScreenLanguageTextField.becomeFirstResponder()
        } else {
            setUserNameGT(userName: settingsScreenUserNameTextField.text!)
            setUUIDGT(UUID: UIDevice.current.identifierForVendor!.uuidString)
            self.navigationController?.popViewController(animated: true)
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

    @objc func leaveSettingsVC(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @objc func settingsScreenEditButtonTapped(_ sender: UIButton) {
        
        settingsScreenUserNameTextField.isUserInteractionEnabled = true
        settingsScreenLanguageTextField.isUserInteractionEnabled = true
        settingsScreenUserNameTextField.becomeFirstResponder()
    }
    
    /*@objc func userNameTextFieldRightViewTapped(tapGestureRecognizer: UITapGestureRecognizer) {
        
        settingsScreenLanguageTextField.isUserInteractionEnabled = true
        settingsScreenUserNameTextField.isUserInteractionEnabled = true
        settingsScreenUserNameTextField.becomeFirstResponder()
    }*/
    
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */
}

extension GTSettingsScreenVC: CountryPickerDelegate {
    
    func countryPicker(didSelect country: Country) {
        setLanguageGT(languageCode: country.languageCode)
        setLanguageNameGT(languageName: country.languageName)
        selectedLanguageName = country.languageName
        settingsScreenLanguageTextField.text = country.isoCode.getFlag() + " " + country.languageName
    }
}
