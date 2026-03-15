//
//  LoadingViewController.swift
//  Movie
//
//  Created by Gogo on 16/03/26.
//

import UIKit
import SnapKit

final class LoadingViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let spinner = UIActivityIndicatorView(style: .medium)
        spinner.startAnimating()
        view.addSubview(spinner)
        
        spinner.snp.makeConstraints { make in
            make.centerX.equalTo(view.snp.centerX)
            make.centerY.equalTo(view.snp.centerY)
        }
    }
}
