import java.io.*;
import java.util.ArrayList;
import java.util.Scanner;

class Room implements Serializable {
    String roomNumber;
    String type; // Standard, Deluxe, Suite
    boolean isBooked;

    Room(String roomNumber, String type) {
        this.roomNumber = roomNumber;
        this.type = type;
        this.isBooked = false;
    }

    @Override
    public String toString() {
        return roomNumber + " (" + type + ") " + (isBooked ? "[Booked]" : "[Available]");
    }
}

class Reservation implements Serializable {
    String guestName;
    String roomNumber;

    Reservation(String guestName, String roomNumber) {
        this.guestName = guestName;
        this.roomNumber = roomNumber;
    }

    @Override
    public String toString() {
        return "Guest: " + guestName + ", Room: " + roomNumber;
    }
}

public class HotelReservationSystem {
    private static ArrayList<Room> rooms = new ArrayList<>();
    private static ArrayList<Reservation> reservations = new ArrayList<>();
    private static final String ROOM_FILE = "rooms.dat";
    private static final String RESERVATION_FILE = "reservations.dat";
    private static Scanner sc = new Scanner(System.in);

    public static void main(String[] args) {
        loadData();

        System.out.println("✅ Welcome to Hotel Reservation System");

        while (true) {
            System.out.println("\n1. View Available Rooms");
            System.out.println("2. Book Room");
            System.out.println("3. Cancel Reservation");
            System.out.println("4. View All Reservations");
            System.out.println("5. Exit");
            System.out.print("Choose an option: ");
            int choice = sc.nextInt();
            sc.nextLine(); // consume newline

            switch (choice) {
                case 1 -> viewAvailableRooms();
                case 2 -> bookRoom();
                case 3 -> cancelReservation();
                case 4 -> viewReservations();
                case 5 -> {
                    saveData();
                    System.out.println("👋 Exiting System. Goodbye!");
                    System.exit(0);
                }
                default -> System.out.println("❌ Invalid option, try again.");
            }
        }
    }

    private static void loadData() {
        // Load rooms
        try (ObjectInputStream ois = new ObjectInputStream(new FileInputStream(ROOM_FILE))) {
            rooms = (ArrayList<Room>) ois.readObject();
        } catch (Exception e) {
            // If file not found, initialize default rooms
            rooms.add(new Room("101", "Standard"));
            rooms.add(new Room("102", "Standard"));
            rooms.add(new Room("201", "Deluxe"));
            rooms.add(new Room("202", "Deluxe"));
            rooms.add(new Room("301", "Suite"));
        }

        // Load reservations
        try (ObjectInputStream ois = new ObjectInputStream(new FileInputStream(RESERVATION_FILE))) {
            reservations = (ArrayList<Reservation>) ois.readObject();
        } catch (Exception e) {
            // No reservations yet
            reservations = new ArrayList<>();
        }
    }

    private static void saveData() {
        try (ObjectOutputStream oos = new ObjectOutputStream(new FileOutputStream(ROOM_FILE))) {
            oos.writeObject(rooms);
        } catch (Exception e) {
            e.printStackTrace();
        }

        try (ObjectOutputStream oos = new ObjectOutputStream(new FileOutputStream(RESERVATION_FILE))) {
            oos.writeObject(reservations);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private static void viewAvailableRooms() {
        System.out.println("\n📋 Available Rooms:");
        for (Room room : rooms) {
            if (!room.isBooked) {
                System.out.println(room);
            }
        }
    }

    private static void bookRoom() {
        System.out.print("Enter your name: ");
        String name = sc.nextLine();

        System.out.println("Available Rooms:");
        for (Room room : rooms) {
            if (!room.isBooked) {
                System.out.println(room);
            }
        }

        System.out.print("Enter room number to book: ");
        String roomNumber = sc.nextLine();

        Room roomToBook = null;
        for (Room room : rooms) {
            if (room.roomNumber.equals(roomNumber) && !room.isBooked) {
                roomToBook = room;
                break;
            }
        }

        if (roomToBook == null) {
            System.out.println("❌ Invalid room number or room already booked.");
            return;
        }

        // Simulate payment
        System.out.print("Enter payment amount to confirm booking: ");
        double payment = sc.nextDouble();
        sc.nextLine(); // consume newline
        System.out.println("✅ Payment of $" + payment + " received. Booking confirmed!");

        roomToBook.isBooked = true;
        reservations.add(new Reservation(name, roomNumber));
        saveData();
    }

    private static void cancelReservation() {
        System.out.print("Enter your name for cancellation: ");
        String name = sc.nextLine();

        Reservation resToCancel = null;
        for (Reservation res : reservations) {
            if (res.guestName.equalsIgnoreCase(name)) {
                resToCancel = res;
                break;
            }
        }

        if (resToCancel == null) {
            System.out.println("❌ Reservation not found.");
            return;
        }

        // Free the room
        for (Room room : rooms) {
            if (room.roomNumber.equals(resToCancel.roomNumber)) {
                room.isBooked = false;
                break;
            }
        }

        reservations.remove(resToCancel);
        saveData();
        System.out.println("✅ Reservation cancelled successfully.");
    }

    private static void viewReservations() {
        System.out.println("\n📋 All Reservations:");
        if (reservations.isEmpty()) {
            System.out.println("No reservations found.");
            return;
        }
        for (Reservation res : reservations) {
            System.out.println(res);
        }
    }
}
