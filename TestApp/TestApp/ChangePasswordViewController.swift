//
//  ChangePasswordViewController.swift
//  TestApp
//
//  Created by Лисин Никита on 26.04.2026.
//

import UIKit
import KeychainAccess

class ChangePasswordViewController: UIViewController {
    
    // MARK: - UI Elements
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Смена пароля"
        label.font = .systemFont(ofSize: 28, weight: .bold)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let oldPasswordTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Текущий пароль"
        textField.isSecureTextEntry = true
        textField.borderStyle = .roundedRect
        textField.font = .systemFont(ofSize: 16)
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    private let newPasswordTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Новый пароль (мин. 4 символа)"
        textField.isSecureTextEntry = true
        textField.borderStyle = .roundedRect
        textField.font = .systemFont(ofSize: 16)
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    private let confirmPasswordTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Подтвердите новый пароль"
        textField.isSecureTextEntry = true
        textField.borderStyle = .roundedRect
        textField.font = .systemFont(ofSize: 16)
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    private let changeButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Сменить пароль", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let errorLabel: UILabel = {
        let label = UILabel()
        label.textColor = .systemRed
        label.font = .systemFont(ofSize: 14)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // MARK: - Properties
    private let keychain = Keychain(service: "com.yourapp.password")
    private let passwordKey = "appPassword"
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel,
            target: self,
            action: #selector(cancelTapped)
        )
        
        view.addSubview(titleLabel)
        view.addSubview(oldPasswordTextField)
        view.addSubview(newPasswordTextField)
        view.addSubview(confirmPasswordTextField)
        view.addSubview(changeButton)
        view.addSubview(errorLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            oldPasswordTextField.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 40),
            oldPasswordTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            oldPasswordTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            oldPasswordTextField.heightAnchor.constraint(equalToConstant: 50),
            
            newPasswordTextField.topAnchor.constraint(equalTo: oldPasswordTextField.bottomAnchor, constant: 16),
            newPasswordTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            newPasswordTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            newPasswordTextField.heightAnchor.constraint(equalToConstant: 50),
            
            confirmPasswordTextField.topAnchor.constraint(equalTo: newPasswordTextField.bottomAnchor, constant: 16),
            confirmPasswordTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            confirmPasswordTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            confirmPasswordTextField.heightAnchor.constraint(equalToConstant: 50),
            
            changeButton.topAnchor.constraint(equalTo: confirmPasswordTextField.bottomAnchor, constant: 30),
            changeButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            changeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            changeButton.heightAnchor.constraint(equalToConstant: 50),
            
            errorLabel.topAnchor.constraint(equalTo: changeButton.bottomAnchor, constant: 16),
            errorLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            errorLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])
        
        changeButton.addTarget(self, action: #selector(changePasswordTapped), for: .touchUpInside)
    }
    
    @objc private func cancelTapped() {
        dismiss(animated: true)
    }
    
    @objc private func changePasswordTapped() {
        errorLabel.isHidden = true
        
        guard let oldPassword = oldPasswordTextField.text, !oldPassword.isEmpty else {
            showError("Введите текущий пароль")
            return
        }
        
        guard let newPassword = newPasswordTextField.text, !newPassword.isEmpty else {
            showError("Введите новый пароль")
            return
        }
        
        guard newPassword.count >= 4 else {
            showError("Новый пароль должен содержать минимум 4 символа")
            return
        }
        
        guard let confirmPassword = confirmPasswordTextField.text, confirmPassword == newPassword else {
            showError("Пароли не совпадают")
            return
        }
        
        // Проверяем текущий пароль
        guard let savedPassword = try? keychain.getString(passwordKey) else {
            showError("Ошибка: пароль не найден")
            return
        }
        
        if oldPassword != savedPassword {
            showError("Неверный текущий пароль")
            return
        }
        
        // Сохраняем новый пароль
        do {
            try keychain.set(newPassword, key: passwordKey)
            
            // Показываем успех и закрываем
            let alert = UIAlertController(
                title: "Успех",
                message: "Пароль успешно изменен",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                self.dismiss(animated: true)
            })
            present(alert, animated: true)
        } catch {
            showError("Ошибка при сохранении пароля: \(error.localizedDescription)")
        }
    }
    
    private func showError(_ message: String) {
        errorLabel.text = message
        errorLabel.isHidden = false
        
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.error)
    }
}
