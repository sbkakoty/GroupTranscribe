//
//  ConversationChatViewModel.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 08/12/22.
//

import Foundation
import FirebaseFirestore

class ConversationChatViewModel: NSObject {
    
    private var avatarColors: [String] = ["#C7127E", "#2FA9EE", "#EE2F2F", "#F3B514"]
    
    private var settings = Firestore.firestore().settings
    private var db = Firestore.firestore()
    
    func conversationHasMessages(convCode: String?, completion: @escaping (_ hasMessage: Bool?) -> ()) {
        
        self.db.collection("conversation_messages")
            .whereField("conversation", isEqualTo: convCode!)
            .getDocuments() { (querySnapshotMessage, error) in
                guard let documentsMessage = querySnapshotMessage?.documents else {
                    print("No user documents")
                    return
                }
                
                if documentsMessage.count > 0 {
                    completion(true)
                } else {
                    completion(false)
                }
            }
    }
    
    func getConversationMessages(convCode: String?, completion: @escaping (_ results: [ChatMessage]?) -> ()) {
        
        //settings.isPersistenceEnabled = true
        //db.settings = settings
        
        var chatMessages: [ChatMessage] = []
        
        var hostname: String = ""
        var hostuuid: String = ""
        
        self.db.collection("conversastions")
            .whereField("conversationcode", isEqualTo: convCode!)
            .whereField("isactive", isEqualTo: true)
            .getDocuments { (querySnapshot, error) in
                guard let document = querySnapshot?.documents.first else {
                    print("No document get conversastions")
                    completion(nil)
                    return
                }
                
                let data = document.data()
                hostname = data["hostname"] as? String ?? ""
                hostuuid = data["hostuuid"] as? String ?? ""
                
                self.db.collection("conversation_messages")
                    .whereField("conversation", isEqualTo: convCode!)
                    .order(by: "createdat", descending: false)
                    .addSnapshotListener { (querySnapshotMessage, error) in
                        
                        if error != nil {
                            completion(nil)
                        } else {
                            
                            guard let documentsMessage = querySnapshotMessage?.documents else {
                                print("No user documents")
                                completion(nil)
                                return
                            }
                            
                            chatMessages = documentsMessage.compactMap { (queryDocumentSnapshotMessage) -> ChatMessage in
                                let data = try? queryDocumentSnapshotMessage.data()
                                let uuid = data!["uuid"] as? String ?? ""
                                let message = data!["message"] as? String ?? ""
                                var createdate: Date?
                                if let ts = data!["createdat"] as? Timestamp {
                                    createdate = ts.dateValue()
                                }
                                
                                return ChatMessage(messageInUserLanguage: message, messageInEnglish: "", conversationcode: convCode!, hostname: hostname, hostuuid: hostuuid, uuid: uuid, username: "", createdat: createdate!, joined: false, joinedat: "", leave: false, leftat: "")
                            }
                            
                            completion(chatMessages)
                        }
                    }
        }
    }
    
    func sendConversationMessage(conversationcode: String?, createdat: NSDate?, message: String?, uuid: String?, completion: @escaping (_ success: Bool, _ error: Error?) -> ()) {
        
        settings.isPersistenceEnabled = false
        db.settings = settings
        
        db.collection("conversation_messages")
            .addDocument(data: ["conversation": conversationcode!, "createdat": createdat!, "message": message!, "uuid": uuid!]) { err in
            if let err = err {
                completion(false, err)
            }
            
            completion(true, nil)
        }
    }
    
