//
//  GetMovieListUseCaseTests.swift
//  MovieTests
//
//  Created by Gogo on 15/03/26.
//

import XCTest
@testable import Movie

final class GetMovieListUseCaseTests: XCTestCase {

    func test_init_doNothing() {
        let (_, repository) = makeSUT()
        
        XCTAssertEqual(repository.message, [])
    }
    
    func test_execute_requestOnce() {
        let (sut, repository) = makeSUT()
        
        sut.execute { _ in }
        
        XCTAssertEqual(repository.message, [MovieRemoteRepositoryMessage.request])
    }
    
    func test_executeMore_requestMore() {
        let (sut, repository) = makeSUT()
        
        sut.execute { _ in }
        sut.execute { _ in }
        
        XCTAssertEqual(repository.message, Array(repeating: .request, count: 2))
    }
    
    func test_repositoryFail_returnError() {
        let error = NSError(domain: "Any error", code: 1)
        let sut = makeSUT(result: .failure(error))
        var capturedError: NSError?
        
        sut.execute { result in
            switch result {
            case .success:
                XCTFail("Expected an error, not a success.")
            case .failure(let failure as NSError):
                capturedError = failure
            }
        }
        
        XCTAssertEqual(capturedError, error)
    }
    
    func test_clientGetsEmpty_returnSuccess() {
        let movieList = Array(repeating: createRandomMovieEntity(), count: 10)
        let sut = makeSUT(result: .success(movieList))
        var capturedMovieList = [Movie]()
        
        sut.execute { result in
            switch result {
            case .success(let success):
                capturedMovieList = success
            case .failure:
                XCTFail("Expected a success, not a failure.")
            }
        }
        
        XCTAssertEqual(capturedMovieList.count, movieList.count)
    }
    
    // MARK: Helper
    private func createRandomMovieEntity() -> Movie {
        Movie(adult: true, backdropPath: "/6yeVcxFR0j08vlv2OlL6zbewm4D.jpg", genreIds: [28, 878, 53], id: 1265609, originalLanguage: "en", originalTitle: "War Machine", overview: "On one last grueling mission during Army Ranger training, a combat engineer must lead his unit in a fight against a giant otherworldly killing machine.", popularity: 596.0341, posterPath: "/tlPgDzwIE7VYYIIAGCTUOnN4wI1.jpg", releaseDate: "2026-02-12", title: "War Machine", video: false, voteAverage: 7.196, voteCount: 718)
    }
    
    private func makeSUT(result: Result<[Movie], Error>) -> GetMovieListUseCase {
        let repository = MovieRemoteRepositoryStub(result: result)
        return GetMovieListUseCase(repository: repository)
    }
    
    private func makeSUT() -> (GetMovieListUseCase, MovieRemoteRepositorySpy) {
        let repository = MovieRemoteRepositorySpy()
        let sut = GetMovieListUseCase(repository: repository)
        
        return (sut, repository)
    }
    
    final class MovieRemoteRepositoryStub: MovieRepository {
        private let result: Result<[Movie], Error>
        
        init(result: Result<[Movie], Error>) {
            self.result = result
        }
        
        func getMovieList(completion: @escaping (Result<[Movie], Error>) -> Void) {
            completion(result)
        }
    }
    
    final class MovieRemoteRepositorySpy: MovieRepository {
        private(set) var message: [MovieRemoteRepositoryMessage] = []
        
        func getMovieList(completion: @escaping (Result<[Movie], Error>) -> Void) {
            self.message.append(MovieRemoteRepositoryMessage.request)
            completion(.success([]))
        }
    }
    
    enum MovieRemoteRepositoryMessage {
        case request
    }

}
