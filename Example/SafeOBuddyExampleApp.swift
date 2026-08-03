import SwiftUI
import SafeOBuddySDK

/// Example iOS App demonstrating SafeLock SDK usage
/// Matches Android SDK callback pattern
@main
struct SafeOBuddyExampleApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            if appState.isAuthenticated {
                MainTabView()
                    .environmentObject(appState)
            } else {
                LoginView()
                    .environmentObject(appState)
            }
        }
    }
}

// MARK: - App State

/// App state management
/// Manages SafeLock instance and handles callbacks
final class AppState: NSObject, ObservableObject, OnSafeAuthListener {
    @Published var safeLock: SafeLock?
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var locks: [AllLocksBean.InfoBean] = []
    @Published var records: [GateRecordsBean.InfoBean] = []

    override init() {
        super.init()
        initializeSafeLock()
    }

    private func initializeSafeLock() {
        // Initialize SafeLock with self as delegate
        // Matches Android: SafeLock mSafeLock = new SafeLock(activity, listener)
        self.safeLock = SafeLock(delegate: self)
    }

    func login(username: String, password: String) {
        guard let safeLock = safeLock else {
            errorMessage = "SafeLock not initialized"
            return
        }

        isLoading = true
        errorMessage = nil

        // Call authUser - matches Android: mSafeLock.authUser(username, password, appVersion, appName)
        safeLock.authUser(username, password, "1.0.0", "SafeOBuddy Example")
    }

    func getDeviceList() {
        guard let safeLock = safeLock else {
            errorMessage = "SafeLock not initialized"
            return
        }

        isLoading = true
        errorMessage = nil

        // Call getDeviceList - matches Android: mSafeLock.getDevices()
        // Note: Android SDK calls onSafeDevices callback
        safeLock.getDeviceList()
    }

    func performLockAction(lockId: String, actionCode: Int) {
        guard let safeLock = safeLock else {
            errorMessage = "SafeLock not initialized"
            return
        }

        isLoading = true
        errorMessage = nil

        // Call manualLockAction - matches Android: mSafeLock.manualLockAction(lockId, actionCode)
        // Action codes: 70 = close, 71 = open
        safeLock.manualLockAction(lockId, actionCode)
    }

    func getLockRecords(deviceCode: String) {
        guard let safeLock = safeLock else {
            errorMessage = "SafeLock not initialized"
            return
        }

        isLoading = true
        errorMessage = nil

        // Call getLockRecords - matches Android: mSafeLock.getLockRecords(deviceCode)
        safeLock.getLockRecords(deviceCode)
    }

    // MARK: - OnSafeAuthListener Implementation

    /// Callback when authentication completes
    /// Matches Android: void onSafeAuth(String code, String message)
    func onSafeAuth(_ code: String, _ message: String) {
        DispatchQueue.main.async {
            self.isLoading = false

            if code.isSafeLockSuccess {
                self.isAuthenticated = true
                self.errorMessage = nil
            } else {
                self.isAuthenticated = false
                self.errorMessage = "Auth failed: \(message) (Code: \(code))"
            }
        }
    }

    /// Callback when device list is retrieved
    /// Matches Android: void onSafeDevices(String code, String message, ArrayList<AllLocksBean.InfoBean> mListLocks)
    func onSafeDevices(_ code: String, _ message: String, _ locks: [AllLocksBean.InfoBean]) {
        DispatchQueue.main.async {
            self.isLoading = false

            if code.isSafeLockSuccess {
                self.locks = locks
                self.errorMessage = nil
            } else {
                self.locks = []
                self.errorMessage = "Failed to get devices: \(message) (Code: \(code))"
            }
        }
    }

    /// Callback when lock records are retrieved
    /// Matches Android: void onSafeRecords(String code, String message, ArrayList<GateRecordsBean.InfoBean> mListLocks)
    func onSafeRecords(_ code: String, _ message: String, _ records: [GateRecordsBean.InfoBean]) {
        DispatchQueue.main.async {
            self.isLoading = false

            if code.isSafeLockSuccess {
                self.records = records
                self.errorMessage = nil
            } else {
                self.records = []
                self.errorMessage = "Failed to get records: \(message) (Code: \(code))"
            }
        }
    }

    /// Callback when lock action completes
    /// Matches Android: void onSafeLockAction(String code, String message, String type)
    func onSafeLockAction(_ code: String, _ message: String, _ type: String) {
        DispatchQueue.main.async {
            self.isLoading = false

            if code.isSafeLockSuccess {
                self.errorMessage = nil
            } else {
                self.errorMessage = "Lock \(type) failed: \(message) (Code: \(code))"
            }
        }
    }
}

// MARK: - Login View

struct LoginView: View {
    @EnvironmentObject private var appState: AppState
    @State private var username = ""
    @State private var password = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                VStack(spacing: 16) {
                    Text("SafeOBuddy")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.blue)

                    Text("Lock Management System")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 40)

                VStack(spacing: 12) {
                    TextField("Username", text: $username)
                        .textFieldStyle(.roundedBorder)
                        .autocapitalization(.none)
                        .disabled(appState.isLoading)

                    SecureField("Password", text: $password)
                        .textFieldStyle(.roundedBorder)
                        .disabled(appState.isLoading)
                }
                .padding(.horizontal, 20)
                .padding(.top, 30)

                if let errorMessage = appState.errorMessage {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.horizontal, 20)
                }

                Button(action: login) {
                    HStack {
                        if appState.isLoading {
                            ProgressView()
                                .progressViewStyle(.circular)
                                .tint(.white)
                        }
                        Text("Login")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .disabled(appState.isLoading || username.isEmpty || password.isEmpty)

                Spacer()
            }
        }
    }

    private func login() {
        appState.login(username: username, password: password)
    }
}

