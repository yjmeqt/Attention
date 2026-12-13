import Foundation
import SwiftData

/// A list this person shared, from when the app could share lists. Nothing reads or writes these
/// any more. The model stays because the CloudKit schema that carries it is deployed to Production,
/// and because each record's delete token is the only proof of ownership the server accepts for
/// taking that list down.
@Model
final class SharedListRecord {
    /// The server's ID: the list is at `https://attentioncard.com/l/<listID>`.
    var listID = ""
    var title = ""
    var itemCount = 0
    var createdAt = Date.now
    var deleteToken = ""

    init(listID: String, title: String, itemCount: Int, deleteToken: String, createdAt: Date = .now) {
        self.listID = listID
        self.title = title
        self.itemCount = itemCount
        self.deleteToken = deleteToken
        self.createdAt = createdAt
    }
}
