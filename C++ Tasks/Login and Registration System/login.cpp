#include <iostream>
#include <fstream>
#include <string>
#include <iomanip>
using namespace std;

// Function to check if username already exists
bool usernameExists(const string &username) {
    ifstream file("users.txt");
    string storedUser, storedPass;
    while (file >> storedUser >> storedPass) {
        if (storedUser == username) {
            return true;
        }
    }
    return false;
}

// Function to register a new user
void registerUser() {
    string username, password;

    cout << "\n=== Registration ===\n";
    cout << "Enter username: ";
    cin >> username;

    if (usernameExists(username)) {
        cout << "Error: Username already exists! Please choose another.\n";
        return;
    }

    cout << "Enter password: ";
    cin >> password;

    // Save credentials to file
    ofstream file("users.txt", ios::app);
    file << username << " " << password << "\n";
    file.close();

    cout << "Registration successful! You can now login.\n";
}

// Function to login
void loginUser() {
    string username, password;

    cout << "\n=== Login ===\n";
    cout << "Enter username: ";
    cin >> username;
    cout << "Enter password: ";
    cin >> password;

    ifstream file("users.txt");
    string storedUser, storedPass;
    bool loginSuccess = false;

    while (file >> storedUser >> storedPass) {
        if (storedUser == username && storedPass == password) {
            loginSuccess = true;
            break;
        }
    }

    if (loginSuccess) {
        cout << "Login successful! Welcome, " << username << "!\n";
    } else {
        cout << "Error: Invalid username or password.\n";
    }
}

int main() {
    int choice;
    do {
        cout << "\n========================\n";
        cout << "1. Register\n";
        cout << "2. Login\n";
        cout << "3. Exit\n";
        cout << "Choose an option: ";
        cin >> choice;

        switch (choice) {
            case 1: registerUser(); break;
            case 2: loginUser(); break;
            case 3: cout << "Exiting program.\n"; break;
            default: cout << "Invalid option. Try again.\n";
        }
    } while (choice != 3);

    return 0;
}
