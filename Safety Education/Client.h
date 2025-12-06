//
//  client.h
//  Safety Education
//
//  Created by Dominick Mason on 10/4/25.
//

// Client.h
// C++ header for data structures and client management

#ifndef CLIENT_H
#define CLIENT_H

#include "sqlite3.h"
#include <vector>
#include <string>
#include <sstream>

using  std::string;



extern sqlite3* db;

struct Payment {
    double amount;
    std::string date;
};
struct Attendance {
    int id;
    std::string date;
    std::string status;
    std::string notes;
};

struct Client {
    int id;
    std::string name;
    std::string address;
    std::string programType;
    double balance;
    std::vector<Attendance> attendance;
    std::vector<Payment> payments;
  
    
};


extern std::vector<Client> clients;
extern int nextId;

// Functions
void addClient(const std::string& name, const std::string& address, const std::string& programType, double initialBalance);
void addPayment(size_t index, double amount);
void addAttendance(int clientId, const std::string& date, const std::string& status, const std::string& notes = "");
std::vector<Attendance> loadAttendanceForClient (int clientIdPar);
std::vector<Payment> loadPaymentsForClients(int clientIdPar);
std::vector<Client> loadClients();
std::vector<Client>& getClients();

int getNextId();
std::string getCurrentDate();
bool initDatabase(const std::string& dbPathPar);

#endif
