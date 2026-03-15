//
//  MovieListViewController.swift
//  Movie
//
//  Created by Gogo on 15/03/26.
//

import UIKit
import SnapKit
import RxSwift
import RxCocoa

final class MovieListViewController: UIViewController {
    private lazy var movieCollectionView = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewLayout())
    
    private let movieCellIdentifier = "MovieCell"
    private var viewModel: MovieListViewModel?
    
    private let disposeBag = DisposeBag()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupNavigationBar()
        setupCollectionView()
        setupViews()
        setupConstraints()
        setupViewModel()
        bindViewModel()
        viewModel?.onAppeared()
    }
}

private extension MovieListViewController {
    func setupNavigationBar() {
        navigationController?.navigationBar.prefersLargeTitles = true
    }
    
    func setupCollectionView() {
        movieCollectionView.delegate = self
        
        movieCollectionView.register(MovieCollectionViewCell.self, forCellWithReuseIdentifier: movieCellIdentifier)
        movieCollectionView.showsHorizontalScrollIndicator = false
        movieCollectionView.backgroundColor = .darkGray
    }
    
    func setupViews() {
        view.addSubview(movieCollectionView)
    }
    
    func setupConstraints() {
        movieCollectionView.snp.makeConstraints { make in
            make.edges.equalTo(view)
            make.width.equalTo(view.frame.width)
        }
    }
    
    func setupViewModel() {
        let client = AlamofireNetworkClient()
        let url = URL(string: "https://api.themoviedb.org/3/discover/movie")!
        let repository = MovieRemoteRepository(client: client, url: url)
        let useCase = GetMovieListUseCase(repository: repository)
        
        viewModel = DefaultMovieListViewModel(useCase: useCase)
    }
    
    func bindViewModel() {
        viewModel?.isLoading
            .subscribe { [weak self] isLoading in
                guard let self = self else { return }
                
                DispatchQueue.main.async {
                    self.title = isLoading ? "Fetching..." : "Discover Movies"
                }
            }
            .disposed(by: disposeBag)
        
        viewModel?.movies
            .bind(to: movieCollectionView.rx.items(cellIdentifier: movieCellIdentifier, cellType: MovieCollectionViewCell.self)) { index, movie, cell in
                cell.setupParameters(url: URL(string: movie.posterPath), title: movie.originalTitle)
            }
            .disposed(by: disposeBag)
        
        viewModel?.errorMessage
            .subscribe { [weak self] errorMessage in
                guard let self = self,
                      let errorMessage = errorMessage else { return }
                
                self.showAlertMessage(message: errorMessage)
        }
        .disposed(by: disposeBag)
    }
    
    func showAlertMessage(message: String) {
        let alertController = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        let dismissButton = UIAlertAction(title: "Ok", style: .default)
        let tryAgainButton = UIAlertAction(title: "Try Again", style: .default) { [weak self] _ in
            self?.viewModel?.tryAgainButtonTapped()
        }
        
        alertController.addAction(dismissButton)
        alertController.addAction(tryAgainButton)
        
        present(alertController, animated: true)
    }
}

extension MovieListViewController: UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 5
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: ( self.movieCollectionView.frame.size.width - 5 ) / 3,height:( self.movieCollectionView.frame.size.width - 20 ) / 2)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
    }

}
