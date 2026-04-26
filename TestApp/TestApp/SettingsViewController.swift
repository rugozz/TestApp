//
//  SettingsViewController.swift
//  TestApp
//
//  Created by Лисин Никита on 26.04.2026.
//

import UIKit
import KeychainAccess

class SettingsViewController: UIViewController {
    
    // MARK: - UI Elements
    private let tableView: UITableView = {
        let table = UITableView(frame: .zero, style: .insetGrouped)
        table.translatesAutoresizingMaskIntoConstraints = false
        return table
    }()
    
    // MARK: - Properties
    private let keychain = Keychain(service: "com.yourapp.password")
    private let passwordKey = "appPassword"
    
    enum SettingSection: Int, CaseIterable {
        case sorting
        case password
    }
    
    enum SortingRow: Int, CaseIterable {
        case alphabeticalSort
    }
    
    enum PasswordRow: Int, CaseIterable {
        case changePassword
    }
    
    private var isAlphabeticalSort: Bool {
        get { UserDefaults.standard.bool(forKey: "alphabeticalSort") }
        set {
            UserDefaults.standard.set(newValue, forKey: "alphabeticalSort")
            NotificationCenter.default.post(name: NSNotification.Name("SortingPreferenceChanged"), object: nil)
        }
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    // MARK: - Setup
    private func setupUI() {
        title = "Настройки"
        view.backgroundColor = .systemBackground
        
        view.addSubview(tableView)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Cell")
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func showChangePasswordScreen() {
        let changePasswordVC = ChangePasswordViewController()
        let navController = UINavigationController(rootViewController: changePasswordVC)
        present(navController, animated: true)
    }
}

// MARK: - UITableViewDataSource
extension SettingsViewController: UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return SettingSection.allCases.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        guard let section = SettingSection(rawValue: section) else { return 0 }
        
        switch section {
        case .sorting:
            return SortingRow.allCases.count
        case .password:
            return PasswordRow.allCases.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath)
        
        guard let section = SettingSection(rawValue: indexPath.section) else { return cell }
        
        switch section {
        case .sorting:
            let row = SortingRow(rawValue: indexPath.row)!
            switch row {
            case .alphabeticalSort:
                cell.textLabel?.text = "Сортировка по алфавиту"
                let switchView = UISwitch()
                switchView.isOn = isAlphabeticalSort
                switchView.addTarget(self, action: #selector(sortingSwitchChanged(_:)), for: .valueChanged)
                cell.accessoryView = switchView
                cell.selectionStyle = .none
            }
            
        case .password:
            let row = PasswordRow(rawValue: indexPath.row)!
            switch row {
            case .changePassword:
                cell.textLabel?.text = "Сменить пароль"
                cell.textLabel?.textColor = .systemBlue
                cell.accessoryType = .disclosureIndicator
                cell.selectionStyle = .default
                cell.accessoryView = nil
            }
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        guard let section = SettingSection(rawValue: section) else { return nil }
        
        switch section {
        case .sorting:
            return "Отображение"
        case .password:
            return "Безопасность"
        }
    }
    
    @objc private func sortingSwitchChanged(_ sender: UISwitch) {
        isAlphabeticalSort = sender.isOn
    }
}

// MARK: - UITableViewDelegate
extension SettingsViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        guard let section = SettingSection(rawValue: indexPath.section) else { return }
        
        switch section {
        case .sorting:
            break
        case .password:
            let row = PasswordRow(rawValue: indexPath.row)!
            if row == .changePassword {
                showChangePasswordScreen()
            }
        }
    }
}
