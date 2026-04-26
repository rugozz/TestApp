//
//  MainTabBarController.swift
//  TestApp
//
//  Created by Лисин Никита on 26.04.2026.
//

import UIKit

class MainTabBarController: UITabBarController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabs()
    }
    
    private func setupTabs() {
        // Вкладка 1: Список файлов
        let filesVC = FilesViewController()
        let filesNavController = UINavigationController(rootViewController: filesVC)
        filesNavController.tabBarItem = UITabBarItem(
            title: "Файлы",
            image: UIImage(systemName: "folder"),
            selectedImage: UIImage(systemName: "folder.fill")
        )
        
        // Вкладка 2: Настройки
        let settingsVC = SettingsViewController()
        let settingsNavController = UINavigationController(rootViewController: settingsVC)
        settingsNavController.tabBarItem = UITabBarItem(
            title: "Настройки",
            image: UIImage(systemName: "gear"),
            selectedImage: UIImage(systemName: "gear")
        )
        
        viewControllers = [filesNavController, settingsNavController]
    }
}
