#include <iostream>
#include <iomanip>
#include <string>
#include <cctype>
using namespace std;

// Function to convert letter grade to grade points
double gradeToPoint(const string &grade) {
    if (grade == "A" || grade == "a") return 4.0;
    if (grade == "A-") return 3.7;
    if (grade == "B+") return 3.3;
    if (grade == "B" || grade == "b") return 3.0;
    if (grade == "B-") return 2.7;
    if (grade == "C+") return 2.3;
    if (grade == "C" || grade == "c") return 2.0;
    if (grade == "C-") return 1.7;
    if (grade == "D" || grade == "d") return 1.0;
    if (grade == "F" || grade == "f") return 0.0;

    // If numeric GPA entered directly (simple parse)
    bool isNumeric = true;
    for (char ch : grade) {
        if (!isdigit(ch) && ch != '.') {
            isNumeric = false;
            break;
        }
    }
    if (isNumeric) return stod(grade);

    return 0.0; // Invalid input defaults to 0
}

int main() {
    int numCourses;
    double totalCredits = 0.0, totalGradePoints = 0.0;

    cout << "Enter number of courses: ";
    cin >> numCourses;

    cout << fixed << setprecision(2);

    for (int i = 1; i <= numCourses; i++) {
        string grade;
        double creditHours;

        cout << "\nCourse " << i << " grade (A, B+, C, or numeric): ";
        cin >> grade;
        cout << "Course " << i << " credit hours: ";
        cin >> creditHours;

        double gradePoint = gradeToPoint(grade);
        double coursePoints = gradePoint * creditHours;

        totalCredits += creditHours;
        totalGradePoints += coursePoints;

        cout << "→ Grade Points for this course: " << coursePoints << endl;
    }

    if (totalCredits > 0) {
        double semesterGPA = totalGradePoints / totalCredits;
        cout << "\n==============================\n";
        cout << "Total Credits: " << totalCredits << endl;
        cout << "Total Grade Points: " << totalGradePoints << endl;
        cout << "Semester GPA: " << semesterGPA << endl;
        cout << "CGPA (same as Semester GPA if first semester): " << semesterGPA << endl;
        cout << "==============================\n";
    } else {
        cout << "No credits entered. Cannot calculate GPA.\n";
    }

    return 0;
}
