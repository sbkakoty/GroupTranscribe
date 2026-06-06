//
//  GTViewParticipantsVC.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 09/12/22.
//

import UIKit

class GTViewParticipantsVC: UIViewController {
    
    let defaultLocalizer = LocalizeUtilsGT.defaultLocalizer
    
    private var conversationViewModel = ConversationViewModel()
    private var participants: [ChatUser] = []
    
    private lazy var expandViewGT: UIImageView = {
        let view = UIImageView()
        view.image = UIImage(named: "img_expand")
        view.contentMode = .scaleAspectFit
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var labelParticipantsGT: UILabel = {
        let view = UILabel()
        view.text = defaultLocalizer.stringForKey(key: "participantsLabel")
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textColor = UIColor(hex: getContentColorGT())
        view.textAlignment = .left
        view.font = UIFont.preferredFont(forTextStyle: .body).boldFont()
        view.adjustsFontForContentSizeCategory = false
        return view
    }()
    
    private lazy var viewDeviderGT: UIView = {
        let view = UIView()
        view.layer.backgroundColor = UIColor(hex: "#DDDDDD", alpha: 1)?.cgColor
        view.translatesAutoresizingMaskIntoConstraints = false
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
    
    @objc func getLeaveStatus(_ notification: Notification) {
        
        getConversationUsers()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        
        NotificationCenter.default.addObserver(self, selector: #selector(getLeaveStatus(_:)), name: Notification.Name ("com.leaveconversation"), object: nil)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        getConversationUsers()
        
        tableViewGT.register(UINib(nibName: "ParticipantsCell", bundle: nil), forCellReuseIdentifier: "participantsCell")
        tableViewGT.rowHeight = 60
        tableViewGT.estimatedRowHeight = 60
        tableViewGT.separatorStyle = .none
        
        tableViewGT.delegate = self
        tableViewGT.dataSource = self
        setupConstraintsViewParticipantsVC()
        
        // tap gesture on dimmed view to dismiss
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.closeViewParticipantsVCDimmedView))
        dimmedView.addGestureRecognizer(tapGesture)
        
        setupPanGestureViewParticipantsVC()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        animateShowDimmedViewViewParticipantsVC()
        animatePresentContainerViewParticipantsVC()
    }
    
    func setupConstraintsViewParticipantsVC() {
       
        view.addSubview(dimmedView)
        view.addSubview(containerView)
        dimmedView.translatesAutoresizingMaskIntoConstraints = false
        containerView.translatesAutoresizingMaskIntoConstraints = false
        
        containerView.addSubview(expandViewGT)
        containerView.addSubview(labelParticipantsGT)
        containerView.addSubview(viewDeviderGT)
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
            
            labelParticipantsGT.topAnchor.constraint(equalTo: expandViewGT.bottomAnchor, constant: 20.0),
            labelParticipantsGT.leftAnchor.constraint(equalTo: containerView.leftAnchor, constant: 20.0),
            
            viewDeviderGT.topAnchor.constraint(equalTo: labelParticipantsGT.bottomAnchor, constant: 20.0),
            viewDeviderGT.leftAnchor.constraint(equalTo: containerView.leftAnchor, constant: 20),
            viewDeviderGT.rightAnchor.constraint(equalTo: containerView.rightAnchor, constant: -20),
            viewDeviderGT.heightAnchor.constraint(equalToConstant: 1),
            viewDeviderGT.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            
            tableViewGT.topAnchor.constraint(equalTo: viewDeviderGT.bottomAnchor, constant: 20.0),
            tableViewGT.leftAnchor.constraint(equalTo: view.leftAnchor, constant: 20.0),
            //tableViewGT.rightAnchor.constraint(equalTo: containerView.rightAnchor, constant: -20.0),
            tableViewGT.widthAnchor.constraint(equalToConstant: view.bounds.width-40),
            tableViewGT.heightAnchor.constraint(equalToConstant: 300.0),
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
    
    func getConversationUsers() {
        conversationViewModel.getConversationParticipants(convCode: getConversationCodeGT()) { users in
            
            guard let users = users else { return }
                    
            users.forEach { user in
                
                if !user.username!.isEmpty {
                    self.participants.append(user)
                }
            }
            self.tableViewGT.reloadData()
        }
    }
    
    func setupPanGestureViewParticipantsVC() {
        // add pan gesture recognizer to the view controller's view (the whole screen)
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(self.handlePanGestureViewParticipants(gesture:)))
        // change to false to immediately listen on gesture movement
        panGesture.delaysTouchesBegan = false
        panGesture.delaysTouchesEnded = false
        view.addGestureRecognizer(panGesture)
    }
    
    // MARK: Pan gesture handler
    @objc func handlePanGestureViewParticipants(gesture: UIPanGestureRecognizer) {
        
        print("handlePanGestureViewParticipants")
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
                self.animateDismissViewViewParticipants()
            }
            else if newHeight < defaultHeight {
                // Condition 2: If new height is below default, animate back to default
                animateContainerHeightViewParticipants(defaultHeight)
            }
            else if newHeight < maximumContainerHeight && isDraggingDown {
                // Condition 3: If new height is below max and going down, set to default height
                animateContainerHeightViewParticipants(defaultHeight)
            }
            else if newHeight > defaultHeight && !isDraggingDown {
                // Condition 4: If new height is below max and going up, set to max height at top
                animateContainerHeightViewParticipants(maximumContainerHeight)
            }
        default:
            break
        }
    }
    
    @objc func closeViewParticipantsVCDimmedView() {
        
        print("closeViewParticipantsVCDimmedView")
        animateDismissViewViewParticipants()
    }
    
    func animateContainerHeightViewParticipants(_ height: CGFloat) {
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
    func animatePresentContainerViewParticipantsVC() {
        // update bottom constraint in animation block
        UIView.animate(withDuration: 0.3) {
            self.containerViewBottomConstraint?.constant = 0
            // call this to trigger refresh constraint
            self.view.layoutIfNeeded()
        }
    }
    
    func animateShowDimmedViewViewParticipantsVC() {
        dimmedView.alpha = 0
        UIView.animate(withDuration: 0.4) {
            self.dimmedView.alpha = self.maxDimmedAlpha
        }
    }
    
    func animateDismissViewViewParticipants() {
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
}

extension GTViewParticipantsVC: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        self.removeFromParentViewController()
    }
}

extension GTViewParticipantsVC: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return participants.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "participantsCell", for: indexPath as IndexPath) as! ParticipantsCell
        
        cell.setUpViewsViewParticipantsCell(cellWidth: view.bounds.width)
        cell.drawCircleViewParticipants(circleText: participants[indexPath.row].username!.prefix(1).uppercased())
        cell.userNameLabel.text = participants[indexPath.row].username!
        if participants[indexPath.row].isactive! == false {
            cell.statusLabel.text = "Left"
        }
        
        return cell
    }
}
