-- Users
CREATE TABLE users (
  user_id CHAR(36) NOT NULL PRIMARY KEY,
  email VARCHAR(255) NOT NULL UNIQUE,
  phone VARCHAR(32) UNIQUE,
  password_hash TEXT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  mfa_enabled BOOLEAN DEFAULT FALSE,
  device_fingerprint TEXT
);

-- Routes
CREATE TABLE routes (
  route_id CHAR(36) PRIMARY KEY,
  code VARCHAR(50) UNIQUE,
  origin VARCHAR(100),
  destination VARCHAR(100),
  distance_km DECIMAL(10,2)
);

-- Trips
CREATE TABLE trips (
  trip_id CHAR(36) PRIMARY KEY,
  route_id CHAR(36),
  bus_id CHAR(36),
  departure_time TIMESTAMP,
  arrival_time TIMESTAMP,
  seat_map_version INT,
  base_fare_cents INT,
  status ENUM('scheduled','boarding','departed','cancelled'),
  FOREIGN KEY (route_id) REFERENCES routes(route_id)
);

-- Seats
CREATE TABLE seats (
  seat_id CHAR(36) PRIMARY KEY,
  trip_id CHAR(36),
  seat_no VARCHAR(10),
  class VARCHAR(50),
  UNIQUE(trip_id, seat_no),
  FOREIGN KEY (trip_id) REFERENCES trips(trip_id)
);

-- Insert sample data
INSERT INTO users (user_id, email, phone, password_hash) VALUES
  ('11111111-1111-1111-1111-111111111111','alice@example.com','03001234567','hash1'),
  ('22222222-2222-2222-2222-222222222222','bob@example.com','03007654321','hash2');

INSERT INTO routes (route_id, code, origin, destination, distance_km) VALUES
  ('33333333-3333-3333-3333-333333333333','R001','Lahore','Islamabad',380.50);

INSERT INTO trips (trip_id, route_id, bus_id, departure_time, arrival_time, seat_map_version, base_fare_cents, status) VALUES
  ('44444444-4444-4444-4444-444444444444','33333333-3333-3333-3333-333333333333',
   '55555555-5555-5555-5555-555555555555',
   '2025-09-01 08:00:00','2025-09-01 14:00:00',1,150000,'scheduled');

INSERT INTO seats (seat_id, trip_id, seat_no, class) VALUES
  ('66666666-6666-6666-6666-666666666666','44444444-4444-4444-4444-444444444444','A1','Economy'),
  ('77777777-7777-7777-7777-777777777777','44444444-4444-4444-4444-444444444444','A2','Economy');

-- Query to show output
SELECT u.email AS passenger, r.origin, r.destination, t.departure_time, s.seat_no
FROM users u
JOIN trips t ON t.trip_id = '44444444-4444-4444-4444-444444444444'
JOIN routes r ON t.route_id = r.route_id
JOIN seats s ON t.trip_id = s.trip_id
LIMIT 5;
