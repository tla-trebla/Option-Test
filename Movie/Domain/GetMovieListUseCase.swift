//
//  GetMovieListUseCase.swift
//  Movie
//
//  Created by Gogo on 15/03/26.
//

final class GetMovieListUseCase {
    private let repository: MovieRepository
    
    init(repository: MovieRepository) {
        self.repository = repository
    }
    
    func execute(completion: @escaping (Result<[Movie], Error>) -> Void) {
        repository.getMovieList(completion: completion)
    }
}
