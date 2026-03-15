//
//  MovieResult.swift
//  Movie
//
//  Created by Gogo on 15/03/26.
//

struct MovieResult: Codable {
    let page: Int
    let results: [Movie]
    let totalPages: Int
    let totalResults: Int
    
    enum CodingKeys: String, CodingKey {
        case page
        case results
        case totalPages = "total_pages"
        case totalResults = "total_results"
    }
}
