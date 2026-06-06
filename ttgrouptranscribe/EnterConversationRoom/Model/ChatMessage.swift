//
//  ChatMessage.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 08/12/22.
//

import Foundation

class ChatMessage {
    var messageInUserLanguage: String?
    var messageInEnglish: String?
    var conversationcode: String?
    var hostname: String?
    var hostuuid: String?
    var uuid: String?
    var username: String?
    var createdat: Date?
    var joined: Bool?
    var joinedat: String?
    var leave: Bool?
    var leftat: String?
    
    init(messageInUserLanguage: String?, messageInEnglish: String?, conversationcode: String?, hostname: String?, hostuuid: String?, uuid: String?, username: String?, createdat: Date?, joined: Bool?, joinedat: String?, leave: Bool?, leftat: String?) {
        self.messageInUserLanguage = messageInUserLanguage
        self.messageInEnglish = messageInEnglish
        self.conversationcode = conversationcode
        self.hostname = hostname
        self.hostuuid = hostuuid
        self.uuid = uuid
        self.username = username
        self.createdat = createdat
        self.joined = joined
        self.joinedat = joinedat
        self.leave = leave
        self.leftat = leftat
    }
}
