//
//  MovieRemoteRepository.swift
//  Movie
//
//  Created by Gogo on 15/03/26.
//

import Foundation

protocol MovieRepository {
    func getMovieList(completion: @escaping (Result<[Movie], Error>) -> Void)
}

final class MovieRemoteRepository: MovieRepository {
    private let client: NetworkClient
    private let url: URL
    
    init(client: NetworkClient, url: URL) {
        self.client = client
        self.url = url
    }
    
    func getMovieList(completion: @escaping (Result<[Movie], any Error>) -> Void) {
        client.get(with: url) { result in
            switch result {
            case .success((let data, _)):
                do {
                    let result = try JSONDecoder().decode(MovieResult.self, from: data)
                    let movieList = result.results
                    completion(.success(movieList))
                } catch {
                    completion(.failure(RepositoryError.decodingError))
                }
            case .failure(let failure):
                completion(.failure(failure))
            }
        }
    }
}

enum RepositoryError: Error {
    case decodingError
}
