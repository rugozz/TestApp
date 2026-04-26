//
//  ViewController.swift
//  TestApp
//
//  Created by Лисин Никита on 26.04.2026.
//

import UIKit
import UniformTypeIdentifiers

class FilesViewController: UIViewController {
    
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
        label.text = "Нет фотографий\nНажмите + чтобы добавить"
        label.numberOfLines = 0
        label.textAlignment = .center
        label.textColor = .secondaryLabel
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.translatesAutoresizingMaskIntoConstraints = false
        label.isHidden = true
        return label
    }()
    
    // MARK: - Properties
    private var allImages: [URL] = []
    private var displayedImages: [URL] = []
    private var isAlphabeticalSort = false
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadSortPreference()
        loadImagesFromDocuments()
        
        // Подписываемся на уведомления об изменении настроек
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(settingsChanged),
            name: NSNotification.Name("SortingPreferenceChanged"),
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(loadImagesFromDocuments),
            name: NSNotification.Name("ImagesChanged"),
            object: nil
        )
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Setup
    private func setupUI() {
        title = "Documents"
        view.backgroundColor = .systemBackground
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Добавить фотографию",
            style: .plain,
            target: self,
            action: #selector(addPhotoTapped)
        )
        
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
    
    // MARK: - Sorting
    private func loadSortPreference() {
        isAlphabeticalSort = UserDefaults.standard.bool(forKey: "alphabeticalSort")
        applySorting()
    }
    
    private func applySorting() {
        if isAlphabeticalSort {
            displayedImages = allImages.sorted { $0.lastPathComponent < $1.lastPathComponent }
        } else {
            displayedImages = allImages.sorted { url1, url2 in
                let date1 = (try? url1.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? Date.distantPast
                let date2 = (try? url2.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? Date.distantPast
                return date1 > date2
            }
        }
        collectionView.reloadData()
    }
    
    // MARK: - Documents Directory
    private func getDocumentsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    @objc func loadImagesFromDocuments() {
        let documentsURL = getDocumentsDirectory()
        
        do {
            let files = try FileManager.default.contentsOfDirectory(
                at: documentsURL,
                includingPropertiesForKeys: [.contentModificationDateKey],
                options: .skipsHiddenFiles
            )
            
            allImages = files.filter { url in
                let ext = url.pathExtension.lowercased()
                return ext == "jpg" || ext == "jpeg" || ext == "png" || ext == "heic" || ext == "gif"
            }
            
            applySorting()
            updateEmptyStateVisibility()
        } catch {
            print("Ошибка загрузки файлов: \(error)")
        }
    }
    
    private func updateEmptyStateVisibility() {
        emptyStateLabel.isHidden = !displayedImages.isEmpty
        collectionView.isHidden = displayedImages.isEmpty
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
    
    @objc private func settingsChanged() {
        loadSortPreference()
    }
}

// MARK: - UICollectionViewDataSource
extension FilesViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return displayedImages.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ImageCell", for: indexPath) as! ImageCell
        let imageURL = displayedImages[indexPath.item]
        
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
extension FilesViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        
        let detailVC = ImageDetailViewController()
        detailVC.imageURL = displayedImages[indexPath.item]
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

// MARK: - UICollectionViewDelegateFlowLayout
extension FilesViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let padding: CGFloat = 16 * 2 + 8
        let availableWidth = collectionView.frame.width - padding
        let width = availableWidth / 3
        return CGSize(width: width, height: width)
    }
}

// MARK: - UIImagePickerControllerDelegate
extension FilesViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true)
        
        guard let selectedImage = info[.originalImage] as? UIImage else { return }
        
        if let savedURL = saveImageToDocuments(selectedImage) {
            loadImagesFromDocuments()
            NotificationCenter.default.post(name: NSNotification.Name("ImagesChanged"), object: nil)
        } else {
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
