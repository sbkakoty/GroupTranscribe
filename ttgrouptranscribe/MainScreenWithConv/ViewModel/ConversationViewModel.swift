//
//  ConversationViewModel.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 03/12/22.
//

import Foundation
import FirebaseFirestore

class ConversationViewModel: NSObject {
    
    private var settings = Firestore.firestore().settings
    private var db = Firestore.firestore()
    
    func getConversationByUUID(uuid: String?, completion: @escaping (_ results: [Conversation]?) -> ()) {
        
        settings.isPersistenceEnabled = false
        db.settings = settings
        
        var conversations = [Conversation]()
        
        db.collection("conversastions")
            .whereField("hostuuid", isEqualTo: uuid!)
            .whereField("isactive", isEqualTo: true)
            .order(by: "createdat", descending: true)
            .getDocuments() { (querySnapshot, error) in
            guard let documents = querySnapshot?.documents else {
                print("No documents")
                return
            }

            conversations = documents.map { (queryDocumentSnapshot) -> Conversation in
                let data = queryDocumentSnapshot.data()
                let conversationcode = data["conversationcode"] as? String ?? ""
                let hostname = data["hostname"] as? String ?? ""
                let hostuuid = data["hostuuid"] as? String ?? ""
                var conversationdatestr = ""
                if let ts = data["createdat"] as? Timestamp {
                    let aDate = ts.dateValue()
                    let formatter = DateFormatter()
                    formatter.dateFormat = "dd MMM, yyyy HH:mm"
                    conversationdatestr = formatter.string(from: aDate)
                }
               
                return Conversation(conversationcode: conversationcode, hostname: hostname, hostuuid: hostuuid, createdat: conversationdatestr)
            }
            
            completion(conversations)
        }
    }
    
    func getConversationUsersByConversationCode(convCode: String?, completion: @escaping (_ results: [Conversation]?) -> ()) {
        
        settings.isPersistenceEnabled = false
        db.settings = settings
        
        var conversations = [Conversation]()
        
        db.collection("conversastions")
            .whereField("conversationcode", isEqualTo: convCode!)
            .whereField("isactive", isEqualTo: true)
            .order(by: "createdat", descending: true)
            .getDocuments() { (querySnapshot, error) in
            guard let documents = querySnapshot?.documents else {
                print("No documents")
                return
            }

            conversations = documents.map { (queryDocumentSnapshot) -> Conversation in
                let data = queryDocumentSnapshot.data()
                let conversationcode = data["conversationcode"] as? String ?? ""
                let hostname = data["hostname"] as? String ?? ""
                let hostuuid = data["hostuuid"] as? String ?? ""
                var conversationdatestr = ""
                if let ts = data["createdat"] as? Timestamp {
                    let aDate = ts.dateValue()
                    let formatter = DateFormatter()
                    formatter.dateFormat = "dd MMM, yyyy HH:mm"
                    conversationdatestr = formatter.string(from: aDate)
                }
                let isactive = data["isactive"] as? Bool ?? false
               
                return Conversation(conversationcode: conversationcode, hostname: hostname, hostuuid: hostuuid, createdat: conversationdatestr, isactive: "\(isactive)")
            }
            
            completion(conversations)
        }
    }
    
    func getConversationUsers(convCode: String?, completion: @escaping (_ userCount: [ChatUser]?) -> ()) {
        
        settings.isPersistenceEnabled = false
        db.settings = settings
        
        var conversationUsers = [ChatUser]()
        
        db.collection("conversation_users")
            .whereField("conversationcode", isEqualTo: convCode!)
            .getDocuments { (querySnapshot, error) in
            guard let documents = querySnapshot?.documents else {
                print("No documents")
                return
            }
            
            conversationUsers = documents.map { (queryDocumentSnapshot) -> ChatUser in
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
                
                //if !conversationUsers.contains(where: { $0.uuid == uuid }) {
                    return ChatUser(conversationcode: conversationcode, isactive: isactive, username: username, uuid: uuid, joined: joined, joinedat: joinedatstr, leave: leave, resignedat: resignedatstr, avatarcolor: "")
                //}
                
                //return ChatUser()
            }
            completion(conversationUsers)
        }
    }
    
