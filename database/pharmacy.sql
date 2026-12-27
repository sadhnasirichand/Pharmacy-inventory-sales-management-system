
CREATE DATABASE IF NOT EXISTS pharmacy_inventory CHARACTER SET utf8mb4;
USE pharmacy_inventory;

-- 1. Companies that supply the medicines
CREATE TABLE IF NOT EXISTS Suppliers (
    supplier_id   INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(100) NOT NULL UNIQUE,
    phone         VARCHAR(20)  NOT NULL,
    city          VARCHAR(50)  NOT NULL
);

-- 2. Medicines in the pharmacy (each one has a supplier)
CREATE TABLE IF NOT EXISTS Medicines (
    medicine_id    INT AUTO_INCREMENT PRIMARY KEY,
    medicine_name  VARCHAR(100)  NOT NULL UNIQUE,
    category       VARCHAR(50)   NOT NULL,
    price          DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    stock_quantity INT           NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    supplier_id    INT           NOT NULL,
    FOREIGN KEY (supplier_id) REFERENCES Suppliers(supplier_id)
);

-- 3. Every sale (each one is for one medicine)
CREATE TABLE IF NOT EXISTS Sales (
    sale_id       INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id   INT           NOT NULL,
    quantity_sold INT           NOT NULL CHECK (quantity_sold > 0),
    total_amount  DECIMAL(10,2) NOT NULL,
    sale_date     TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (medicine_id) REFERENCES Medicines(medicine_id)
);

-- Sample suppliers (made-up companies and phone numbers)
INSERT INTO Suppliers (supplier_name, phone, city)
SELECT * FROM (
    SELECT 'HealthLine Distributors' AS n, '000-0000001' AS p, 'Karachi' AS c
    UNION ALL SELECT 'City Medical Supplies', '000-0000002', 'Lahore'
    UNION ALL SELECT 'Green Leaf Pharma', '000-0000003', 'Hyderabad'
) AS sample
WHERE NOT EXISTS (SELECT 1 FROM Suppliers);

-- Sample medicines
INSERT INTO Medicines (medicine_name, category, price, stock_quantity, supplier_id)
SELECT sample.n, sample.c, sample.p, sample.q, s.supplier_id
FROM (
    SELECT 1 AS i, 'Paracetamol' AS n, 'Pain Relief' AS c, 50.00 AS p, 100 AS q, 'HealthLine Distributors' AS sup
    UNION ALL SELECT 2, 'Vitamin C', 'Vitamins', 200.00, 47, 'Green Leaf Pharma'
    UNION ALL SELECT 3, 'Cough Syrup', 'Cough & Cold', 150.00, 30, 'City Medical Supplies'
    UNION ALL SELECT 4, 'Antacid', 'Digestive Health', 120.00, 5, 'HealthLine Distributors'
    UNION ALL SELECT 5, 'Multivitamin', 'Vitamins', 350.00, 20, 'Green Leaf Pharma'
) AS sample
INNER JOIN Suppliers s ON s.supplier_name = sample.sup
WHERE NOT EXISTS (SELECT 1 FROM Medicines)
ORDER BY sample.i;

-- Sample sales
INSERT INTO Sales (medicine_id, quantity_sold, total_amount)
SELECT m.medicine_id, sample.q, m.price * sample.q
FROM (
    SELECT 1 AS i, 'Vitamin C' AS n, 6 AS q
    UNION ALL SELECT 2, 'Paracetamol', 8
    UNION ALL SELECT 3, 'Cough Syrup', 6
    UNION ALL SELECT 4, 'Vitamin C', 4
    UNION ALL SELECT 5, 'Antacid', 3
    UNION ALL SELECT 6, 'Paracetamol', 4
    UNION ALL SELECT 7, 'Multivitamin', 2
) AS sample
INNER JOIN Medicines m ON m.medicine_name = sample.n
WHERE NOT EXISTS (SELECT 1 FROM Sales)
ORDER BY sample.i;

-- ===== REPORTS =====

-- These show the results of the reports. They do not change any data.

-- 1. Top-selling medicines (INNER JOIN + SUM + GROUP BY)
SELECT m.medicine_name,
       SUM(s.quantity_sold) AS total_sold,
       SUM(s.total_amount)  AS total_sales
FROM Sales s
INNER JOIN Medicines m ON s.medicine_id = m.medicine_id
GROUP BY m.medicine_id, m.medicine_name
ORDER BY total_sold DESC;

-- 2. Total sales of each category (the query behind the bar chart)
SELECT m.category, SUM(s.total_amount) AS total_sales
FROM Sales s
INNER JOIN Medicines m ON s.medicine_id = m.medicine_id
GROUP BY m.category
ORDER BY total_sales DESC;

-- 3. Stock level of every medicine, with its supplier
SELECT m.medicine_name, m.stock_quantity, sp.supplier_name
FROM Medicines m
INNER JOIN Suppliers sp ON m.supplier_id = sp.supplier_id
ORDER BY m.stock_quantity;

-- 4. Low stock: what to reorder, and who to call
SELECT m.medicine_name, m.stock_quantity, sp.supplier_name, sp.phone
FROM Medicines m
INNER JOIN Suppliers sp ON m.supplier_id = sp.supplier_id
WHERE m.stock_quantity < 10;

-- 5. Total stock from each supplier
SELECT sp.supplier_name, SUM(m.stock_quantity) AS total_stock
FROM Medicines m
INNER JOIN Suppliers sp ON m.supplier_id = sp.supplier_id
GROUP BY sp.supplier_id, sp.supplier_name
ORDER BY total_stock DESC;