// MARK: - Main Tab View

struct MainTabView: View {
    @EnvironmentObject private var appState: AppState

    var body: some Scene {
        WindowGroup {
            TabView {
                LocksView()
                    .tabItem {
                        Label("Locks", systemImage: "lock.fill")
                    }

                LockControlView()
                    .tabItem {
                        Label("Control", systemImage: "hand.raised.fill")
                    }

                RecordsView()
                    .tabItem {
                        Label("Records", systemImage: "list.bullet")
                    }

                SettingsView()
                    .tabItem {
                        Label("Settings", systemImage: "gear")
                    }
            }
            .environmentObject(appState)
        }
    }
}

// MARK: - Locks View

struct LocksView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        NavigationStack {
            VStack {
                if appState.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                } else if appState.locks.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "lock.slash")
                            .font(.system(size: 48))
                            .foregroundColor(.gray)

                        Text("No Locks")
                            .font(.headline)

                        Text("Pull to refresh or load locks")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                } else {
                    List(appState.locks.indices, id: \.self) { index in
                        Text("Lock #\(index + 1)")
                    }
                }
            }
            .navigationTitle("Locks")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { appState.getDeviceList() }) {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .refreshable {
                appState.getDeviceList()
                try? await Task.sleep(nanoseconds: 1_000_000_000)
            }
            .onAppear {
                if appState.locks.isEmpty && !appState.isLoading {
                    appState.getDeviceList()
                }
            }
        }
    }
}

// MARK: - Lock Control View

struct LockControlView: View {
    @EnvironmentObject private var appState: AppState
    @State private var selectedLockIndex: Int?

    var body: some View {
        NavigationStack {
            VStack {
                if appState.locks.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "lock.open.fill")
                            .font(.system(size: 48))
                            .foregroundColor(.gray)

                        Text("No Locks Available")
                            .font(.headline)

                        Text("Go to Locks tab to load locks")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                } else {
                    List {
                        ForEach(appState.locks.indices, id: \.self) { index in
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Lock #\(index + 1)")
                                    .font(.headline)

                                HStack(spacing: 12) {
                                    Button(action: {
                                        // Action code 71 = open (from Android SDK)
                                        appState.performLockAction(lockId: "lock_\(index)", actionCode: 71)
                                    }) {
                                        Label("Open", systemImage: "lock.open.fill")
                                            .frame(maxWidth: .infinity)
                                    }
                                    .buttonStyle(.bordered)
                                    .disabled(appState.isLoading)

                                    Button(action: {
                                        // Action code 70 = close (from Android SDK)
                                        appState.performLockAction(lockId: "lock_\(index)", actionCode: 70)
                                    }) {
                                        Label("Close", systemImage: "lock.fill")
                                            .frame(maxWidth: .infinity)
                                    }
                                    .buttonStyle(.bordered)
                                    .disabled(appState.isLoading)
                                }
                            }
                            .padding(.vertical, 8)
                        }
                    }
                }

                if let message = appState.errorMessage {
                    HStack {
                        Image(systemName: "exclamationmark.circle")
                            .foregroundColor(.red)

                        Text(message)
                            .font(.caption)

                        Spacer()
                    }
                    .padding()
                    .background(Color.red.opacity(0.1))
                }
            }
            .navigationTitle("Lock Control")
            .disabled(appState.isLoading)
        }
    }
}

// MARK: - Records View

struct RecordsView: View {
    @EnvironmentObject private var appState: AppState
    @State private var selectedDeviceCode = ""

    var body: some View {
        NavigationStack {
            VStack {
                if appState.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                } else if appState.records.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "doc.text")
                            .font(.system(size: 48))
                            .foregroundColor(.gray)

                        Text("No Records")
                            .font(.headline)

                        Text("Load records to see activity")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                } else {
                    List(appState.records.indices, id: \.self) { index in
                        Text("Record #\(index + 1)")
                    }
                }
            }
            .navigationTitle("Lock Records")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { appState.getLockRecords(deviceCode: "DEFAULT_DEVICE") }) {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .onAppear {
                if appState.records.isEmpty && !appState.isLoading {
                    appState.getLockRecords(deviceCode: "DEFAULT_DEVICE")
                }
            }
        }
    }
}

// MARK: - Settings View

struct SettingsView: View {
    @EnvironmentObject private var appState: AppState
    @State private var showingConfirmation = false

    var body: some View {
        NavigationStack {
            List {
                Section("About") {
                    LabeledContent("SDK Version", value: SDKConstants.sdkVersion)
                    LabeledContent("App Version", value: "1.0.0")
                }

                Section("Account") {
                    Button(role: .destructive, action: { showingConfirmation = true }) {
                        Label("Logout", systemImage: "person.crop.circle.badge.xmark")
                    }
                }
            }
            .navigationTitle("Settings")
            .confirmationDialog("Logout", isPresented: $showingConfirmation) {
                Button("Logout", role: .destructive) {
                    appState.isAuthenticated = false
                    appState.errorMessage = nil
                    appState.locks = []
                    appState.records = []
                }
            } message: {
                Text("Are you sure you want to logout?")
            }
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(AppState())
}
