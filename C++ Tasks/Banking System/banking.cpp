#include <iostream>
#include <vector>
#include <string>
#include <iomanip>
using namespace std;

class Transaction {
public:
    string type;
    double amount;
    string details;

    Transaction(string t, double a, string d)
        : type(t), amount(a), details(d) {}
};

class Account {
private:
    int accountNumber;
    double balance;
    vector<Transaction> transactions;

public:
    Account(int accNum, double initialBalance = 0.0)
        : accountNumber(accNum), balance(initialBalance) {}

    int getAccountNumber() const { return accountNumber; }
    double getBalance() const { return balance; }

    void deposit(double amount) {
        balance += amount;
        transactions.push_back(Transaction("Deposit", amount, "Cash deposit"));
        cout << "Deposit successful. New Balance: " << balance << endl;
    }

    bool withdraw(double amount) {
        if (amount > balance) {
            cout << "Insufficient funds.\n";
            return false;
        }
        balance -= amount;
        transactions.push_back(Transaction("Withdrawal", amount, "Cash withdrawal"));
        cout << "Withdrawal successful. New Balance: " << balance << endl;
        return true;
    }

    bool transfer(Account &toAccount, double amount) {
        if (withdraw(amount)) {
            toAccount.deposit(amount);
            transactions.push_back(Transaction("Transfer Out", amount, "To account " + to_string(toAccount.getAccountNumber())));
            toAccount.addTransaction("Transfer In", amount, "From account " + to_string(accountNumber));
            return true;
        }
        return false;
    }

    void addTransaction(string type, double amount, string details) {
        transactions.push_back(Transaction(type, amount, details));
    }

    void showTransactions() const {
        cout << "\nTransaction History for Account " << accountNumber << ":\n";
        for (const auto &t : transactions) {
            cout << setw(12) << t.type << " | Amount: " << setw(8) << t.amount
                 << " | " << t.details << endl;
        }
    }
};

class Customer {
private:
    string name;
    int customerID;
    vector<Account> accounts;

public:
    Customer(string n, int id) : name(n), customerID(id) {}

    string getName() const { return name; }
    int getCustomerID() const { return customerID; }

    void createAccount(int accountNumber, double initialDeposit = 0.0) {
        accounts.push_back(Account(accountNumber, initialDeposit));
        cout << "Account created successfully for " << name << ".\n";
    }

    Account* getAccount(int accountNumber) {
        for (auto &acc : accounts) {
            if (acc.getAccountNumber() == accountNumber)
                return &acc;
        }
        return nullptr;
    }

    void showAccounts() const {
        cout << "\nAccounts for " << name << ":\n";
        for (const auto &acc : accounts) {
            cout << "Account Number: " << acc.getAccountNumber()
                 << " | Balance: " << acc.getBalance() << endl;
        }
    }
};

int main() {
    vector<Customer> customers;
    int customerCounter = 1, accountCounter = 1001;

    int choice;
    do {
        cout << "\n===== Banking System Menu =====\n";
        cout << "1. Create Customer\n";
        cout << "2. Create Account\n";
        cout << "3. Deposit\n";
        cout << "4. Withdraw\n";
        cout << "5. Transfer Funds\n";
        cout << "6. View Transactions\n";
        cout << "7. Show Accounts\n";
        cout << "8. Exit\n";
        cout << "Choose: ";
        cin >> choice;

        if (choice == 1) {
            string name;
            cout << "Enter customer name: ";
            cin.ignore();
            getline(cin, name);
            customers.push_back(Customer(name, customerCounter++));
            cout << "Customer created successfully.\n";
        }
        else if (choice == 2) {
            int custID;
            double deposit;
            cout << "Enter Customer ID: ";
            cin >> custID;
            cout << "Initial deposit: ";
            cin >> deposit;

            bool found = false;
            for (auto &cust : customers) {
                if (cust.getCustomerID() == custID) {
                    cust.createAccount(accountCounter++, deposit);
                    found = true;
                    break;
                }
            }
            if (!found) cout << "Customer not found.\n";
        }
        else if (choice == 3) {
            int accNum;
            double amount;
            cout << "Enter Account Number: ";
            cin >> accNum;
            cout << "Enter Deposit Amount: ";
            cin >> amount;

            bool done = false;
            for (auto &cust : customers) {
                Account* acc = cust.getAccount(accNum);
                if (acc) { acc->deposit(amount); done = true; break; }
            }
            if (!done) cout << "Account not found.\n";
        }
        else if (choice == 4) {
            int accNum;
            double amount;
            cout << "Enter Account Number: ";
            cin >> accNum;
            cout << "Enter Withdrawal Amount: ";
            cin >> amount;

            bool done = false;
            for (auto &cust : customers) {
                Account* acc = cust.getAccount(accNum);
                if (acc) { acc->withdraw(amount); done = true; break; }
            }
            if (!done) cout << "Account not found.\n";
        }
        else if (choice == 5) {
            int fromAcc, toAcc;
            double amount;
            cout << "From Account Number: ";
            cin >> fromAcc;
            cout << "To Account Number: ";
            cin >> toAcc;
            cout << "Amount to transfer: ";
            cin >> amount;

            Account* sender = nullptr;
            Account* receiver = nullptr;

            for (auto &cust : customers) {
                if (!sender) sender = cust.getAccount(fromAcc);
                if (!receiver) receiver = cust.getAccount(toAcc);
            }

            if (sender && receiver) {
                sender->transfer(*receiver, amount);
            } else {
                cout << "One or both accounts not found.\n";
            }
        }
        else if (choice == 6) {
            int accNum;
            cout << "Enter Account Number: ";
            cin >> accNum;
            bool found = false;
            for (auto &cust : customers) {
                Account* acc = cust.getAccount(accNum);
                if (acc) { acc->showTransactions(); found = true; break; }
            }
            if (!found) cout << "Account not found.\n";
        }
        else if (choice == 7) {
            int custID;
            cout << "Enter Customer ID: ";
            cin >> custID;
            bool found = false;
            for (auto &cust : customers) {
                if (cust.getCustomerID() == custID) {
                    cust.showAccounts();
                    found = true;
                    break;
                }
            }
            if (!found) cout << "Customer not found.\n";
        }
    } while (choice != 8);

    return 0;
}
