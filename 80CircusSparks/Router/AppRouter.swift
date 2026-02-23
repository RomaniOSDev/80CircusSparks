//
//  AppRouter.swift
//  TestRouter
//
//  Created by Роман Главацкий on 22.02.2026.
//

import UIKit
import SwiftUI

class AppRouter {
    
    private let initialURLString = "https://xylodromrepository.site/QxPHB6"
    private  let targetDateString = "01.02.2026"
    
    func initialViewController() -> UIViewController {
        let persistence = PersistenceManager.shared

        print("📱 AppRouter: hasShownContentView = \(persistence.hasShownContentView)")
        print("📱 AppRouter: savedUrl = \(persistence.savedUrl ?? "nil")")
        print("📱 AppRouter: hasSuccessfulWebViewLoad = \(persistence.hasSuccessfulWebViewLoad)")
        
        
        if persistence.hasShownContentView {
            return createContentViewController()
        }else{
            if checkDate() {
                if let savedUrlString = persistence.savedUrl,
                   !savedUrlString.isEmpty,
                   URL(string: savedUrlString) != nil {
                    print("🌐 AppRouter: Restoring saved URL: \(savedUrlString)")
                    return createWebViewController(with: savedUrlString)
                }
                
                print("📱 AppRouter: First launch, checking URL availability")
                return createLaunchRouterViewController()
            } else {
                // Дата ещё не наступила — показываем ContentView и запоминаем, чтобы не перепроверять
                persistence.hasShownContentView = true
                return createContentViewController()
            }
        }
    }
    
    //MARK: - Date
    private func checkDate() -> Bool {
       
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd.MM.yyyy"
        let targetDate = dateFormatter.date(from: targetDateString) ?? Date()
        let currentDate = Date()
            
            if currentDate < targetDate {
                print("low data")
                return false
            }else{
                print("high data")
                return true
                }
    }
    
    // MARK: - Private Methods
    
    private func createWebViewController(with urlString: String) -> UIViewController {
        let webViewContainer = PrivacyWebView(
            urlString: urlString,
            onFailure: { [weak self] in
                print("❌ AppRouter: Saved URL no longer available")
                PersistenceManager.shared.hasShownContentView = true
                self?.switchToContentView()
            },
            onSuccess: {
                print("✅ AppRouter: Saved URL successfully loaded")
                PersistenceManager.shared.hasSuccessfulWebViewLoad = true
            }
        )
        
        let hostingController = UIHostingController(rootView: webViewContainer)
        hostingController.modalPresentationStyle = .fullScreen
        return hostingController
    }
    
    private func createContentViewController() -> UIViewController {
        PersistenceManager.shared.hasShownContentView = true
        let contentView = ContentView()
        let hostingController = UIHostingController(rootView: contentView)
        hostingController.modalPresentationStyle = .fullScreen
        return hostingController
    }
    
    private func createLaunchRouterViewController() -> UIViewController {
        let launchView = StartMainView()
        let launchVC = UIHostingController(rootView: launchView)
        launchVC.modalPresentationStyle = .fullScreen

        checkInitialURL { [weak self] success, finalURL in
            DispatchQueue.main.async {
                if success, let url = finalURL {
                    print("✅ AppRouter: Initial URL is available, switching to WebView")
                    PersistenceManager.shared.savedUrl = url
                    PersistenceManager.shared.hasSuccessfulWebViewLoad = true
                    self?.switchToWebView(with: url)
                } else {
                    print("❌ AppRouter: Initial URL is not available, switching to ContentView")
                    PersistenceManager.shared.hasShownContentView = true
                    self?.switchToContentView()
                }
            }
        }
        
        return launchVC
    }
    
    private func checkInitialURL(completion: @escaping (Bool, String?) -> Void) {
        guard let url = URL(string: initialURLString) else {
            completion(false, nil)
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "HEAD"
        request.timeoutInterval = 10
        
        URLSession.shared.dataTask(with: request) { _, response, error in
            if let error = error {
                print("🌐 AppRouter: URL check failed with error: \(error.localizedDescription)")
                completion(false, nil)
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse {
                print("🌐 AppRouter: URL check returned status code: \(httpResponse.statusCode)")
                // URL доступен если не 404
                let isAvailable = httpResponse.statusCode != 404
                completion(isAvailable, isAvailable ? self.initialURLString : nil)
            } else {
                completion(false, nil)
            }
        }.resume()
    }
    
    // MARK: - Navigation Methods
    
    private func switchToContentView() {
        let contentVC = createContentViewController()
        switchToViewController(contentVC)
    }
    
    private func switchToWebView(with urlString: String) {
        let webVC = createWebViewController(with: urlString)
        switchToViewController(webVC)
    }
    
    private func switchToViewController(_ viewController: UIViewController) {
        guard let window = UIApplication.shared.windows.first else {
            print("❌ AppRouter: No window found")
            return
        }
        
        UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: {
            window.rootViewController = viewController
        }, completion: nil)
    }
}
