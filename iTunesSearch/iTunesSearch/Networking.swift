//
//  Networking.swift
//  iTunesSearch
//
//  Created by Hala Ramy on 11/09/2025.
//
import UIKit

class Networking {
    static func fetchImage (url: URL) async throws -> UIImage{
        
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let response = response as? HTTPURLResponse , response.statusCode == 200 else{
            throw StoreItemError.itemsNotFound
        }
        guard let image = UIImage(data: data)else{
            throw StoreItemError.itemsNotFound
        }
        return image
    }
}
