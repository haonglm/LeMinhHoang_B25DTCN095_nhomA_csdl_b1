create database RIKKEI_STORE;
use RIKKEI_STORE;

CREATE TABLE Categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL
);

CREATE TABLE Users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100),
    email VARCHAR(100) UNIQUE,
    address VARCHAR(255)
);

CREATE TABLE Products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(200),
    price DECIMAL(15,2),
    stock INT,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES Categories(category_id)
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    total_money DECIMAL(15,2),
    status VARCHAR(20),
    shipping_address VARCHAR(255),
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

CREATE TABLE Order_Details (
    detail_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT,
    price_at_purchase DECIMAL(15,2),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

INSERT INTO Categories (category_name) VALUES ('Electronics'), ('Fashion'), ('Home'), ('Beauty'), ('Books');

INSERT INTO Users (full_name, email, address) VALUES 
('Le Minh Hoang', 'hoang.ptit@gmail.com', '123 Nguyen Trai, Ha Noi'),
('Nguyen Thu Ha', 'ha.nt@gmail.com', '456 Le Lai, Hai Phong'),
('Tran Van Nam', 'nam.tv@gmail.com', '789 Phan Chu Trinh, Da Nang'),
('Pham Minh Duc', 'duc.pm@gmail.com', '101 Ly Tu Trong, TP HCM'),
('Do Thuy Linh', 'linh.dt@gmail.com', '202 Tran Hung Dao, Can Tho');

INSERT INTO Products (product_name, price, stock, category_id) VALUES 
('iPhone 15 Pro', 28000000, 10, 1),
('Laptop Lenovo LOQ', 22000000, 5, 1),
('Ao so mi Rikkei', 350000, 100, 2),
('Ban hoc go', 1200000, 20, 3),
('Sach SQL can ban', 150000, 50, 5);

INSERT INTO Orders (user_id, total_money, status, shipping_address) VALUES 
(1, 28000000, 'Paid', '123 Nguyen Trai, Ha Noi'),
(2, 350000, 'Pending', '456 Le Lai, Hai Phong'),
(1, 23200000, 'Paid', '123 Nguyen Trai, Ha Noi'),
(4, 150000, 'Cancelled', '101 Ly Tu Trong, TP HCM'),
(3, 28000000, 'Paid', '789 Phan Chu Trinh, Da Nang');

INSERT INTO Order_Details (order_id, product_id, quantity, price_at_purchase) VALUES 
(1, 1, 1, 28000000),
(2, 3, 1, 350000),
(3, 2, 1, 22000000),
(3, 4, 1, 1200000),
(4, 5, 1, 150000),
(5, 1, 1, 28000000);

-- Q1: Danh sách đơn hàng
SELECT o.order_id, o.order_date, u.full_name, o.total_money 
FROM Orders o 
JOIN Users u ON o.user_id = u.user_id;

-- Q2: Sản phẩm Electronics
SELECT * FROM Products 
WHERE category_id = (SELECT category_id FROM Categories WHERE category_name = 'Electronics');

-- Q3: Danh sách users
SELECT user_id, full_name, email 
FROM Users;

-- Q4: Tổng tiền tất cả đơn hàng
SELECT SUM(total_money) AS system_total_revenue 
FROM Orders;

-- Q5: Tổng số lượng bán theo từng product
SELECT p.product_id, p.product_name, SUM(od.quantity) AS total_quantity
FROM Order_Details od
RIGHT JOIN Products p ON od.product_id = p.product_id
GROUP BY p.product_id, p.product_name;

-- Q6: Sản phẩm bán chạy nhất
SELECT p.product_name, SUM(od.quantity) AS total_sold
FROM Order_Details od
JOIN Products p ON od.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_sold DESC
LIMIT 1;

-- Q7: Đơn hàng kèm số lượng sản phẩm
SELECT o.order_id, u.full_name, o.total_money, COUNT(od.product_id) AS items_count
FROM Orders o
JOIN Users u ON o.user_id = u.user_id
JOIN Order_Details od ON o.order_id = od.order_id
GROUP BY o.order_id, u.full_name, o.total_money;

-- Q8: Sản phẩm chưa bao giờ được mua
SELECT * FROM Products 
WHERE product_id NOT IN (SELECT DISTINCT product_id FROM Order_Details);

-- Q9: Danh sách users đã từng mua hàng
SELECT u.user_id, u.full_name, COUNT(o.order_id) AS total_orders
FROM Users u
JOIN Orders o ON u.user_id = o.user_id
GROUP BY u.user_id, u.full_name;

-- Q10: Sản phẩm giá cao hơn giá trung bình
SELECT * FROM Products 
WHERE price > (SELECT AVG(price) FROM Products);

-- Q11: User chi tiêu nhiều hơn mức trung bình
SELECT u.full_name, SUM(o.total_money) AS total_spent
FROM Users u
JOIN Orders o ON u.user_id = o.user_id
GROUP BY u.user_id, u.full_name
HAVING total_spent > (
	SELECT AVG(total_per_user) 
    FROM (
		SELECT SUM(total_money) AS total_per_user 
		FROM Orders 
        GROUP BY user_id) 
AS sub);

-- Q12: Đơn hàng giá trị lớn nhất
SELECT * 
FROM Orders 
ORDER BY total_money DESC 
LIMIT 1;

-- Q13: Category có doanh thu cao nhất
SELECT c.category_name, SUM(od.quantity * od.price_at_purchase) AS revenue
FROM Categories c
JOIN Products p ON c.category_id = p.category_id
JOIN Order_Details od ON p.product_id = od.product_id
GROUP BY c.category_id, c.category_name
ORDER BY revenue DESC LIMIT 1;

-- Q14: Top 3 sản phẩm bán chạy nhất
SELECT product_id, SUM(quantity) AS total_qty
FROM Order_Details
GROUP BY product_id
ORDER BY total_qty DESC, product_id ASC
LIMIT 3;

-- Q15: User chưa bao giờ đặt hàng
SELECT * FROM Users 
WHERE user_id NOT IN (SELECT DISTINCT user_id FROM Orders);