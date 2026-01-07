CREATE DATABASE session8;
USE session8;
CREATE TABLE customers (
    customerId INT PRIMARY KEY,
    customerName VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(10) NOT NULL UNIQUE
);

CREATE TABLE categories (
    categoryId INT PRIMARY KEY,
    categoryName VARCHAR(255) NOT NULL UNIQUE
);

CREATE TABLE products (
    productId INT PRIMARY KEY,
    productName VARCHAR(255) NOT NULL UNIQUE,
    price DECIMAL(10,2) NOT NULL,
    categoryId INT NOT NULL,
    CHECK (price > 0),
    FOREIGN KEY (categoryId) REFERENCES categories(categoryId)
);

CREATE TABLE orders (
    orderId INT PRIMARY KEY,
    customerId INT NOT NULL,
    orderDate DATE,
    status ENUM('pending', 'completed', 'cancel') DEFAULT 'pending',
    FOREIGN KEY (customerId) REFERENCES customers(customerId)
);

CREATE TABLE orderItems (
    orderItemId INT PRIMARY KEY,
    orderId INT,
    productId INT,
    quantity INT NOT NULL,
    CHECK (quantity > 0),
    FOREIGN KEY (orderId) REFERENCES orders(orderId),
    FOREIGN KEY (productId) REFERENCES products(productId)
);

INSERT INTO customers VALUES
(1,'Nguyen Van An','an.nguyen@gmail.com','0901234567'),
(2,'Tran Thi Binh','binh.tran@gmail.com','0901234568'),
(3,'Le Hoang Cuong','cuong.le@gmail.com','0901234569'),
(4,'Pham Minh Duc','duc.pham@gmail.com','0901234570'),
(5,'Vo Thi Hoa','hoa.vo@gmail.com','0901234571'),
(6,'Dang Quoc Huy','huy.dang@gmail.com','0901234572'),
(7,'Do Thanh Khang','khang.do@gmail.com','0901234573'),
(8,'Bui Thi Lan','lan.bui@gmail.com','0901234574'),
(9,'Nguyen Minh Nam','nam.nguyen@gmail.com','0901234575'),
(10,'Tran Quoc Phong','phong.tran@gmail.com','0901234576');

INSERT INTO categories VALUES
(1,'Điện tử'),
(2,'Gia dụng'),
(3,'Thời trang'),
(4,'Thực phẩm'),
(5,'Sách'),
(6,'Đồ chơi'),
(7,'Thể thao'),
(8,'Mỹ phẩm'),
(9,'Nội thất'),
(10,'Văn phòng phẩm');

INSERT INTO products VALUES
(1,'Dien thoai Samsung A15',4500000,1),
(2,'Laptop Dell Inspiron',18500000,1),
(3,'Noi com dien Sharp',1200000,2),
(4,'May hut bui Panasonic',3200000,2),
(5,'Ao thun nam',250000,3),
(6,'Quan jean nu',450000,3),
(7,'Sach lap trinh SQL',180000,5),
(8,'Bong da the thao',300000,7),
(9,'Son moi cao cap',520000,8),
(10,'Ban lam viec go',2500000,9);

INSERT INTO orders VALUES
(1,1,'2025-01-02','completed'),
(2,1,'2025-01-05','completed'),
(3,1,'2025-01-08','completed'),
(4,1,'2025-01-12','pending'),
(5,1,'2025-01-15','completed'),
(6,1,'2025-01-18','cancel'),
(7,2,'2025-01-03','completed'),
(8,2,'2025-01-10','pending'),
(9,2,'2025-01-20','completed'),
(10,2,'2025-01-25','completed'),
(11,3,'2025-01-06','completed'),
(12,3,'2025-01-22','cancel'),
(13,4,'2025-01-07','completed'),
(14,5,'2025-01-09','completed'),
(15,5,'2025-01-28','pending'),
(16,6,'2025-01-11','completed'),
(17,7,'2025-01-13','completed'),
(18,7,'2025-01-26','completed'),
(19,8,'2025-01-14','pending'),
(20,8,'2025-01-30','completed');

INSERT INTO orderItems VALUES
(1,1,1,1),(2,1,5,2),(3,2,2,1),(4,2,7,3),(5,3,3,1),
(6,3,8,2),(7,4,4,1),(8,4,6,2),(9,5,9,1),(10,6,1,2),
(11,6,10,1),(12,7,5,3),(13,8,7,2),(14,8,8,1),
(15,9,2,1),(16,9,4,1),(17,10,3,2),(18,11,6,1),
(19,11,9,2),(20,12,10,1);


/* PHẦN A – TRUY VẤN CƠ BẢN     */

SELECT * FROM categories;

SELECT * FROM orders
WHERE status = 'completed';

SELECT * FROM products
ORDER BY price DESC;

SELECT * FROM products
ORDER BY price DESC
LIMIT 5 OFFSET 2;

/* PHẦN B – TRUY VẤN NÂNG CAO   */

SELECT p.productName, p.price, c.categoryName
FROM products p
JOIN categories c ON p.categoryId = c.categoryId;

SELECT o.orderId, o.orderDate, c.customerName, o.status
FROM orders o
JOIN customers c ON o.customerId = c.customerId;

SELECT o.orderId, SUM(oi.quantity) AS totalQuantity
FROM orders o
JOIN orderItems oi ON o.orderId = oi.orderId
GROUP BY o.orderId;

SELECT c.customerName, COUNT(o.orderId) AS totalOrders
FROM customers c
JOIN orders o ON c.customerId = o.customerId
GROUP BY c.customerId;

SELECT c.customerName, COUNT(o.orderId) AS totalOrders
FROM customers c
JOIN orders o ON c.customerId = o.customerId
GROUP BY c.customerId
HAVING COUNT(o.orderId) >= 2;

SELECT c.categoryName,
       AVG(p.price) AS avgPrice,
       MIN(p.price) AS minPrice,
       MAX(p.price) AS maxPrice
FROM products p
JOIN categories c ON p.categoryId = c.categoryId
GROUP BY c.categoryId;

/* PHẦN C – SUBQUERY            */

SELECT * FROM products
WHERE price > (SELECT AVG(price) FROM products);

SELECT * FROM customers
WHERE customerId IN (SELECT DISTINCT customerId FROM orders);

SELECT orderId, SUM(quantity) AS totalQuantity
FROM orderItems
GROUP BY orderId
HAVING SUM(quantity) = (
    SELECT MAX(totalQty)
    FROM (
        SELECT SUM(quantity) AS totalQty
        FROM orderItems
        GROUP BY orderId
    ) AS temp
);

SELECT DISTINCT c.customerName
FROM customers c
JOIN orders o ON c.customerId = o.customerId
JOIN orderItems oi ON o.orderId = oi.orderId
JOIN products p ON oi.productId = p.productId
WHERE p.categoryId = (
    SELECT categoryId
    FROM products
    GROUP BY categoryId
    ORDER BY AVG(price) DESC
    LIMIT 1
);

SELECT customerId, SUM(totalQuantity) AS totalProducts
FROM (
    SELECT o.customerId, SUM(oi.quantity) AS totalQuantity
    FROM orders o
    JOIN orderItems oi ON o.orderId = oi.orderId
    GROUP BY o.orderId
) AS temp
GROUP BY customerId;

SELECT * FROM products
WHERE price = (SELECT MAX(price) FROM products);
