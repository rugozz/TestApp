//
//  ViewController.swift
//  TestApp
//
//  Created by Лисин Никита on 26.04.2026.
//

import UIKit
import UniformTypeIdentifiers

class ViewController: UIViewController {
    
    // MARK: - UI Elements
    private let collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumInteritemSpacing = 8
        layout.minimumLineSpacing = 8
        layout.sectionInset = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .systemBackground
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.register(ImageCell.self, forCellWithReuseIdentifier: "ImageCell")
        return collectionView
    }()
    
    private let emptyStateLabel: UILabel = {
        let label = UILabel()
        label.text = "Нет фотографий"
        label.numberOfLines = 0
        label.textAlignment = .center
        label.textColor = .secondaryLabel
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.translatesAutoresizingMaskIntoConstraints = false
        label.isHidden = true
        return label
    }()
    
    // MARK: - Properties
    private var images: [URL] = []
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadImagesFromDocuments()
    }
    
    // MARK: - Setup
    private func setupUI() {
        title = "Documents"
        view.backgroundColor = .systemBackground
        
        // Добавляем кнопку "Добавить фотографию"
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Добавить фотографию",
            style: .plain,
            target: self,
            action: #selector(addPhotoTapped)
        )
        
        // Setup collection view
        view.addSubview(collectionView)
        view.addSubview(emptyStateLabel)
        
        collectionView.delegate = self
        collectionView.dataSource = self
        
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            emptyStateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    // MARK: - Documents Directory
    private func getDocumentsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    

    func loadImagesFromDocuments() {
        let documentsURL = getDocumentsDirectory()
        
        do {
            let files = try FileManager.default.contentsOfDirectory(
                at: documentsURL,
                includingPropertiesForKeys: [.contentModificationDateKey],
                options: .skipsHiddenFiles
            )
            
            // Фильтруем только изображения и сортируем по дате изменения (новые сверху)
            images = files
                .filter { url in
                    let ext = url.pathExtension.lowercased()
                    return ext == "jpg" || ext == "jpeg" || ext == "png" || ext == "heic" || ext == "gif"
                }
                .sorted { url1, url2 in
                    let date1 = (try? url1.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? Date.distantPast
                    let date2 = (try? url2.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? Date.distantPast
                    return date1 > date2
                }
            
            updateEmptyStateVisibility()
            collectionView.reloadData()
        } catch {
            print("Ошибка загрузки файлов: \(error)")
        }
    }
    
    private func updateEmptyStateVisibility() {
        emptyStateLabel.isHidden = !images.isEmpty
        collectionView.isHidden = images.isEmpty
    }
    
    // MARK: - Save Image
    private func saveImageToDocuments(_ image: UIImage) -> URL? {
        guard let data = image.jpegData(compressionQuality: 0.9) else { return nil }
        
        let filename = "IMG_\(Date().timeIntervalSince1970).jpg"
        let fileURL = getDocumentsDirectory().appendingPathComponent(filename)
        
        do {
            try data.write(to: fileURL)
            return fileURL
        } catch {
            print("Ошибка сохранения изображения: \(error)")
            return nil
        }
    }
    
    // MARK: - Actions
    @objc private func addPhotoTapped() {
        let imagePicker = UIImagePickerController()
        imagePicker.sourceType = .photoLibrary
        imagePicker.delegate = self
        imagePicker.allowsEditing = false
        imagePicker.mediaTypes = [UTType.image.identifier]
        present(imagePicker, animated: true)
    }
}

// MARK: - UICollectionViewDataSource
extension ViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return images.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ImageCell", for: indexPath) as! ImageCell
        let imageURL = images[indexPath.item]
        
        // Загружаем изображение асинхронно
        DispatchQueue.global(qos: .userInitiated).async {
            if let image = UIImage(contentsOfFile: imageURL.path) {
                DispatchQueue.main.async {
                    cell.configure(with: image)
                }
            }
        }
        return cell
    }
}

// MARK: - UICollectionViewDelegate
extension ViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        
        // Показываем полноэкранный просмотр
        let detailVC = ImageDetailViewController()
        detailVC.imageURL = images[indexPath.item]
        detailVC.mainViewController = self
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

// MARK: - UICollectionViewDelegateFlowLayout
extension ViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let padding: CGFloat = 16 * 2 + 8 // левый + правый + межстрочный
        let availableWidth = collectionView.frame.width - padding
        let width = availableWidth / 3
        return CGSize(width: width, height: width)
    }
}

// MARK: - UIImagePickerControllerDelegate
extension ViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true)
        
        guard let selectedImage = info[.originalImage] as? UIImage else { return }
        
        // Сохраняем изображение
        if let savedURL = saveImageToDocuments(selectedImage) {
            // Обновляем массив
            images.insert(savedURL, at: 0)
            updateEmptyStateVisibility()
            
            // Анимированно добавляем ячейку
            collectionView.performBatchUpdates {
                collectionView.insertItems(at: [IndexPath(item: 0, section: 0)])
            }
        } else {
            // Показываем ошибку
            let alert = UIAlertController(
                title: "Ошибка",
                message: "Не удалось сохранить фотографию",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        }
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
}
