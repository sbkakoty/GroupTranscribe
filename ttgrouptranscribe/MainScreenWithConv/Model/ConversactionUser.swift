//
//  ConversactionUsers.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 05/12/22.
//

import Foundation

struct ConversationUser: Hashable {
    var id: String = UUID().uuidString
    var conversationcode: String?
    var createdat: String?
    var uuid: [String]?
    var usernames: [String]?
    
    init(conversationcode: String, createdat: String, uuid: [String], usernames: [String]) {
        self.conversationcode = conversationcode
        self.createdat = createdat
        self.uuid = uuid
        self.usernames = usernames
    }
}
