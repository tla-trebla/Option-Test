//
//  MovieCollectionViewCell.swift
//  Movie
//
//  Created by Gogo on 16/03/26.
//

import UIKit
import SnapKit
import Kingfisher

final class MovieCollectionViewCell: UICollectionViewCell {
    private lazy var vStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 5
        
        return stackView
    }()
    
    private lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        
        return imageView
    }()
    
    private lazy var movieTitleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .heavy)
        
        return label
    }()
    
    init() {
        super.init(frame: .zero)
        setupViews()
        setupConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setupParameters(url: URL?, title: String) {
        imageView.kf.setImage(with: url)
        movieTitleLabel.text = title
    }
}

private extension MovieCollectionViewCell {
    func setupViews() {
        addSubview(vStackView)
        vStackView.addArrangedSubview(imageView)
        vStackView.addArrangedSubview(movieTitleLabel)
    }
    
    func setupConstraints() {
        vStackView.snp.makeConstraints { make in
            make.edges.equalTo(self)
        }
    }
}
