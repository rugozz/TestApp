//
//  PasswordViewController.swift
//  TestApp
//
//  Created by Лисин Никита on 26.04.2026.
//

import UIKit
import KeychainAccess

class PasswordViewController: UIViewController {
    
    // MARK: UI Elements
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Добро пожаловать"
        label.font = .systemFont(ofSize: 28, weight: .bold)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Создайте пароль"
        label.font = .systemFont(ofSize: 16)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let passwordTextField: UITextField = {
           let textField = UITextField()
           textField.placeholder = "Введите пароль"
           textField.isSecureTextEntry = true
           textField.borderStyle = .roundedRect
           textField.font = .systemFont(ofSize: 16)
           textField.translatesAutoresizingMaskIntoConstraints = false
           return textField
       }()
       
       private let actionButton: UIButton = {
           let button = UIButton(type: .system)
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
       
       private let activityIndicator: UIActivityIndicatorView = {
           let indicator = UIActivityIndicatorView(style: .medium)
           indicator.hidesWhenStopped = true
           indicator.translatesAutoresizingMaskIntoConstraints = false
           return indicator
       }()
       
       // MARK: - Properties
       private let keychain = Keychain(service: "com.yourapp.password")
       private let passwordKey = "appPassword"
       
       private var isPasswordSet: Bool {
           return (try? keychain.getString(passwordKey)) != nil
       }
       
       private var isCreatingPassword = false
       private var firstPassword: String?
       private var currentState: PasswordState = .enter
       
       enum PasswordState {
           case enter      // Обычный ввод пароля
           case create     // Создание нового пароля (первый ввод)
           case confirm    // Подтверждение пароля
       }
       
       // MARK: - Lifecycle
       override func viewDidLoad() {
           super.viewDidLoad()
           setupUI()
           updateUIForCurrentState()
       }
       
       // MARK: - Setup
       private func setupUI() {
           view.backgroundColor = .systemBackground
           
           view.addSubview(titleLabel)
           view.addSubview(subtitleLabel)
           view.addSubview(passwordTextField)
           view.addSubview(actionButton)
           view.addSubview(errorLabel)
           view.addSubview(activityIndicator)
           
           NSLayoutConstraint.activate([
               titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 60),
               titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
               titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
               
               subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
               subtitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
               subtitleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
               
               passwordTextField.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 40),
               passwordTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
               passwordTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
               passwordTextField.heightAnchor.constraint(equalToConstant: 50),
               
               actionButton.topAnchor.constraint(equalTo: passwordTextField.bottomAnchor, constant: 20),
               actionButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
               actionButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
               actionButton.heightAnchor.constraint(equalToConstant: 50),
               
               errorLabel.topAnchor.constraint(equalTo: actionButton.bottomAnchor, constant: 16),
               errorLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
               errorLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
               
               activityIndicator.centerXAnchor.constraint(equalTo: actionButton.centerXAnchor),
               activityIndicator.centerYAnchor.constraint(equalTo: actionButton.centerYAnchor)
           ])
           
           passwordTextField.delegate = self
           actionButton.addTarget(self, action: #selector(actionButtonTapped), for: .touchUpInside)
           
           // Добавляем обработку нажатия на Return
           passwordTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
       }
       
       private func updateUIForCurrentState() {
           errorLabel.isHidden = true
           passwordTextField.text = ""
           
           if isPasswordSet {
               // Режим входа с существующим паролем
               titleLabel.text = "Введите пароль"
               subtitleLabel.text = "Пожалуйста, введите ваш пароль для доступа"
               actionButton.setTitle("Войти", for: .normal)
               actionButton.backgroundColor = .systemBlue
               isCreatingPassword = false
               currentState = .enter
           } else {
               // Режим создания пароля
               titleLabel.text = "Создайте пароль"
               subtitleLabel.text = "Пароль должен содержать минимум 4 символа"
               actionButton.setTitle("Создать пароль", for: .normal)
               actionButton.backgroundColor = .systemGreen
               isCreatingPassword = true
               currentState = .create
               firstPassword = nil
           }
       }
       
       private func updateForConfirmState() {
           titleLabel.text = "Повторите пароль"
           subtitleLabel.text = "Введите пароль еще раз для подтверждения"
           actionButton.setTitle("Подтвердить", for: .normal)
           passwordTextField.text = ""
           currentState = .confirm
       }
       
       private func resetToCreateState() {
           titleLabel.text = "Создайте пароль"
           subtitleLabel.text = "Пароль должен содержать минимум 4 символа"
           actionButton.setTitle("Создать пароль", for: .normal)
           passwordTextField.text = ""
           firstPassword = nil
           currentState = .create
           errorLabel.isHidden = true
       }
       
       private func showError(_ message: String) {
           errorLabel.text = message
           errorLabel.isHidden = false
           passwordTextField.text = ""
           
           // Вибрация при ошибке
           let generator = UINotificationFeedbackGenerator()
           generator.notificationOccurred(.error)
       }
       
       @objc private func actionButtonTapped() {
           guard let password = passwordTextField.text, !password.isEmpty else {
               showError("Пожалуйста, введите пароль")
               return
           }
           
           if isPasswordSet {
               // Проверка существующего пароля
               verifyExistingPassword(password)
           } else {
               // Создание нового пароля
               handlePasswordCreation(password)
           }
       }
       
       private func verifyExistingPassword(_ password: String) {
           guard let savedPassword = try? keychain.getString(passwordKey) else {
               showError("Ошибка: пароль не найден")
               return
           }
           
           if password == savedPassword {
               // Пароль верный - переходим в главное приложение
               navigateToMainApp()
           } else {
               showError("Неверный пароль. Попробуйте снова.")
           }
       }
       
       private func handlePasswordCreation(_ password: String) {
           switch currentState {
           case .create:
               // Первый ввод пароля
               if password.count < 4 {
                   showError("Пароль должен содержать минимум 4 символа")
                   return
               }
               firstPassword = password
               updateForConfirmState()
               
           case .confirm:
               // Подтверждение пароля
               guard let firstPassword = firstPassword else {
                   resetToCreateState()
                   return
               }
               
               if password == firstPassword {
                   // Сохраняем пароль в Keychain
                   do {
                       try keychain.set(password, key: passwordKey)
                       navigateToMainApp()
                   } catch {
                       showError("Ошибка при сохранении пароля: \(error.localizedDescription)")
                   }
               } else {
                   showError("Пароли не совпадают. Попробуйте снова.")
                   resetToCreateState()
               }
               
           case .enter:
               break
           }
       }
       
       private func navigateToMainApp() {
           let mainTabBarController = MainTabBarController()
           mainTabBarController.modalTransitionStyle = .crossDissolve
           mainTabBarController.modalPresentationStyle = .fullScreen
           present(mainTabBarController, animated: true)
       }
       
       @objc private func textFieldDidChange() {
           // Скрываем ошибку при начале ввода
           if !errorLabel.isHidden {
               errorLabel.isHidden = true
           }
       }
   }

   // MARK: - UITextFieldDelegate
   extension PasswordViewController: UITextFieldDelegate {
       func textFieldShouldReturn(_ textField: UITextField) -> Bool {
           actionButtonTapped()
           return true
       }
   }
