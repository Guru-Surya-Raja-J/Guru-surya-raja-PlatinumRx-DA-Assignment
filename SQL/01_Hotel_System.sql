-- =============================================
-- 1. SCHEMA SETUP & DATA INSERTION
-- =============================================

CREATE TABLE users (
    user_id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100),
    phone_number VARCHAR(15),
    mail_id VARCHAR(100),
    billing_address TEXT
);

CREATE TABLE bookings (
    booking_id VARCHAR(50) PRIMARY KEY,
    booking_date DATETIME,
    room_no VARCHAR(50),
    user_id VARCHAR(50),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE items (
    item_id VARCHAR(50) PRIMARY KEY,
    item_name VARCHAR(100),
    item_rate DECIMAL(10, 2)
);

CREATE TABLE booking_commercials (
    id VARCHAR(50) PRIMARY KEY,
    booking_id VARCHAR(50),
    bill_id VARCHAR(50),
    bill_date DATETIME,
    item_id VARCHAR(50),
    item_quantity DECIMAL(10, 2),
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id),
    FOREIGN KEY (item_id) REFERENCES items(item_id)
);

-- Insert Sample Data [cite: 9, 11, 13, 15]
INSERT INTO users VALUES ('21wrcxuy-67erfn', 'John Doe', '97XXXXXXXX', 'john.doe@example.com', 'XX, Street Y, ABC City');
INSERT INTO bookings VALUES ('bk-09f3e-95hj', '2021-09-23 07:36:48', 'rm-bhf9-aerjn', '21wrcxuy-67erfn');
INSERT INTO items VALUES ('itm-a9e8-q8fu', 'Tawa Paratha', 18), ('itm-a07vh-aer8', 'Mix Veg', 89);
INSERT INTO booking_commercials VALUES 
('q34r-3q408-q34u', 'bk-09f3e-95hj', 'bl-0a87y-q340', '2021-09-23 12:03:22', 'itm-a9e8-q8fu', 3),
('q304-ahf32-02u4', 'bk-09f3e-95hj', 'bl-0a87y-q340', '2021-09-23 12:03:22', 'itm-a07vh-aer8', 1);

-- =============================================
-- 2. SOLUTIONS FOR PART A
-- =============================================

-- Q1: For every user, get user_id and last booked room_no [cite: 3]
SELECT user_id, room_no
FROM bookings
WHERE (user_id, booking_date) IN (
    SELECT user_id, MAX(booking_date)
    FROM bookings
    GROUP BY user_id
);

-- Q2: Booking_id and total billing for November 2021 [cite: 4]
SELECT bc.booking_id, SUM(bc.item_quantity * i.item_rate) AS total_billing
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE bc.bill_date BETWEEN '2021-11-01' AND '2021-11-30'
GROUP BY bc.booking_id;

-- Q3: Bill_id and amount for October 2021 with amount > 1000 [cite: 5]
SELECT bill_id, SUM(item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE bc.bill_date BETWEEN '2021-10-01' AND '2021-10-31'
GROUP BY bill_id
HAVING bill_amount > 1000;

-- Q4: Most and least ordered item of each month in 2021 [cite: 6]
WITH MonthlyOrders AS (
    SELECT 
        strftime('%m', bill_date) as month,
        item_id,
        SUM(item_quantity) as total_qty
    FROM booking_commercials
    WHERE strftime('%Y', bill_date) = '2021'
    GROUP BY 1, 2
)
SELECT month,
       MAX(total_qty) as most_ordered_qty,
       MIN(total_qty) as least_ordered_qty
FROM MonthlyOrders
GROUP BY month;

-- Q5: Customers with the second highest bill value of each month in 2021 [cite: 7]
WITH MonthlyBills AS (
    SELECT 
        b.user_id,
        strftime('%m', bc.bill_date) as month,
        SUM(bc.item_quantity * i.item_rate) as total_bill,
        DENSE_RANK() OVER(PARTITION BY strftime('%m', bc.bill_date) ORDER BY SUM(bc.item_quantity * i.item_rate) DESC) as rnk
    FROM booking_commercials bc
    JOIN bookings b ON bc.booking_id = b.booking_id
    JOIN items i ON bc.item_id = i.item_id
    WHERE strftime('%Y', bc.bill_date) = '2021'
    GROUP BY 1, 2
)
SELECT user_id, month, total_bill
FROM MonthlyBills
WHERE rnk = 2;