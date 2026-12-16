-- ============================================================================
-- Hotel Management System — SQL Queries
-- Muhammad Waseem · Portfolio Project (MySQL)
-- ----------------------------------------------------------------------------
-- This file documents the database design behind my Hotel Management System
-- project and shows the kind of questions the database can answer:
-- joins, GROUP BY aggregation, occupancy, top guests and subqueries.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. SCHEMA HIGHLIGHTS
-- ----------------------------------------------------------------------------
-- Core tables and how they relate:
--
--   room_types  (room_type_id PK, type_name, base_price, capacity)
--   rooms       (room_id PK, room_number UNIQUE, room_type_id FK, floor, status)
--   guests      (guest_id PK, full_name, email UNIQUE, phone, cnic, city)
--   staff       (staff_id PK, full_name, role, shift, phone)
--   bookings    (booking_id PK, guest_id FK, room_id FK,
--                check_in DATE, check_out DATE, status, created_by FK -> staff)
--   services    (service_id PK, service_name, price)
--   booking_services (booking_id FK, service_id FK, quantity,
--                     PRIMARY KEY (booking_id, service_id))
--   bills       (bill_id PK, booking_id FK UNIQUE, room_charges,
--                service_charges, discount, total_amount, payment_status)
--
-- Design notes:
--   * Every table has a surrogate primary key; emails and room numbers are
--     UNIQUE so duplicates cannot be inserted by mistake.
--   * Foreign keys keep bookings tied to real guests/rooms and bills tied to
--     real bookings (referential integrity).
--   * booking_services is a junction table for the many-to-many relation
--     between bookings and services (normalized, no repeating groups).

CREATE DATABASE IF NOT EXISTS hotel_management;
USE hotel_management;

CREATE TABLE IF NOT EXISTS room_types (
    room_type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name    VARCHAR(50)  NOT NULL UNIQUE,
    base_price   DECIMAL(10,2) NOT NULL,
    capacity     INT NOT NULL
);

CREATE TABLE IF NOT EXISTS rooms (
    room_id      INT AUTO_INCREMENT PRIMARY KEY,
    room_number  VARCHAR(10) NOT NULL UNIQUE,
    room_type_id INT NOT NULL,
    floor        INT NOT NULL,
    status       ENUM('available','occupied','maintenance') DEFAULT 'available',
    FOREIGN KEY (room_type_id) REFERENCES room_types(room_type_id)
);

CREATE TABLE IF NOT EXISTS guests (
    guest_id  INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email     VARCHAR(150) NOT NULL UNIQUE,
    phone     VARCHAR(20),
    city      VARCHAR(80)
);

CREATE TABLE IF NOT EXISTS staff (
    staff_id  INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    role      ENUM('manager','receptionist','housekeeping','chef') NOT NULL,
    shift     ENUM('morning','evening','night') NOT NULL,
    phone     VARCHAR(20)
);

CREATE TABLE IF NOT EXISTS bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    guest_id   INT NOT NULL,
    room_id    INT NOT NULL,
    check_in   DATE NOT NULL,
    check_out  DATE NOT NULL,
    status     ENUM('confirmed','checked_in','checked_out','cancelled')
               DEFAULT 'confirmed',
    created_by INT,
    FOREIGN KEY (guest_id)   REFERENCES guests(guest_id),
    FOREIGN KEY (room_id)    REFERENCES rooms(room_id),
    FOREIGN KEY (created_by) REFERENCES staff(staff_id),
    CHECK (check_out > check_in)
);

CREATE TABLE IF NOT EXISTS services (
    service_id   INT AUTO_INCREMENT PRIMARY KEY,
    service_name VARCHAR(80) NOT NULL UNIQUE,
    price        DECIMAL(10,2) NOT NULL
);

CREATE TABLE IF NOT EXISTS booking_services (
    booking_id INT NOT NULL,
    service_id INT NOT NULL,
    quantity   INT NOT NULL DEFAULT 1,
    PRIMARY KEY (booking_id, service_id),
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id),
    FOREIGN KEY (service_id) REFERENCES services(service_id)
);

CREATE TABLE IF NOT EXISTS bills (
    bill_id         INT AUTO_INCREMENT PRIMARY KEY,
    booking_id      INT NOT NULL UNIQUE,
    room_charges    DECIMAL(12,2) NOT NULL,
    service_charges DECIMAL(12,2) NOT NULL DEFAULT 0,
    discount        DECIMAL(12,2) NOT NULL DEFAULT 0,
    total_amount    DECIMAL(12,2) NOT NULL,
    payment_status  ENUM('paid','pending','partial') DEFAULT 'pending',
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);

-- ----------------------------------------------------------------------------
-- 2. USEFUL QUERIES
-- ----------------------------------------------------------------------------

-- Q1. Today's arrivals: who is checking in, into which room?
SELECT b.booking_id, g.full_name AS guest, r.room_number,
       rt.type_name, b.check_in, b.check_out
