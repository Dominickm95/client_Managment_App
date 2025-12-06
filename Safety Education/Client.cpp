//
//  client.cpp
//  Safety Education
//
//  Created by Dominick Mason on 10/4/25.
//

#include "Client.h"
#include <ctime>
#include <iostream>
#include <algorithm> 

using namespace std;

sqlite3* db = nullptr;
vector<Client> clients;
int nextId = 1;


bool initDatabase(const string& dbPath) {
    int rc = sqlite3_open(dbPath.c_str(), &db);
    if (rc != SQLITE_OK) {
        cerr << "Cannot open database at " << dbPath << ": " << sqlite3_errmsg(db) << endl;
        return false;
    }

    //SQL (EXISTS, INTEGER, full columns, indexes)
    const char* sql = R"(
        CREATE TABLE IF NOT EXISTS clients (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            address TEXT NOT NULL,
            balance REAL DEFAULT 0.0
        );
        CREATE TABLE IF NOT EXISTS payments (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            client_id INTEGER NOT NULL,
            amount REAL NOT NULL,
            date TEXT NOT NULL,
            FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE CASCADE
        );
        CREATE TABLE IF NOT EXISTS attendance (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            client_id INTEGER NOT NULL,
            date TEXT NOT NULL,
            status TEXT DEFAULT 'present',
            notes TEXT,
            created_at TEXT DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE CASCADE
        );
        CREATE INDEX IF NOT EXISTS idx_client_id ON payments(client_id);
        CREATE INDEX IF NOT EXISTS idx_attendance_client_date ON attendance(client_id, date);
    )";

    char* errMsg = nullptr;
    rc = sqlite3_exec(db, sql, nullptr, nullptr, &errMsg);
    if (rc != SQLITE_OK) {
        cerr << "SQL error: " << errMsg << endl;
        sqlite3_free(errMsg);
        sqlite3_close(db);
        db = nullptr;
        return false;
    }

    sqlite3_exec(db, "PRAGMA journal_mode=WAL;", nullptr, nullptr, nullptr);  // Durability
    cout << "DB initialized at: " << dbPath << endl;
    return true;
}

