//
//  StoreItem.swift
//  iTunesSearch
//
//  Created by Hala Ramy on 11/09/2025.
//
import UIKit


struct SearchResponse: Codable {
    let results: [StoreItem]
}

enum StoreItemError: Error, LocalizedError {
    case itemsNotFound
}

struct StoreItem: Codable {
    var trackName : String
    var artistName : String
    var kind : String
    var description : String
    var artistView : URL
    
    enum CodingKeys: String, CodingKey {
        case trackName
        case artistName
        case kind
        case description
        case artistView = "artworkUrl100"
    }
    
    enum AdditionalKeys: String, CodingKey {
        case longDescription
    }
    
    init(from decoder: Decoder) throws {
        // Main container
        let values = try decoder.container(keyedBy: CodingKeys.self)
        
        trackName = try values.decode(String.self, forKey: .trackName)
        artistName = try values.decode(String.self, forKey: .artistName)
        kind = try values.decode(String.self, forKey: .kind)
        artistView = try values.decode(URL.self, forKey: .artistView)
        
        if let description = try? values.decode(String.self, forKey: CodingKeys.description) {
            self.description = description
        } else {
            let additionalValues = try decoder.container(keyedBy: AdditionalKeys.self)
            description = (try? additionalValues.decode(String.self, forKey: AdditionalKeys.longDescription)) ?? ""
        }
    }
}