    func getConversationParticipants(convCode: String?, completion: @escaping (_ userCount: [ChatUser]?) -> ()) {
        
        settings.isPersistenceEnabled = false
        db.settings = settings
        
        var conversationUsers = [ChatUser]()
        
        db.collection("conversation_users")
            .whereField("conversationcode", isEqualTo: convCode!)
            .addSnapshotListener { (querySnapshot, error) in
            guard let documents = querySnapshot?.documents else {
                print("No documents")
                return
            }
            
            conversationUsers = documents.map { (queryDocumentSnapshot) -> ChatUser in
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
            completion(conversationUsers)
        }
    }
    
    func getConversationActiveUsers(convCode: String?, completion: @escaping (_ users: [ChatUser]?) -> ()) {
        
        settings.isPersistenceEnabled = false
        db.settings = settings
        
        var conversationUsers = [ChatUser]()
        
        db.collection("conversation_users")
            .whereField("conversationcode", isEqualTo: convCode!)
            .whereField("isactive", isEqualTo: true)
            .addSnapshotListener { (querySnapshot, error) in
            guard let documents = querySnapshot?.documents else {
                print("No documents")
                return
            }
                
            conversationUsers = documents.map { (queryDocumentSnapshot) -> ChatUser in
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
            
            completion(conversationUsers)
        }
    }
    
    func addAdvertisingUUID(advertisinguuid: String?, uuid: String?, completion: @escaping (_ success: Bool, _ error: Error?) -> ()) {
        
        //settings.isPersistenceEnabled = false
        //db.settings = settings
        db.collection("conversation_users_uuid").document(uuid!).setData(["advertisinguuid": advertisinguuid!, "uuid": uuid!], merge: true)
    }
    
    func getNearbyDeviceUUIDByAdvertisingUUID(advertisinguuid: String, completion: @escaping (_ uuid: String?, _ error: Error?) -> ()) {
        
        settings.isPersistenceEnabled = false
        db.settings = settings
        
        db.collection("conversation_users_uuid")
            .whereField("advertisinguuid", isEqualTo: advertisinguuid)
            .getDocuments() { (querySnapshot, err) in
                guard let document = querySnapshot?.documents.first else {
                    print("No document conversation_users_uuid")
                    completion("", err)
                    return
                }
                
                let data = document.data()
                let uuid = data["uuid"] as? String ?? ""
                completion(uuid, nil)
            }
    }
    
    func addNewConversation(conversationcode: String?, hostname: String?, hostuuid: String?, createdat: NSDate?, isactive: Bool?, completion: @escaping (_ success: Bool, _ error: Error?) -> ()) {
        
        settings.isPersistenceEnabled = false
        db.settings = settings
        
        //let conversationcode = randomStringGT(length: 5)
        
        db.collection("conversastions")
            .whereField("conversationcode", isEqualTo: conversationcode!)
            .getDocuments() { (querySnapshot, err) in
                if querySnapshot?.documents.first == nil {
                    self.db.collection("conversastions")
                        .addDocument(data: ["conversationcode": conversationcode, "createdat": createdat!, "isactive": isactive!, "hostname": hostname!, "hostuuid": hostuuid!]) { err in
                        if let err = err {
                            print(err.localizedDescription)
                            completion(false, err)
                        }
                        
                        completion(true, nil)
                    }
                } else {
                    completion(false, err)
                }
            }
    }
    
    func deactivateConversation(convCode: String?, hostuuid: String?, completion: @escaping (_ success: Bool, _ error: Error?) -> ()) {
        
        settings.isPersistenceEnabled = false
        db.settings = settings
        
        db.collection("conversastions")
            .whereField("conversationcode", isEqualTo: convCode!)
            .whereField("hostuuid", isEqualTo: hostuuid!)
            .whereField("isactive", isEqualTo: true)
            .getDocuments() { (querySnapshot, err) in
                guard let document = querySnapshot?.documents.first else {
                    print("No document deactivateConversation")
                    return
                }
                
                document.reference.updateData([
                    "isactive": false
                ]) { err in
                    if let err = err {
                        completion(false, err)
                    }
                    
                    completion(true, nil)
            }
        }
    }
}
