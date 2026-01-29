import UIKit

let queryDictionary: [String: String] = [
    "term": "Apple",
    "country": "us",
    "limit": "10",
    "media": "music"
]

extension Data{
    func prettyPrintedJSONString(){
        guard
            let jsonObject = try?
                JSONSerialization.jsonObject(with: self, options: []),
            let jsonData = try?
                JSONSerialization.data(withJSONObject: jsonObject, options: [ .prettyPrinted]),
            let prettyJSONString = String(data: jsonData, encoding: .utf8)else{
            print ( " failed to read JSON Object .")
            return
        }
        print( prettyJSONString)
    }
}
var urlComponents=URLComponents(string: "https://itunes.apple.com/search")!
urlComponents.queryItems=queryDictionary.map{URLQueryItem(name: $0.key, value: $0.value)}

Task{
    let ( data,response)=try await
    URLSession.shared.data(from: urlComponents.url!)
    
    if let httpRespnse = response as? HTTPURLResponse,
       httpRespnse.statusCode==200{
        
        data.prettyPrintedJSONString()
        
    }
}
struct SearchResponse: Codable {
    let results: [StoreItem]
}
struct StoreItem : Codable{
    let name: String
    let artist:String
    let kind: String
    let description: String
    let url: String
    
    
    enum CodingKeys: CodingKey {
        case name
        case artist
        case kind
        case description
        case url
    }
    
    enum AdditionalKeys: CodingKey {
        
        case description
        case longDescription
    }
    
    
    init ( from decoder:Decoder) throws{
        let values = try decoder.container(keyedBy: CodingKeys.self)
        name = try values.decode( String.self,forKey: CodingKeys.name)
        artist=try values.decode( String.self,forKey: CodingKeys.artist)
        kind=try values.decode( String.self,forKey: CodingKeys.kind)
        url=try values.decode( String.self,forKey: CodingKeys.url)
        
        if let description=try? values.decode(String.self,forKey:CodingKeys.description){
            self.description=description
        }else {
            let additionalValues=try decoder.container(keyedBy: AdditionalKeys.self)
            description = ( try? additionalValues.decode( String.self,forKey: AdditionalKeys.longDescription)) ?? ""
        }
    }
}



enum ErrorsFetcher: Error, LocalizedError {
    case invalidStatusCode
}

func fetchItems(matching query: [String: String]) async throws -> [StoreItem] {
    
    var urlComponents = URLComponents(string: "https://itunes.apple.com/search")!
    urlComponents.queryItems = queryDictionary.map { URLQueryItem(name: $0.key, value: $0.value) }
    
    let (data, response) = try await URLSession.shared.data(from: urlComponents.url!)
    
    guard let httpResponse = response as? HTTPURLResponse,
          httpResponse.statusCode == 200 else {
        throw ErrorsFetcher.invalidStatusCode
    }
    
    let decoder = JSONDecoder()
    let searchResponse = try decoder.decode(SearchResponse.self, from: data)
    return searchResponse.results
}

/*let queryDictionary: [String: String] = [
    "term": "Apple",
    "country": "us",
    "limit": "10",
    "media": "music"
]*/
Task{
    do{
        let storeItems=try await fetchItems(matching: queryDictionary)
        storeItems.forEach {
            item in print ("""
                 name:"\( item.name)
                artist:\( item.artist)
                kind:\( item.kind)
                description:\( item.description)
                 artwork URL:\( item.url)
              """)
        }
            
    }catch{
        print( error)
    }
    
}


