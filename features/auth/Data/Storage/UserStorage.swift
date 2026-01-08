import Foundation
import SQLite3

/// Very small SQLite wrapper for storing minimal `User` information.
/// Keeps a single `users` table with columns: usuario (PK), identificacion, nombre, createdAt
final class UserStorage {
    static let shared = UserStorage()

    private var db: OpaquePointer?
    // DB filename (kept in Documents). Updated per request.
    private let dbName = "userLocalTable.sqlite"

    private init() {
        do {
            try openDB()
            try createTableIfNeeded()
        } catch {
            print("[UserStorage] Init error: \(error)")
        }
    }

    private func dbURL() throws -> URL {
        let fm = FileManager.default
        guard let docs = fm.urls(for: .documentDirectory, in: .userDomainMask).first else {
            throw NSError(domain: "UserStorage", code: 1, userInfo: [NSLocalizedDescriptionKey: "Cannot find documents directory"]) }
        return docs.appendingPathComponent(dbName)
    }

    private func openDB() throws {
        let url = try dbURL()
        let path = url.path
        if sqlite3_open(path, &db) != SQLITE_OK {
            let msg = String(cString: sqlite3_errmsg(db))
            throw NSError(domain: "UserStorage", code: 2, userInfo: [NSLocalizedDescriptionKey: "Unable to open DB: \(msg)"])
        }
    }

    private func createTableIfNeeded() throws {
        // Table renamed to `userLocalTable` per request.
        let sql = "CREATE TABLE IF NOT EXISTS userLocalTable (usuario TEXT PRIMARY KEY, identificacion TEXT, nombre TEXT, createdAt TEXT)"
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) != SQLITE_OK {
            let msg = String(cString: sqlite3_errmsg(db))
            throw NSError(domain: "UserStorage", code: 3, userInfo: [NSLocalizedDescriptionKey: "Create table prepare failed: \(msg)"])
        }
        defer { sqlite3_finalize(stmt) }
        if sqlite3_step(stmt) != SQLITE_DONE {
            let msg = String(cString: sqlite3_errmsg(db))
            throw NSError(domain: "UserStorage", code: 4, userInfo: [NSLocalizedDescriptionKey: "Create table execution failed: \(msg)"])
        }
    }

    func save(_ user: User) throws {
        let sql = "REPLACE INTO userLocalTable (usuario, identificacion, nombre, createdAt) VALUES (?, ?, ?, ?)"
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) != SQLITE_OK {
            let msg = String(cString: sqlite3_errmsg(db))
            throw NSError(domain: "UserStorage", code: 5, userInfo: [NSLocalizedDescriptionKey: "Prepare failed: \(msg)"])
        }
        defer { sqlite3_finalize(stmt) }

        sqlite3_bind_text(stmt, 1, (user.usuario as NSString).utf8String, -1, nil)
        sqlite3_bind_text(stmt, 2, (user.identificacion as NSString).utf8String, -1, nil)
        sqlite3_bind_text(stmt, 3, (user.nombre as NSString).utf8String, -1, nil)
        let iso = ISO8601DateFormatter().string(from: user.createdAt)
        sqlite3_bind_text(stmt, 4, (iso as NSString).utf8String, -1, nil)

        if sqlite3_step(stmt) != SQLITE_DONE {
            let msg = String(cString: sqlite3_errmsg(db))
            throw NSError(domain: "UserStorage", code: 6, userInfo: [NSLocalizedDescriptionKey: "Execution failed: \(msg)"])
        }
    }

    func fetch(usuario: String) throws -> User? {
        let sql = "SELECT usuario, identificacion, nombre, createdAt FROM userLocalTable WHERE usuario = ? LIMIT 1"
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) != SQLITE_OK {
            let msg = String(cString: sqlite3_errmsg(db))
            throw NSError(domain: "UserStorage", code: 7, userInfo: [NSLocalizedDescriptionKey: "Prepare failed: \(msg)"])
        }
        defer { sqlite3_finalize(stmt) }

        sqlite3_bind_text(stmt, 1, (usuario as NSString).utf8String, -1, nil)

        if sqlite3_step(stmt) == SQLITE_ROW {
            let u = String(cString: sqlite3_column_text(stmt, 0))
            let identPtr = sqlite3_column_text(stmt, 1)
            let nombrePtr = sqlite3_column_text(stmt, 2)
            let createdPtr = sqlite3_column_text(stmt, 3)

            let ident = identPtr != nil ? String(cString: identPtr!) : ""
            let nombre = nombrePtr != nil ? String(cString: nombrePtr!) : ""
            let createdStr = createdPtr != nil ? String(cString: createdPtr!) : nil
            let createdAt = createdStr.flatMap { ISO8601DateFormatter().date(from: $0) } ?? Date()

            return User(usuario: u, identificacion: ident, nombre: nombre, createdAt: createdAt)
        }
        return nil
    }

    /// Fetch the first stored user (if any). Useful when only one user is stored.
    func fetchFirst() throws -> User? {
        let sql = "SELECT usuario, identificacion, nombre, createdAt FROM userLocalTable LIMIT 1"
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) != SQLITE_OK {
            let msg = String(cString: sqlite3_errmsg(db))
            throw NSError(domain: "UserStorage", code: 9, userInfo: [NSLocalizedDescriptionKey: "Prepare failed: \(msg)"])
        }
        defer { sqlite3_finalize(stmt) }

        if sqlite3_step(stmt) == SQLITE_ROW {
            let u = String(cString: sqlite3_column_text(stmt, 0))
            let identPtr = sqlite3_column_text(stmt, 1)
            let nombrePtr = sqlite3_column_text(stmt, 2)
            let createdPtr = sqlite3_column_text(stmt, 3)

            let ident = identPtr != nil ? String(cString: identPtr!) : ""
            let nombre = nombrePtr != nil ? String(cString: nombrePtr!) : ""
            let createdStr = createdPtr != nil ? String(cString: createdPtr!) : nil
            let createdAt = createdStr.flatMap { ISO8601DateFormatter().date(from: $0) } ?? Date()

            return User(usuario: u, identificacion: ident, nombre: nombre, createdAt: createdAt)
        }
        return nil
    }

    /// Delete all stored users (used for logout/clear storage).
    func deleteAllUsers() throws {
        let sql = "DELETE FROM userLocalTable"
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) != SQLITE_OK {
            let msg = String(cString: sqlite3_errmsg(db))
            throw NSError(domain: "UserStorage", code: 10, userInfo: [NSLocalizedDescriptionKey: "Prepare failed: \(msg)"])
        }
        defer { sqlite3_finalize(stmt) }

        if sqlite3_step(stmt) != SQLITE_DONE {
            let msg = String(cString: sqlite3_errmsg(db))
            throw NSError(domain: "UserStorage", code: 11, userInfo: [NSLocalizedDescriptionKey: "Delete execution failed: \(msg)"])
        }
    }

    /// Returns true if at least one user row exists in the table.
    func hasStoredUser() throws -> Bool {
        let sql = "SELECT 1 FROM userLocalTable LIMIT 1"
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) != SQLITE_OK {
            let msg = String(cString: sqlite3_errmsg(db))
            throw NSError(domain: "UserStorage", code: 8, userInfo: [NSLocalizedDescriptionKey: "Prepare failed: \(msg)"])
        }
        defer { sqlite3_finalize(stmt) }

        if sqlite3_step(stmt) == SQLITE_ROW {
            return true
        }
        return false
    }

    deinit {
        if let db = db { sqlite3_close(db) }
    }
}
