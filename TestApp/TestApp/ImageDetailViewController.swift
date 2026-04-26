//
//  ImageDetailViewController.swift
//  TestApp
//
//  Created by Лисин Никита on 26.04.2026.
//

import UIKit

class ImageDetailViewController: UIViewController {
    
    var imageURL: URL?
    weak var mainViewController: FilesViewController?
    
    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.minimumZoomScale = 1.0
        scrollView.maximumZoomScale = 4.0
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        return scrollView
    }()
    
    private let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadImage()
    }
    
    private func setupUI() {
        view.backgroundColor = .black
        title = "Просмотр"
        
        view.addSubview(scrollView)
        scrollView.addSubview(imageView)
        scrollView.delegate = self
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            imageView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            imageView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
        
        // Добавляем кнопку удаления
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .trash,
            target: self,
            action: #selector(deleteTapped)
        )
    }
    
    private func loadImage() {
        guard let imageURL = imageURL,
              let image = UIImage(contentsOfFile: imageURL.path) else { return }
        imageView.image = image
    }
    
    @objc private func deleteTapped() {
        let alert = UIAlertController(
            title: "Удалить фото?",
            message: "Это действие нельзя отменить",
            preferredStyle: .actionSheet
        )
        
        alert.addAction(UIAlertAction(title: "Удалить", style: .destructive) { [weak self] _ in
            self?.deleteImage()
        })
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        
        present(alert, animated: true)
    }
    
    private func deleteImage() {
        guard let imageURL = imageURL else { return }
        
        do {
            try FileManager.default.removeItem(at: imageURL)
            
            // Обновляем экран со списком через mainViewController
            mainViewController?.loadImagesFromDocuments()
            
            // Возвращаемся на предыдущий экран
            navigationController?.popViewController(animated: true)
        } catch {
            let alert = UIAlertController(
                title: "Ошибка",
                message: "Не удалось удалить фото",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        }
    }
}

extension ImageDetailViewController: UIScrollViewDelegate {
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        return imageView
    }
}
