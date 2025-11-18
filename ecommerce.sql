-- Create ecommerce database if not exists and use it
CREATE DATABASE IF NOT EXISTS ecommerce;
USE ecommerce;

-- Create customers table
CREATE TABLE customers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    address TEXT
);

-- Create products table
CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    description TEXT
);

-- Create orders table
CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE
);

-- Normalize orders by creating order_items table
CREATE TABLE order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    price DECIMAL(10,2) NOT NULL,  -- price per item at order time
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE RESTRICT
);

-- Insert sample data into customers
INSERT INTO customers (name, email, address) VALUES
('Alice Johnson', 'alice@example.com', '123 Maple St'),
('Bob Smith', 'bob@example.com', '456 Oak Ave'),
('Carol Williams', 'carol@example.com', '789 Pine Rd');

-- Insert sample data into products
INSERT INTO products (name, price, description) VALUES
('Product A', 30.00, 'Description for Product A'),
('Product B', 20.00, 'Description for Product B'),
('Product C', 40.00, 'Description for Product C');

-- Insert sample data into orders
INSERT INTO orders (customer_id, order_date, total_amount) VALUES
(1, CURDATE() - INTERVAL 10 DAY, 90.00),
(2, CURDATE() - INTERVAL 40 DAY, 20.00),
(1, CURDATE() - INTERVAL 5 DAY, 45.00);

-- Insert sample data into order_items
-- Order 1 by Alice: 2x Product A ($30 each), 1x Product B ($20)
INSERT INTO order_items (order_id, product_id, quantity, price) VALUES
(1, 1, 2, 30.00),
(1, 2, 1, 20.00);

-- Order 2 by Bob: 1x Product B ($20)
INSERT INTO order_items (order_id, product_id, quantity, price) VALUES
(2, 2, 1, 20.00);

-- Order 3 by Alice: 1x Product C ($45)
INSERT INTO order_items (order_id, product_id, quantity, price) VALUES
(3, 3, 1, 45.00);

-- Queries:

-- 1. Retrieve all customers who have placed an order in the last 30 days.
-- This query selects distinct customers who have at least one order where the order_date is within the last 30 days.
SELECT DISTINCT c.*
FROM customers c
JOIN orders o ON c.id = o.customer_id
WHERE o.order_date >= CURDATE() - INTERVAL 30 DAY;

-- 2. Get the total amount of all orders placed by each customer.
-- This query sums the total_amount from orders grouped by customer_id and joins with customers to get their names.
SELECT c.id, c.name, SUM(o.total_amount) AS total_spent
FROM customers c
JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, c.name;

-- 3. Update the price of Product C to 45.00.
-- This updates the price column in products where the product name is 'Product C'.
UPDATE products
SET price = 45.00
WHERE name = 'Product C';

-- 4. Add a new column discount to the products table.
-- This alters the products table to add a discount column with decimal values, defaulting to 0.00.
ALTER TABLE products
ADD COLUMN discount DECIMAL(5,2) NOT NULL DEFAULT 0.00;

-- 5. Retrieve the top 3 products with the highest price.
-- This query fetches product details ordered by price descending, limited to top 3.
SELECT *
FROM products
ORDER BY price DESC
LIMIT 3;

-- 6. Get the names of customers who have ordered Product A.
-- This joins customers, orders, order_items, and products filtering for 'Product A', selecting distinct customer names.
SELECT DISTINCT c.name
FROM customers c
JOIN orders o ON c.id = o.customer_id
JOIN order_items oi ON o.id = oi.order_id
JOIN products p ON oi.product_id = p.id
WHERE p.name = 'Product A';

-- 7. Join the orders and customers tables to retrieve the customer's name and order date for each order.
-- This query selects customer name and order_date from orders joined with customers.
SELECT c.name, o.order_date
FROM orders o
JOIN customers c ON o.customer_id = c.id;

-- 8. Retrieve the orders with a total amount greater than 150.00.
-- Select all orders where total_amount is greater than 150.
SELECT *
FROM orders
WHERE total_amount > 150.00;

-- 9. Retrieve the average total of all orders.
-- This query calculates the average total_amount across all orders.
SELECT AVG(total_amount) AS average_order_total
FROM orders;
