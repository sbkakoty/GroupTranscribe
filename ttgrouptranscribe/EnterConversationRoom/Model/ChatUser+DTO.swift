//
//  ConversationUser.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 08/12/22.
//

import Foundation

struct ChatUser: Codable {
    var conversationcode: String?
    var deactivatedat: String?
    var isactive: Bool?
    var username: String?
    var uuid: String?
    var joined: Bool?
    var joinedat: String?
    var leave: Bool?
    var resignedat: String?
    var avatarcolor: String?
}