    func getConversationResignedUsers(convCode: String?, completion: @escaping (_ users: [ChatUser]?) -> ()) {
        
        //settings.isPersistenceEnabled = false
        //db.settings = settings
        
        var conversationResignedUsers = [ChatUser]()
        
        db.collection("conversation_users")
            .whereField("conversationcode", isEqualTo: convCode!)
            .whereField("isactive", isEqualTo: false)
            .whereField("leave", isEqualTo: true)
            .addSnapshotListener(includeMetadataChanges: true, listener: { (querySnapshot, error) in
                guard let documents = querySnapshot?.documents else {
                    print("No documents getConversationResignedUsers")
                    return
                }
                    
                conversationResignedUsers = documents.map { (queryDocumentSnapshot) -> ChatUser in
                    let data = queryDocumentSnapshot.data()
                    var joinedatstr = ""
                    if let ts = data["joinedat"] as? Timestamp {
                        let aDate = ts.dateValue()
                        let formatter = DateFormatter()
                        formatter.dateFormat = "dd MMM, yyyy HH:mm"
                        joinedatstr = formatter.string(from: aDate)
                    }
                    var resignedatstr = ""
                    if let ts = data["resignedat"] as? Timestamp {
                        let aDate = ts.dateValue()
                        let formatter = DateFormatter()
                        formatter.dateFormat = "dd MMM, yyyy HH:mm"
                        resignedatstr = formatter.string(from: aDate)
                    }
                    let conversationcode = data["conversationcode"] as? String ?? ""
                    let isactive = data["isactive"] as? Bool ?? false
                    let username = data["username"] as? String ?? ""
                    let uuid = data["uuid"] as? String ?? ""
                    let joined = data["joined"] as? Bool ?? false
                    let leave = data["leave"] as? Bool ?? false
                    
                    return ChatUser(conversationcode: conversationcode, isactive: isactive, username: username, uuid: uuid, joined: joined, joinedat: joinedatstr, leave: leave, resignedat: resignedatstr, avatarcolor: "")
                }
                completion(conversationResignedUsers)
        })
    }
    
    func getConversationNewlyJoinedUsers(convCode: String?, completion: @escaping (_ users: [ChatUser]?) -> ()) {
        
        //settings.isPersistenceEnabled = false
        //db.settings = settings
        
        var conversationNewlyJoinedUsers = [ChatUser]()
        
        db.collection("conversation_users")
            .whereField("conversationcode", isEqualTo: convCode!)
            .whereField("isactive", isEqualTo: true)
            .whereField("joined", isEqualTo: true)
            .addSnapshotListener { (querySnapshot, error) in
                guard let documents = querySnapshot?.documents else {
                    print("No documents getConversationNewlyJoinedUsers")
                    return
                }
                    
                conversationNewlyJoinedUsers = documents.map { (queryDocumentSnapshot) -> ChatUser in
                    let data = queryDocumentSnapshot.data()
                    var joinedatstr = ""
                    if let ts = data["joinedat"] as? Timestamp {
                        let aDate = ts.dateValue()
                        let formatter = DateFormatter()
                        formatter.dateFormat = "dd MMM, yyyy HH:mm"
                        joinedatstr = formatter.string(from: aDate)
                    }
                    var resignedatstr = ""
                    if let ts = data["resignedat"] as? Timestamp {
                        let aDate = ts.dateValue()
                        let formatter = DateFormatter()
                        formatter.dateFormat = "dd MMM, yyyy HH:mm"
                        resignedatstr = formatter.string(from: aDate)
                    }
                    
                    let conversationcode = data["conversationcode"] as? String ?? ""
                    let isactive = data["isactive"] as? Bool ?? false
                    let username = data["username"] as? String ?? ""
                    let uuid = data["uuid"] as? String ?? ""
                    let joined = data["joined"] as? Bool ?? false
                    let leave = data["leave"] as? Bool ?? false
                    
                    return ChatUser(conversationcode: conversationcode, isactive: isactive, username: username, uuid: uuid, joined: joined, joinedat: joinedatstr, leave: leave, resignedat: resignedatstr, avatarcolor: "")
                }
                completion(conversationNewlyJoinedUsers)
        }
    }
    
    func addNewUser(convCode: String?, username: String?, uuid: String?, deactivatedat: NSDate?, isactive: Bool?, joined: Bool?, joinedat: NSDate?, completion: @escaping (_ success: Bool, _ error: Error?) -> ()) {
        
        //settings.isPersistenceEnabled = false
        //db.settings = settings
        
        db.collection("conversation_users")
            .addDocument(data: ["conversationcode": convCode!, "isactive": isactive!, "username": username!, "uuid": uuid!, "joined": joined!, "joinedat": joinedat!, "leave": false, "resignedat": nil]) { err in
            if let err = err {
                completion(false, err)
            }
            
            completion(true, nil)
        }
    }
    
