//
//  MovieRemoteRepositoryTests.swift
//  MovieTests
//
//  Created by Gogo on 15/03/26.
//

import XCTest
@testable import Movie

final class MovieRemoteRepositoryTests: XCTestCase {
    
    func test_init_doNothing() {
        let client = NetworkClientSpy()
        let url = URL(string: "anyurl.com")!
        let _ = MovieRemoteRepository(client: client, url: url)
        
        XCTAssertEqual(client.messages, [])
    }
    
    func test_executeOnce_requestOnce() {
        let client = NetworkClientSpy()
        let url = URL(string: "anyurl.com")!
        let sut = MovieRemoteRepository(client: client, url: url)
        
        sut.getMovieList { _ in }
        
        XCTAssertEqual(client.messages, Array(repeating: .requested, count: 1))
    }
    
    func test_executeMore_requestMore() {
        let client = NetworkClientSpy()
        let url = URL(string: "anyurl.com")!
        let sut = MovieRemoteRepository(client: client, url: url)
        
        sut.getMovieList { _ in }
        sut.getMovieList { _ in }
        
        XCTAssertEqual(client.messages, Array(repeating: .requested, count: 2))
    }
    
    func test_clientFailed_returnError() {
        let error = NSError(domain: "Any Error", code: 1)
        let client = NetworkClientStub(result: .failure(error))
        let url = URL(string: "anyurl.com")!
        let sut = MovieRemoteRepository(client: client, url: url)
        var capturedError: NSError?
        
        sut.getMovieList { result in
            switch result {
            case .success:
                XCTFail("Expected an error, not a success")
            case .failure(let failure as NSError):
                capturedError = failure
            }
        }
        
        XCTAssertEqual(capturedError, error)
    }
    
    func test_jsonEmpty_returnSuccess() {
        let bundle = Bundle(for: MovieRemoteRepositoryTests.self)
        let jsonData = try! JsonFileLoader.load(fileName: "emptyDiscoverMovie", for: bundle)
        let (data, urlResponse) = (jsonData, URLResponse())
        let client = NetworkClientStub(result: .success((data, urlResponse)))
        let movieList = try! JSONDecoder().decode(MovieResult.self, from: data)
        let url = URL(string: "anyurl.com")!
        let sut = MovieRemoteRepository(client: client, url: url)
        var capturedMovieList = [Movie]()
        
        sut.getMovieList { result in
            switch result {
            case .success(let success):
                capturedMovieList = success
            case .failure:
                XCTFail("Expected a success, not a failure")
            }
        }
        
        XCTAssertEqual(capturedMovieList.count, movieList.results.count)
    }
    
    func test_clientReturnMovieList_returnSuccess() {
        let bundle = Bundle(for: MovieRemoteRepositoryTests.self)
        let jsonData = try! JsonFileLoader.load(fileName: "discoverMovie", for: bundle)
        let (data, urlResponse) = (jsonData, URLResponse())
        let client = NetworkClientStub(result: .success((data, urlResponse)))
        let movieList = try! JSONDecoder().decode(MovieResult.self, from: data)
        let url = URL(string: "anyurl.com")!
        let sut = MovieRemoteRepository(client: client, url: url)
        var capturedMovieList = [Movie]()
        
        sut.getMovieList { result in
            switch result {
            case .success(let success):
                capturedMovieList = success
            case .failure(let failure):
                XCTFail("Expected a success, not a failure, \(failure)")
            }
        }
        
        XCTAssertEqual(capturedMovieList.count, movieList.results.count)
    }
    
    // MARK: Helpers
    final class JsonFileLoader {
        
        private init() {}
        
        enum Error: Swift.Error {
            case fileNotFound
            case cannotDecodeDataFromURL
        }
        
        static func load(fileName: String, for bundle: Bundle) throws -> Data {
            guard let url = bundle.url(forResource: fileName, withExtension: "json") else {
                throw Error.fileNotFound
            }
            do {
                let data = try Data(contentsOf: url)
                return data
            } catch {
                throw Error.cannotDecodeDataFromURL
            }
        }
    }
    
    final class NetworkClientStub: NetworkClient {
        private let result: Result<(Data, URLResponse), Error>
        
        init(result: Result<(Data, URLResponse), Error>) {
            self.result = result
        }
        
        func get(with url: URL, completion: @escaping (Result<(Data, URLResponse), any Error>) -> Void) {
            completion(result)
        }
    }
    
    final class NetworkClientSpy: NetworkClient {
        private(set) var messages = [NetworkClientMessage]()
        
        func get(with url: URL, completion: @escaping (Result<(Data, URLResponse), any Error>) -> Void) {
            messages.append(.requested)
        }
    }
    
    enum NetworkClientMessage {
        case requested
    }
}
