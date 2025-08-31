import java.util.ArrayList;
import java.util.Scanner;

public class StudentTracker {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        ArrayList<String> studentNames = new ArrayList<>();
        ArrayList<Double> studentGrades = new ArrayList<>();

        System.out.println("✅ Welcome to Student Grade Tracker");

        while (true) {
            System.out.println("\n1. Add Student Grade");
            System.out.println("2. Show Summary Report");
            System.out.println("3. Exit");
            System.out.print("Choose an option: ");
            int choice = sc.nextInt();
            sc.nextLine(); // consume newline

            if (choice == 1) {
                // Input student name and grade
                System.out.print("Enter student name: ");
                String name = sc.nextLine();
                System.out.print("Enter student grade (0-100): ");
                double grade = sc.nextDouble();
                sc.nextLine(); // consume newline

                studentNames.add(name);
                studentGrades.add(grade);
                System.out.println("✅ Student added successfully!");
            }
            else if (choice == 2) {
                if (studentNames.isEmpty()) {
                    System.out.println("⚠️ No students added yet.");
                    continue;
                }

                double sum = 0;
                double highest = studentGrades.get(0);
                double lowest = studentGrades.get(0);

                System.out.println("\n📋 Student Grades Summary:");
                System.out.println("----------------------------");
                for (int i = 0; i < studentNames.size(); i++) {
                    String name = studentNames.get(i);
                    double grade = studentGrades.get(i);
                    System.out.println(name + ": " + grade);

                    sum += grade;
                    if (grade > highest) highest = grade;
                    if (grade < lowest) lowest = grade;
                }

                double average = sum / studentGrades.size();
                System.out.println("----------------------------");
                System.out.println("Average Grade: " + average);
                System.out.println("Highest Grade: " + highest);
                System.out.println("Lowest Grade: " + lowest);
            }
            else if (choice == 3) {
                System.out.println("👋 Exiting Student Grade Tracker. Goodbye!");
                break;
            }
            else {
                System.out.println("❌ Invalid option. Try again.");
            }
        }

        sc.close();
    }
}
