import Foundation
import SwiftUI

struct YourBreakEntryScreen: View {
    @StateObject private var loader: YourBreakWebLoader

    init(loader: YourBreakWebLoader) {
        _loader = StateObject(wrappedValue: loader)
    }

    var body: some View {
        ZStack {
            YourBreakWebViewBox(loader: loader)
                .opacity(loader.state == .finished ? 1 : 0.5)
            switch loader.state {
            case .progressing(let percent):
                YourBreakProgressIndicator(value: percent)
            case .failure(let err):
                YourBreakErrorIndicator(err: err)  // err теперь String
            case .noConnection:
                YourBreakOfflineIndicator()
            default:
                EmptyView()
            }
        }
    }
}

private struct YourBreakProgressIndicator: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            YourBreakLoadingOverlay(progress: value)
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
        }
    }
}

private struct YourBreakErrorIndicator: View {
    let err: String  // было Error, стало String
    var body: some View {
        Text("Ошибка: \(err)").foregroundColor(.red)
    }
}

private struct YourBreakOfflineIndicator: View {
    var body: some View {
        Text("Нет соединения").foregroundColor(.gray)
    }
}
