//
//  PlaidViewModel.swift
//  PersonalBudgetingApp
//
//  Created by Mike Putnam on 11/23/26.
//
import LinkKit
import Observation





@MainActor
@Observable
final class PlaidLinkViewModel {
    private let api: BudgetService

    init(auth: AuthViewModel) {
        self.api = BudgetService(auth: auth)
    }
    
    var session: PlaidLinkSession?
    var isPresenting = false
    //    var isReady = false
    var errorMessage: String?
    var autoOpen = false
    var didFinish = false
    var isReady = false;
    static let currentInstitutionsKey = "institutionsKey"
    static let accountsKey = "accountsKey"
    static let selectedAccountKey = "selectedAccount"
    func reset() {
        accounts = []
        selectedAccount = nil
        currentInstitutions = [:]
        session = nil
        errorMessage = nil
    }
    private static func loadInstitutions() -> [String: String] {
        KeychainHelper.read(currentInstitutionsKey, as: [String: String].self) ?? [:]
    }
    private static func loadAccounts() -> [Account] {
        KeychainHelper.read(accountsKey, as: [Account].self) ?? []
    }
    private static func loadSelectedAccount() -> Account? {
        KeychainHelper.read(selectedAccountKey, as: Account.self)
    }
    var selectedAccount: Account? = PlaidLinkViewModel.loadSelectedAccount() {
        didSet {
            guard selectedAccount != oldValue else { return }   // skip no-op writes
            if let selectedAccount {
                KeychainHelper.save(selectedAccount, for: Self.selectedAccountKey)
            } else {
                KeychainHelper.delete(Self.selectedAccountKey)
            }
        }
    }
    var currentInstitutions: [String: String] = PlaidLinkViewModel.loadInstitutions() {
        didSet {
            if !currentInstitutions.isEmpty {
                KeychainHelper.save(currentInstitutions, for: Self.currentInstitutionsKey)
            } else {
                KeychainHelper.delete(Self.currentInstitutionsKey)
            }
        }
    }
    var accounts: [Account] = PlaidLinkViewModel.loadAccounts() {
        didSet {
            if accounts.isEmpty {
                KeychainHelper.save(accounts, for: Self.accountsKey)
            } else {
                KeychainHelper.delete(Self.accountsKey)
            }
        }
    }
//    var accountSnapshots: [AccountSnapshot]
//
//    }
    func syncAllTransactionsForAccount(itemId: String) async -> SyncResultDTO? {
        do {
            return try await api.syncAccountTransactions(itemId: itemId)
        } catch {
            print("syncing transactions failed:", error)
            self.errorMessage = error.localizedDescription
            return nil
        }
    }
    func getAllTransactionsForAccount(itemId: String, accountId: String) async -> [AccountTransaction] {
        do {
            return try await api.getAccountTransactions(itemId: itemId, accountId: accountId)
        } catch {
            print("get transactions failed:", error)
            self.errorMessage = error.localizedDescription
            return []
        }
    }
    func getAllSnapshotsForAccount(itemId: String, accountId: String) async ->
    [AccountSnapshot] {
        do {
            return try await api.getAccountSnapshots(itemId: itemId, accountId: accountId)
//            print(accountSnapshots)
//            return accountSnapshots
        } catch {
            print("get snapshots failed:", error)
            self.errorMessage = error.localizedDescription
            return []
        }
        
    }
    func updateIds() async {
        do {
            currentInstitutions = try await api.getIds()
            print(currentInstitutions);
        } catch {
            print("update Ids failed:", error)
            self.errorMessage = error.localizedDescription
        }
    }
    func getAllAccounts() async {
        do {
            didFinish = false
            let fresh = try await api.getAccounts()
            if fresh != accounts {        // only touch the property when something changed
                accounts = fresh
            }
            didFinish = true
        } catch {
            errorMessage = error.localizedDescription
            didFinish = true
        }
    }
    func prepare() async {
        isReady = false
        do {
            let token = try await api.createLinkToken()   // POST /api/plaid/link-token
            let config = LinkTokenConfiguration(
                token: token,
                onSuccess: { [weak self] success in
                    Task { @MainActor in
                        self?.isPresenting = false
                        do {
                            // in onSuccess:
                            let body = ExchangeBody(
                                publicToken: success.publicToken,
                                institutionId: success.metadata.institution.id,
                                institutionName: success.metadata.institution.name,
                                accounts: success.metadata.accounts.map { LinkedAccountDTO(name: $0.name, mask: $0.mask) }
                            )
                            try await self?.api.exchange(body:body)   // JSONEncoder().encode(body), Content-Type: application/json
                            print("Exchange OK")
                        } catch {
                            print("Exchange failed:", error)
                            self?.errorMessage = error.localizedDescription
                        }
                        self?.didFinish =   true
//                        await self?.prepare()  fresh token for the next open
                    }
                },
                onExit: { [weak self] exit in
                    Task { @MainActor in
                        self?.isPresenting = false
                        if exit.error != nil { self?.errorMessage = "Couldn't connect. Try again." }
                        self?.didFinish = true
//                        await self?.prepare()
                    }
                },
                onEvent: { _ in },
                onLoad: { [weak self] in
                    Task { @MainActor in
                        guard let self else { return }
                        self.isReady = true
                        if self.autoOpen {
                            self.autoOpen = false      // only once
                            self.isPresenting = true   // opens the sheet
                        }
                    }
                }
            )
            session = try Plaid.createPlaidLinkSession(configuration: config)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
