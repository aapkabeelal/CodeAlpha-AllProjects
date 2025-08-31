package com.example.app;

import org.junit.Test;
import static org.junit.Assert.*;

public class AppTest {
    @Test
    public void testMessage() {
        String message = "Hello Test!";
        assertEquals("Hello Test!", message);
    }
}
