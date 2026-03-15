//
//  NetworkClient.swift
//  Movie
//
//  Created by Gogo on 15/03/26.
//

import Foundation
import Alamofire

protocol NetworkClient {
    func get(with url: URL, completion: @escaping (Result<(Data, URLResponse), any Error>) -> Void)
}

final class AlamofireNetworkClient: NetworkClient {
    func get(with url: URL, completion: @escaping (Result<(Data, URLResponse), any Error>) -> Void) {
        let headers = HTTPHeaders([
            HTTPHeader(name: "accept", value: "application/json"),
            HTTPHeader(name: "Authorization", value: "Bearer eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiIyNGFhNWY4ODYzZDViNGQ2MmJhNGM4NTNiY2ZjOWUxYiIsIm5iZiI6MTc3MzU3NzcwMi4zMjQsInN1YiI6IjY5YjZhNWU2ZTVmMmI0ZTdmYTNiOTVmOCIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.OP6ZCHf2eZF7kgjns6zBhB5TlpPQKQVKYtIaaevtaBs")
        ])
        
        let dispatchGroup = DispatchGroup()
        
        dispatchGroup.enter()
        AF.request(url, headers: headers).response { [weak self] response in
            guard let self = self,
                  let data = response.data,
                  let response = response.response else {
                completion(.failure(NetworkClientError.invalidRequest))
                dispatchGroup.leave()
                return
            }
            
            completion(.success((data, response)))
            dispatchGroup.leave()
        }
    }
}

enum NetworkClientError: Error {
    case invalidRequest
}
