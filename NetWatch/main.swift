import Foundation
import Network

// ネットワーク監視クラス
class NetworkMonitor {
    private let monitor = NWPathMonitor()
    // ネットワーク監視は非同期で行いたいため、バックグラウンドキューで監視
    private let queue = DispatchQueue.global(qos: .background)

    func start() {
        // ネットワーク状態が変化したときに呼ばれるクロージャ
        monitor.pathUpdateHandler = { path in
            let status = path.status == .satisfied ? "接続中" : "オフライン"
            let connectionType: String
            if path.usesInterfaceType(.wifi) {
                connectionType = "Wi-Fi"
            } else if path.usesInterfaceType(.cellular) {
                connectionType = "モバイル回線"
            } else if path.usesInterfaceType(.wiredEthernet) {
                connectionType = "有線"
            } else {
                connectionType = "不明"
            }
            
            print("ネットワーク状態: \(status) (\(connectionType))")
        }
        monitor.start(queue: queue)
    }

    func stop() {
        monitor.cancel()
    }
}

// CLI実行部分
print("NetWatch を起動しました…")

let networkMonitor = NetworkMonitor()
networkMonitor.start()

// メインスレッドを終了させないために無限ループ
RunLoop.main.run()