//  inserts to DB + cache
void addClient(const string& name, const string& address, const string& programType, double initialBalance) {
    if (name.empty() || address.empty()) return;

    sqlite3_stmt* stmt;
    const char* sql = "INSERT INTO clients (name, address,  initialBalance) VALUES (?, ?, ?);";
    int rc = sqlite3_prepare_v2(db, sql, -1, &stmt, nullptr);
    if (rc == SQLITE_OK) {
        sqlite3_bind_text(stmt, 1, name.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 2, address.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 3, programType.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_double(stmt, 4, initialBalance);
        rc = sqlite3_step(stmt);
        if (rc == SQLITE_DONE) {
            int newId = static_cast<int>(sqlite3_last_insert_rowid(db));
            Client client{newId, name, address, programType, initialBalance, {}, {}};
            clients.push_back(client);
            nextId = max(nextId, newId + 1);
        }
        sqlite3_finalize(stmt);
    }
    if (rc != SQLITE_DONE) cerr << "Add client error: " << sqlite3_errmsg(db) << endl;
}

//Inserts to DB + updates cache
void addPayment(size_t index, double amount) {
    if (index >= clients.size() || amount <= 0) return;

    Client& client = clients[index];
    string date = getCurrentDate();

    sqlite3_exec(db, "BEGIN TRANSACTION;", nullptr, nullptr, nullptr);  // Atomic

    // Insert payment
    sqlite3_stmt* stmt;
    const char* sqlInsert = "INSERT INTO payments (client_id, amount, date) VALUES (?, ?, ?);";
    int rc = sqlite3_prepare_v2(db, sqlInsert, -1, &stmt, nullptr);
    if (rc == SQLITE_OK) {
        sqlite3_bind_int(stmt, 1, client.id);
        sqlite3_bind_double(stmt, 2, amount);
        sqlite3_bind_text(stmt, 3, date.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_step(stmt);
        sqlite3_finalize(stmt);
    }

    // Update balance
    client.balance -= amount;
    const char* sqlUpdate = "UPDATE clients SET balance = balance - ? WHERE id = ?;";
    rc = sqlite3_prepare_v2(db, sqlUpdate, -1, &stmt, nullptr);
    if (rc == SQLITE_OK) {
        sqlite3_bind_double(stmt, 1, amount);
        sqlite3_bind_int(stmt, 2, client.id);
        sqlite3_step(stmt);
        sqlite3_finalize(stmt);
    }

    sqlite3_exec(db, "COMMIT;", nullptr, nullptr, nullptr);

    if (rc != SQLITE_DONE) cerr << "Add payment error: " << sqlite3_errmsg(db) << endl;

    // Cache
    Payment p{amount, date};
    client.payments.push_back(p);
}

// Inserts to DB + updates cache
void addAttendance(int clientId, const string& date, const string& status, const string& notes) {
    sqlite3_stmt* stmt;
    const char* sql = "INSERT INTO attendance (client_id, date, status, notes) VALUES (?, ?, ?, ?);";
    int rc = sqlite3_prepare_v2(db, sql, -1, &stmt, nullptr);
    if (rc == SQLITE_OK) {
        sqlite3_bind_int(stmt, 1, clientId);
        sqlite3_bind_text(stmt, 2, date.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 3, status.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 4, notes.c_str(), -1, SQLITE_TRANSIENT);
        rc = sqlite3_step(stmt);
        sqlite3_finalize(stmt);
    }
    if (rc != SQLITE_DONE) {
        cerr << "Add attendance error: " << sqlite3_errmsg(db) << endl;
        return;
    }

    // Cache
    for (auto& c : clients) {
        if (c.id == clientId) {
            Attendance a;
            a.id = static_cast<int>(c.attendance.size() + 1);
            a.date = date;
            a.status = status;
            a.notes = notes;
            c.attendance.push_back(a);
            break;
        }
    }
}

vector<Attendance> loadAttendanceForClient(int clientId) {
    vector<Attendance> att;
    sqlite3_stmt* stmt;
    const char* sql = "SELECT id, date, status, notes FROM attendance WHERE client_id = ? ORDER BY date DESC;";
    if (sqlite3_prepare_v2(db, sql, -1, &stmt, nullptr) == SQLITE_OK) {
        sqlite3_bind_int(stmt, 1, clientId);
        while (sqlite3_step(stmt) == SQLITE_ROW) {
            Attendance a;
            a.id = sqlite3_column_int(stmt, 0);
            a.date = reinterpret_cast<const char*>(sqlite3_column_text(stmt, 1));
            a.status = reinterpret_cast<const char*>(sqlite3_column_text(stmt, 2));
            a.notes = reinterpret_cast<const char*>(sqlite3_column_text(stmt, 3));
            att.push_back(a);
        }
        sqlite3_finalize(stmt);
    }
    return att;
}

vector<Payment> loadPaymentsForClient(int clientId) {  // FIXED: Renamed + ORDER
    vector<Payment> payments;
    sqlite3_stmt* stmt;
    const char* sql = "SELECT amount, date FROM payments WHERE client_id = ? ORDER BY date DESC;";
    if (sqlite3_prepare_v2(db, sql, -1, &stmt, nullptr) == SQLITE_OK) {
        sqlite3_bind_int(stmt, 1, clientId);
        while (sqlite3_step(stmt) == SQLITE_ROW) {
            Payment p;
            p.amount = sqlite3_column_double(stmt, 0);
            p.date = reinterpret_cast<const char*>(sqlite3_column_text(stmt, 1));
            payments.push_back(p);
        }
        sqlite3_finalize(stmt);
    }
    return payments;
}

vector<Client> loadClients() {
    clients.clear();  // FIXED: Reset global
    sqlite3_stmt* stmt;
    const char* sql = "SELECT id, name, address, balance FROM clients ORDER BY id;";
    if (sqlite3_prepare_v2(db, sql, -1, &stmt, nullptr) == SQLITE_OK) {
        while (sqlite3_step(stmt) == SQLITE_ROW) {
            Client c;
            c.id = sqlite3_column_int(stmt, 0);
            c.name = reinterpret_cast<const char*>(sqlite3_column_text(stmt, 1));
            c.address = reinterpret_cast<const char*>(sqlite3_column_text(stmt, 2));
            c.balance = sqlite3_column_double(stmt, 3);
            c.attendance = loadAttendanceForClient(c.id);  // FIXED: Added
            c.payments = loadPaymentsForClient(c.id);  // FIXED: Renamed call
            clients.push_back(c);  // FIXED: To global
            nextId = max(nextId, c.id + 1);
        }
        sqlite3_finalize(stmt);
    }
    cout << "Loaded " << clients.size() << " clients from DB" << endl;
    return clients;  // Returns global ref
}

vector<Client>& getClients() {
    return clients;
}

int getNextId() {
    return nextId;
}

string getCurrentDate() {  // ADDED: Helper
    time_t now = time(0);
    tm* ltm = localtime(&now);
    char dateStr[11];
    strftime(dateStr, 11, "%Y-%m-%d", ltm);
    return string(dateStr);
}
