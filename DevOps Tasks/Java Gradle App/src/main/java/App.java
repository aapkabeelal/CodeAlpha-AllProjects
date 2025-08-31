package com.example.app;

import org.apache.commons.lang3.StringUtils;

public class App {
    public static void main(String[] args) {
        String message = "Hello, Gradle + CI/CD!";
        System.out.println("Message: " + message);

        // Example usage of dependency (Apache Commons)
        System.out.println("Reversed: " + StringUtils.reverse(message));
    }
}
