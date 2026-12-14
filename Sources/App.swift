import SwiftUI

@main
struct OnToeicApp: App {
    @StateObject private var store = Store()
    @AppStorage("appearance") private var appearance = 0

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .tint(.indigo)
                .preferredColorScheme(appearance == 1 ? .light : appearance == 2 ? .dark : nil)
        }
    }
}

struct RootView: View {
    @EnvironmentObject var store: Store

    var body: some View {
        TabView {
            TodayView()
                .tabItem { Label("Hôm nay", systemImage: "sun.max.fill") }
            VocabHomeView()
                .tabItem { Label("Từ vựng", systemImage: "rectangle.stack.fill") }
            GrammarHomeView()
                .tabItem { Label("Ngữ pháp", systemImage: "text.book.closed.fill") }
            ProgressTabView()
                .tabItem { Label("Tiến độ", systemImage: "chart.line.uptrend.xyaxis") }
            SettingsView()
                .tabItem { Label("Cài đặt", systemImage: "gearshape.fill") }
        }
        .minimizeTabBarOnScroll()
    }
}
