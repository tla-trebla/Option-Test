//
//  MovieListViewModel.swift
//  Movie
//
//  Created by Gogo on 15/03/26.
//

import RxRelay

protocol MovieListViewModelInput {
    func onAppeared()
    func tryAgainButtonTapped()
}

protocol MovieListViewModelOutput {
    var movies: BehaviorRelay<[Movie]> { get }
    var errorMessage: BehaviorRelay<String?> { get }
    var isLoading: BehaviorRelay<Bool> { get }
}

protocol MovieListViewModel: MovieListViewModelInput, MovieListViewModelOutput {}

final class DefaultMovieListViewModel: MovieListViewModel {
    private let useCase: GetMovieListUseCase
    
    var movies: BehaviorRelay<[Movie]> = BehaviorRelay(value: [])
    var errorMessage: BehaviorRelay<String?> = BehaviorRelay(value: nil)
    var isLoading: BehaviorRelay<Bool> = BehaviorRelay(value: false)
    
    init(useCase: GetMovieListUseCase) {
        self.useCase = useCase
    }
    
    func onAppeared() {
        isLoading.accept(true)
        
        useCase.execute { [weak self] result in
            switch result {
            case .success(let success):
                self?.movies.accept(success)
            case .failure(let failure):
                self?.handleError(failure)
            }
            
            self?.isLoading.accept(false)
        }
    }
    
    func tryAgainButtonTapped() {
        reload()
    }
    
    private func handleError(_ error: Error) {
        guard let error = error as? RepositoryError else {
            errorMessage.accept("Unknown error occured. Please try again later.")
            return
        }
        
        switch error {
        case .decodingError:
            errorMessage.accept("Something went wrong. Please try again later.")
        }
    }
    
    private func reload() {
        onAppeared()
    }
}
