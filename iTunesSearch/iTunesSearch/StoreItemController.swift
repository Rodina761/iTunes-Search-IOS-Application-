//
//  StoreItemController.swift
//  iTunesSearch
//
//  Created by Hala Ramy on 11/09/2025.
//
import UIKit


class StoreItemController{

    func fetchItems(matching query: [String: String]) async throws -> [StoreItem]{
        let baseUrl = "https://itunes.apple.com/search"
        var UrlComponents = URLComponents(string: baseUrl)!
        UrlComponents.queryItems = query.map{
            URLQueryItem(name: $0.key, value: $0.value)
        }
        
        let (data, response) = try await URLSession.shared.data(from: UrlComponents.url!)
        guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                      throw StoreItemError.itemsNotFound
                  }
        let decoder = JSONDecoder()
        let searchResponse = try decoder.decode(SearchResponse.self, from: data)
        
        return searchResponse.results
    }
}