    func joinConversation(conversationcode: String?, username: String?, uuid: String?, joinedat: NSDate?, completion: @escaping (_ success: Bool, _ error: Error?) -> ()) {
        
        //settings.isPersistenceEnabled = false
        //db.settings = settings
        
        db.collection("conversation_users")
            .whereField("conversationcode", isEqualTo: conversationcode!)
            .whereField("uuid", isEqualTo: uuid!)
            .getDocuments() { (querySnapshot, error) in
                guard let document = querySnapshot?.documents.first else {
                    print("No document conversation_users")
                    self.addNewUser(convCode: conversationcode, username: username, uuid: uuid, deactivatedat: nil, isactive: true, joined: true, joinedat: joinedat) { success, err in
                        if let err = err {
                            print("Error: \(err.localizedDescription)")
                            completion(false, err)
                        }
                        completion(true, nil)
                    }
                    return
                }
                document.reference.setData([
                    "isactive": true,
                    "username": username!,
                    "uuid": uuid!,
                    "joined": true,
                    "joinedat": joinedat!,
                    "leave": false,
                    "resignedat": nil
                ], merge: true)
                
                completion(true, nil)
            }
    }
        
    func leaveConversation(conversationcode: String?, username: String?, uuid: String?, resignedat: NSDate?, completion: @escaping (_ success: Bool, _ error: Error?) -> ()) {
        
        //settings.isPersistenceEnabled = false
        //db.settings = settings
        
        db.collection("conversation_users")
            .whereField("conversationcode", isEqualTo: conversationcode!)
            .whereField("uuid", isEqualTo: uuid!)
            .getDocuments() { (querySnapshot, error) in
                guard let document = querySnapshot?.documents.first else {
                    print("No document conversation_users")
                    return
                }
                
                document.reference.setData(["isactive": false, "username": username!, "uuid": uuid!, "joined": false, "joinedat": nil, "leave": true, "resignedat": resignedat!
                ], merge: true)
                completion(true, nil)
            }
    }
    
    func getConversationUsersAvatarColors(convCode: String?, completion: @escaping (_ userAvatarColors: [UserAvatarColor]?) -> ()) {
        
        //settings.isPersistenceEnabled = false
        //db.settings = settings
        
        db.collection("conversation_users")
            .whereField("conversationcode", isEqualTo: convCode!)
            .getDocuments { (querySnapshot, error) in
                guard let documents = querySnapshot?.documents else {
                    print("No documents getConversationUsersAvatarColors")
                    return
                }
                
                var uuids: [String] = []
                
                for i in 0..<documents.count {
                    let data = documents[i].data()
                    let uuid = data["uuid"] as? String ?? ""
                    uuids.append(uuid)
                    
                    if i == (documents.count-1) {
                        
                        let uniqueuuids = Array(Set(uuids))
                        var userAvatarColors = [UserAvatarColor]()
                        
                        for j in 0..<uniqueuuids.count {
                            
                            var avatarColor: String = ""
                            if j < self.avatarColors.count {
                                avatarColor = self.avatarColors[j]
                            } else {
                                avatarColor = self.avatarColors[self.avatarColors.count-1]
                            }
                            userAvatarColors.append(UserAvatarColor(uuid: uniqueuuids[j], avatarcolor: avatarColor))
                        }
                        
                        completion(userAvatarColors)
                    }
                }
        }
    }
    
    func getUserNameByUUID(conversationcode: String?, uuid: String?, completion: @escaping (_ userName: String?) -> ()) {
        
        //settings.isPersistenceEnabled = false
        //db.settings = settings
        
        db.collection("conversation_users")
            .whereField("conversationcode", isEqualTo: conversationcode!)
            .whereField("uuid", isEqualTo: uuid!)
            .getDocuments() { (querySnapshot, error) in
                guard let document = querySnapshot?.documents.first else {
                print("No document")
                return
            }
                
            let data = document.data()
            let username = data["username"] as? String ?? ""
            completion(username)
        }
    }
}