FROM bookings b
JOIN guests g     ON g.guest_id = b.guest_id
JOIN rooms r      ON r.room_id = b.room_id
JOIN room_types rt ON rt.room_type_id = r.room_type_id
WHERE b.check_in = CURDATE()
  AND b.status IN ('confirmed', 'checked_in')
ORDER BY r.room_number;

-- Q2. Revenue by room type (GROUP BY + JOIN + aggregation)
SELECT rt.type_name,
       COUNT(b.booking_id)          AS total_bookings,
       SUM(bill.total_amount)       AS total_revenue,
       ROUND(AVG(bill.total_amount), 0) AS avg_bill
FROM room_types rt
JOIN rooms r    ON r.room_type_id = rt.room_type_id
JOIN bookings b ON b.room_id = r.room_id
JOIN bills bill ON bill.booking_id = b.booking_id
WHERE bill.payment_status = 'paid'
GROUP BY rt.type_name
ORDER BY total_revenue DESC;

-- Q3. Monthly revenue trend
SELECT DATE_FORMAT(b.check_in, '%Y-%m') AS month,
       COUNT(*)                          AS bookings,
       SUM(bill.total_amount)            AS revenue
FROM bookings b
JOIN bills bill ON bill.booking_id = b.booking_id
WHERE b.status <> 'cancelled'
GROUP BY month
ORDER BY month;

-- Q4. Occupancy right now: occupied rooms vs total rooms
SELECT
    (SELECT COUNT(*) FROM rooms WHERE status = 'occupied') AS occupied_rooms,
    (SELECT COUNT(*) FROM rooms)                           AS total_rooms,
    ROUND(
        (SELECT COUNT(*) FROM rooms WHERE status = 'occupied')
        / (SELECT COUNT(*) FROM rooms) * 100, 1
    ) AS occupancy_percent;

-- Q5. Top 5 guests by total spending (loyalty / repeat-guest insight)
SELECT g.full_name, g.city,
       COUNT(b.booking_id)     AS stays,
       SUM(bill.total_amount)  AS total_spent
FROM guests g
JOIN bookings b ON b.guest_id = g.guest_id
JOIN bills bill ON bill.booking_id = b.booking_id
WHERE bill.payment_status = 'paid'
GROUP BY g.guest_id, g.full_name, g.city
ORDER BY total_spent DESC
LIMIT 5;

-- Q6. Most-used extra services
SELECT s.service_name,
       SUM(bs.quantity)               AS times_ordered,
       SUM(bs.quantity * s.price)     AS service_revenue
FROM services s
JOIN booking_services bs ON bs.service_id = s.service_id
GROUP BY s.service_name
ORDER BY service_revenue DESC;

-- Q7. Rooms available for a date range (subquery / NOT EXISTS)
--     Change the two dates to search another period.
SELECT r.room_number, rt.type_name, rt.base_price
FROM rooms r
JOIN room_types rt ON rt.room_type_id = r.room_type_id
WHERE r.status <> 'maintenance'
  AND NOT EXISTS (
        SELECT 1
        FROM bookings b
        WHERE b.room_id = r.room_id
          AND b.status IN ('confirmed', 'checked_in')
          AND b.check_in  < '2026-01-15'   -- requested check-out
          AND b.check_out > '2026-01-10'   -- requested check-in
  )
ORDER BY rt.base_price;

-- Q8. Guests who spent more than the average guest (subquery in HAVING)
SELECT g.full_name, SUM(bill.total_amount) AS total_spent
FROM guests g
JOIN bookings b ON b.guest_id = g.guest_id
JOIN bills bill ON bill.booking_id = b.booking_id
GROUP BY g.guest_id, g.full_name
HAVING total_spent > (
    SELECT AVG(guest_total)
    FROM (
        SELECT SUM(b2.total_amount) AS guest_total
        FROM bills b2
        JOIN bookings bk ON bk.booking_id = b2.booking_id
        GROUP BY bk.guest_id
    ) AS totals
)
ORDER BY total_spent DESC;

-- Q9. Pending payments that reception should follow up
SELECT bill.bill_id, g.full_name AS guest, r.room_number,
       bill.total_amount, bill.payment_status
FROM bills bill
JOIN bookings b ON b.booking_id = bill.booking_id
JOIN guests g   ON g.guest_id = b.guest_id
JOIN rooms r    ON r.room_id = b.room_id
WHERE bill.payment_status IN ('pending', 'partial')
ORDER BY bill.total_amount DESC;

-- Q10. Staff shift roster count
SELECT shift, role, COUNT(*) AS staff_count
FROM staff
GROUP BY shift, role
ORDER BY shift, role;

-- ============================================================================
-- End of file — Muhammad Waseem, BS Mathematics (BZU Multan)
-- Portfolio: https://muhammad-waseem-psi.vercel.app/
-- ============================================================================
