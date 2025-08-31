import javax.swing.*;
import java.awt.*;
import java.util.HashMap;

public class AIChatbotGUI {
    private JFrame frame;
    private JTextArea chatArea;
    private JTextField inputField;
    private JButton sendButton;
    private HashMap<String, String> botResponses;

    public AIChatbotGUI() {
        // Initialize chatbot responses
        botResponses = new HashMap<>();
        botResponses.put("hello", "Hi there! How can I help you?");
        botResponses.put("hi", "Hello! How can I assist you today?");
        botResponses.put("how are you", "I'm an AI bot, but I'm doing great! How about you?");
        botResponses.put("bye", "Goodbye! Have a nice day!");
        botResponses.put("help", "Sure! You can ask me about our services, timings, or FAQs.");

        // Create GUI
        frame = new JFrame("AI Chatbot");
        frame.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        frame.setSize(500, 500);
        frame.setLayout(new BorderLayout());

        chatArea = new JTextArea();
        chatArea.setEditable(false);
        chatArea.setLineWrap(true);
        chatArea.setWrapStyleWord(true);
        JScrollPane scrollPane = new JScrollPane(chatArea);

        inputField = new JTextField();
        sendButton = new JButton("Send");

        JPanel panel = new JPanel(new BorderLayout());
        panel.add(inputField, BorderLayout.CENTER);
        panel.add(sendButton, BorderLayout.EAST);

        frame.add(scrollPane, BorderLayout.CENTER);
        frame.add(panel, BorderLayout.SOUTH);
        frame.setVisible(true);

        // Add action listener for sending messages
        sendButton.addActionListener(e -> sendMessage());
        inputField.addActionListener(e -> sendMessage());
    }

    private void sendMessage() {
        String userMessage = inputField.getText().trim();
        if (userMessage.isEmpty()) return;

        chatArea.append("You: " + userMessage + "\n");
        inputField.setText("");

        // Generate bot response
        String response = getBotResponse(userMessage.toLowerCase());
        chatArea.append("Bot: " + response + "\n");
    }

    private String getBotResponse(String message) {
        for (String key : botResponses.keySet()) {
            if (message.contains(key)) {
                return botResponses.get(key);
            }
        }
        return "I'm sorry, I don't understand. Can you ask something else?";
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(AIChatbotGUI::new);
    }
}
