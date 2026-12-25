CREATE DATABASE IF NOT EXISTS korporatechikka;

USE korporatechikka;

CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    image_url VARCHAR(255),
    category VARCHAR(50) NOT NULL,
    filter_tag VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

INSERT INTO products
(name, description, price, image_url, category, filter_tag)
VALUES
('Tailored Black Blazer', 'Classic fitted blazer for a polished look.', 39.99, 'images/blazer.jpg', 'Blazers', 'Interview'),

('Wide Leg Trousers', 'High-waisted tailored trousers.', 29.99, 'images/trousers.jpg', 'Trousers', 'Internship'),

('White Satin Blouse', 'Elegant lightweight office blouse.', 24.99, 'images/blouse.jpg', 'Tops', 'Interview'),

('Beige Waistcoat', 'Minimal tailored waistcoat.', 27.99, 'images/waistcoat.jpg', 'Tops', 'Corporate Sleek'),

('Black Midi Skirt', 'Versatile office wardrobe essential.', 22.99, 'images/skirt.jpg', 'Skirts', 'Internship'),

('Cream Oversized Blazer', 'Relaxed tailoring for everyday office wear.', 44.99, 'images/cream-blazer.jpg', 'Blazers', 'Corporate Sleek');


CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(191) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    total_price DECIMAL(10,2) NOT NULL,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS wishlist (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    product_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (user_id, product_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS bundles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    bundle_name VARCHAR(100) NOT NULL,
    description TEXT NOT NULL,
    image_url VARCHAR(255),
    discount_price DECIMAL(10,2) NOT NULL,
    aesthetic_tag VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS bundle_items (
    bundle_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    PRIMARY KEY (bundle_id, product_id),
    FOREIGN KEY (bundle_id) REFERENCES bundles(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id)
) ENGINE=InnoDB;

INSERT INTO bundles
(bundle_name, description, image_url, discount_price, aesthetic_tag)
VALUES
('First Impressions',
'Make your next interview your best one with timeless, polished tailoring.',
'images/look-interview.jpg', 79.99, 'Interview'),

('The Next Chapter',
'Effortlessly professional pieces for the beginning of your career.',
'images/look-internship.jpg', 64.99, 'Internship'),

('Quiet Authority',
'Understated sophistication for the modern corporate wardrobe.',
'images/look-corporate.jpg', 84.99, 'Corporate Sleek');

INSERT INTO bundle_items
(bundle_id, product_id, quantity)
VALUES
(1, 1, 1),
(1, 2, 1),
(1, 3, 1),
(2, 2, 1),
(2, 4, 1),
(2, 3, 1),
(3, 6, 1),
(3, 5, 1),
(3, 4, 1);

CREATE TABLE IF NOT EXISTS order_bundles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    bundle_id INT NOT NULL,
    bundle_name VARCHAR(100) NOT NULL,
    quantity INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (bundle_id) REFERENCES bundles(id)
) ENGINE=InnoDB;


CREATE TABLE IF NOT EXISTS product_variants (
    id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    colour VARCHAR(50) NOT NULL,
    colour_hex CHAR(7) NOT NULL,
    size VARCHAR(20) NOT NULL,
    stock INT UNSIGNED NOT NULL DEFAULT 0,
    image_url VARCHAR(255),
    UNIQUE (product_id, colour, size),
    FOREIGN KEY (product_id)
        REFERENCES products(id)
        ON DELETE CASCADE
) ENGINE=InnoDB;


INSERT INTO product_variants
(product_id, colour, colour_hex, size, stock)
VALUES
(1, 'Black', '#242424', 'XS', 5),
(1, 'Black', '#242424', 'S', 12),
(1, 'Black', '#242424', 'M', 8),
(1, 'Black', '#242424', 'L', 0),
(1, 'Black', '#242424', 'XL', 3),
(1, 'Oatmeal', '#D6C8B8', 'XS', 4),
(1, 'Oatmeal', '#D6C8B8', 'S', 6),
(1, 'Oatmeal', '#D6C8B8', 'M', 10),
(1, 'Oatmeal', '#D6C8B8', 'L', 5),
(1, 'Oatmeal', '#D6C8B8', 'XL', 0),
(1, 'Chocolate', '#62463B', 'XS', 3),
(1, 'Chocolate', '#62463B', 'S', 7),
(1, 'Chocolate', '#62463B', 'M', 9),
(1, 'Chocolate', '#62463B', 'L', 4),
(1, 'Chocolate', '#62463B', 'XL', 2);


INSERT INTO product_variants
(product_id, colour, colour_hex, size, stock)
SELECT
    products.id,
    CASE products.id
        WHEN 2 THEN 'Black'
        WHEN 3 THEN 'White'
        WHEN 4 THEN 'Beige'
        WHEN 5 THEN 'Black'
        WHEN 6 THEN 'Cream'
    END,
    CASE products.id
        WHEN 2 THEN '#242424'
        WHEN 3 THEN '#FFFFFF'
        WHEN 4 THEN '#D6C8B8'
        WHEN 5 THEN '#242424'
        WHEN 6 THEN '#F5F2ED'
    END,
    sizes.size,
    sizes.stock
FROM products
CROSS JOIN (
    SELECT 'XS' AS size, 5 AS stock
    UNION ALL SELECT 'S', 10
    UNION ALL SELECT 'M', 12
    UNION ALL SELECT 'L', 8
    UNION ALL SELECT 'XL', 4
) AS sizes
WHERE products.id BETWEEN 2 AND 6;
ALTER TABLE order_items
    ADD COLUMN variant_id INT NULL,
    ADD COLUMN colour VARCHAR(50) NULL,
    ADD COLUMN size VARCHAR(20) NULL;
CREATE TABLE IF NOT EXISTS order_bundle_pieces (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_bundle_id INT NOT NULL,
    product_name VARCHAR(100) NOT NULL,
    colour VARCHAR(50) NOT NULL,
    size VARCHAR(20) NOT NULL,
    quantity INT NOT NULL,
    FOREIGN KEY (order_bundle_id) REFERENCES order_bundles(id) ON DELETE CASCADE
) ENGINE=InnoDB;

USE korporatechikka;
CREATE TABLE IF NOT EXISTS product_images (id INT AUTO_INCREMENT PRIMARY KEY, product_id INT NOT NULL, image_url VARCHAR(255) NOT NULL, sort_order INT NOT NULL, UNIQUE(product_id, sort_order), FOREIGN KEY(product_id) REFERENCES products(id) ON DELETE CASCADE) ENGINE=InnoDB;
START TRANSACTION;
UPDATE products SET name='Tailored Black Blazer', description='Tailored Black Blazer in a refined silhouette, selected for a versatile professional wardrobe.', price=39.99, image_url='images/products/Black-blazer.jpg', category='Blazers', filter_tag='Interview' WHERE id=1;
UPDATE product_variants SET image_url='images/products/Black-blazer.jpg' WHERE product_id=1 AND colour='Black';
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (1,'images/products/Black-blazer.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (1,'images/products/Black-blazer1.jpg',1) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (1,'images/products/Black-blazer2.jpg',2) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (1,'images/products/Black-blazer3.jpg',3) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
UPDATE products SET name='Wide Leg Trousers', description='Wide Leg Trousers in a refined silhouette, selected for a versatile professional wardrobe.', price=29.99, image_url='images/products/Black-trousers.jpg', category='Trousers', filter_tag='Internship' WHERE id=2;
UPDATE product_variants SET image_url='images/products/Black-trousers.jpg' WHERE product_id=2 AND colour='Black';
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (2,'images/products/Black-trousers.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (2,'images/products/Black-trousers1.jpg',1) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
UPDATE products SET name='White Ruffled Blouse', description='White Ruffled Blouse in a refined silhouette, selected for a versatile professional wardrobe.', price=24.99, image_url='images/products/Ruffeled-blouse.jpg', category='Tops', filter_tag='Interview' WHERE id=3;
UPDATE product_variants SET image_url='images/products/Ruffeled-blouse.jpg' WHERE product_id=3 AND colour='White';
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (3,'images/products/Ruffeled-blouse.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (3,'images/products/Ruffeled-blouse1.jpg',1) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
UPDATE products SET name='Beige Waistcoat', description='Beige Waistcoat in a refined silhouette, selected for a versatile professional wardrobe.', price=27.99, image_url='images/products/Beige-waistcoat.jpg', category='Tops', filter_tag='Corporate Sleek' WHERE id=4;
UPDATE product_variants SET image_url='images/products/Beige-waistcoat.jpg' WHERE product_id=4 AND colour='Beige';
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (4,'images/products/Beige-waistcoat.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (4,'images/products/Beige-waistcoat1.jpg',1) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
UPDATE products SET name='Black Midi Skirt', description='Black Midi Skirt in a refined silhouette, selected for a versatile professional wardrobe.', price=22.99, image_url='images/products/black-midi-skirt.jpg', category='Skirts', filter_tag='Internship' WHERE id=5;
UPDATE product_variants SET image_url='images/products/black-midi-skirt.jpg' WHERE product_id=5 AND colour='Black';
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (5,'images/products/black-midi-skirt.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (5,'images/products/black-midi-skirt1.jpg',1) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
UPDATE products SET name='Cream Oversized Blazer', description='Cream Oversized Blazer in a refined silhouette, selected for a versatile professional wardrobe.', price=44.99, image_url='images/products/Cream-blazer.jpg', category='Blazers', filter_tag='Corporate Sleek' WHERE id=6;
UPDATE product_variants SET image_url='images/products/Cream-blazer.jpg' WHERE product_id=6 AND colour='Cream';
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (6,'images/products/Cream-blazer.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (6,'images/products/Cream-blazer1.jpg',1) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO products (id,name,description,price,image_url,category,filter_tag) VALUES (7,'Chocolate Tailored Blazer','Chocolate Tailored Blazer in a refined silhouette, selected for a versatile professional wardrobe.',49.99,'images/products/Chocolate-blazer.jpg','Blazers','Corporate Sleek') ON DUPLICATE KEY UPDATE name=VALUES(name),description=VALUES(description),price=VALUES(price),image_url=VALUES(image_url),category=VALUES(category),filter_tag=VALUES(filter_tag);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (7,'Chocolate','#62463B','XS',5,'images/products/Chocolate-blazer.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (7,'Chocolate','#62463B','S',10,'images/products/Chocolate-blazer.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (7,'Chocolate','#62463B','M',12,'images/products/Chocolate-blazer.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (7,'Chocolate','#62463B','L',8,'images/products/Chocolate-blazer.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (7,'Chocolate','#62463B','XL',4,'images/products/Chocolate-blazer.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (7,'images/products/Chocolate-blazer.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (7,'images/products/Chocolate-blazer1.jpg',1) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO products (id,name,description,price,image_url,category,filter_tag) VALUES (8,'Charcoal Relaxed Blazer','Charcoal Relaxed Blazer in a refined silhouette, selected for a versatile professional wardrobe.',44.99,'images/products/Charcoal-blazer.jpg','Blazers','Interview') ON DUPLICATE KEY UPDATE name=VALUES(name),description=VALUES(description),price=VALUES(price),image_url=VALUES(image_url),category=VALUES(category),filter_tag=VALUES(filter_tag);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (8,'Charcoal','#555555','XS',5,'images/products/Charcoal-blazer.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (8,'Charcoal','#555555','S',10,'images/products/Charcoal-blazer.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (8,'Charcoal','#555555','M',12,'images/products/Charcoal-blazer.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (8,'Charcoal','#555555','L',8,'images/products/Charcoal-blazer.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (8,'Charcoal','#555555','XL',4,'images/products/Charcoal-blazer.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (8,'images/products/Charcoal-blazer.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (8,'images/products/Charcoal-blazer1.jpg',1) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO products (id,name,description,price,image_url,category,filter_tag) VALUES (9,'Cream Tailored Trousers','Cream Tailored Trousers in a refined silhouette, selected for a versatile professional wardrobe.',32.99,'images/products/Cream-trousers.jpg','Trousers','Internship') ON DUPLICATE KEY UPDATE name=VALUES(name),description=VALUES(description),price=VALUES(price),image_url=VALUES(image_url),category=VALUES(category),filter_tag=VALUES(filter_tag);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (9,'Cream','#F5F2ED','XS',5,'images/products/Cream-trousers.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (9,'Cream','#F5F2ED','S',10,'images/products/Cream-trousers.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (9,'Cream','#F5F2ED','M',12,'images/products/Cream-trousers.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (9,'Cream','#F5F2ED','L',8,'images/products/Cream-trousers.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (9,'Cream','#F5F2ED','XL',4,'images/products/Cream-trousers.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (9,'images/products/Cream-trousers.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (9,'images/products/Cream-trousers1.jpg',1) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO products (id,name,description,price,image_url,category,filter_tag) VALUES (10,'Charcoal Tailored Trousers','Charcoal Tailored Trousers in a refined silhouette, selected for a versatile professional wardrobe.',34.99,'images/products/Charcoal-trousers.jpg','Trousers','Interview') ON DUPLICATE KEY UPDATE name=VALUES(name),description=VALUES(description),price=VALUES(price),image_url=VALUES(image_url),category=VALUES(category),filter_tag=VALUES(filter_tag);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (10,'Charcoal','#555555','XS',5,'images/products/Charcoal-trousers.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (10,'Charcoal','#555555','S',10,'images/products/Charcoal-trousers.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (10,'Charcoal','#555555','M',12,'images/products/Charcoal-trousers.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (10,'Charcoal','#555555','L',8,'images/products/Charcoal-trousers.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (10,'Charcoal','#555555','XL',4,'images/products/Charcoal-trousers.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (10,'images/products/Charcoal-trousers.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (10,'images/products/Charcoal-trousers1.jpg',1) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO products (id,name,description,price,image_url,category,filter_tag) VALUES (11,'Chocolate Wide Leg Trousers','Chocolate Wide Leg Trousers in a refined silhouette, selected for a versatile professional wardrobe.',34.99,'images/products/Chocolate-trousers.jpg','Trousers','Corporate Sleek') ON DUPLICATE KEY UPDATE name=VALUES(name),description=VALUES(description),price=VALUES(price),image_url=VALUES(image_url),category=VALUES(category),filter_tag=VALUES(filter_tag);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (11,'Chocolate','#62463B','XS',5,'images/products/Chocolate-trousers.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (11,'Chocolate','#62463B','S',10,'images/products/Chocolate-trousers.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (11,'Chocolate','#62463B','M',12,'images/products/Chocolate-trousers.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (11,'Chocolate','#62463B','L',8,'images/products/Chocolate-trousers.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (11,'Chocolate','#62463B','XL',4,'images/products/Chocolate-trousers.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (11,'images/products/Chocolate-trousers.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (11,'images/products/Chocolate-trousers1.jpg',1) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO products (id,name,description,price,image_url,category,filter_tag) VALUES (12,'Funnel Neck Blouse','Funnel Neck Blouse in a refined silhouette, selected for a versatile professional wardrobe.',29.99,'images/products/Funnel-neck-blouse.jpg','Tops','Corporate Sleek') ON DUPLICATE KEY UPDATE name=VALUES(name),description=VALUES(description),price=VALUES(price),image_url=VALUES(image_url),category=VALUES(category),filter_tag=VALUES(filter_tag);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (12,'Brown','#51483E','XS',5,'images/products/Funnel-neck-blouse.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (12,'Brown','#51483E','S',10,'images/products/Funnel-neck-blouse.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (12,'Brown','#51483E','M',12,'images/products/Funnel-neck-blouse.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (12,'Brown','#51483E','L',8,'images/products/Funnel-neck-blouse.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (12,'Brown','#51483E','XL',4,'images/products/Funnel-neck-blouse.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (12,'images/products/Funnel-neck-blouse.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (12,'images/products/Funnel-neck-blouse1.jpg',1) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO products (id,name,description,price,image_url,category,filter_tag) VALUES (13,'Georgette Blouse','Georgette Blouse in a refined silhouette, selected for a versatile professional wardrobe.',29.99,'images/products/Georgette-blouse.jpg','Tops','Interview') ON DUPLICATE KEY UPDATE name=VALUES(name),description=VALUES(description),price=VALUES(price),image_url=VALUES(image_url),category=VALUES(category),filter_tag=VALUES(filter_tag);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (13,'Black','#242424','XS',5,'images/products/Georgette-blouse.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (13,'Black','#242424','S',10,'images/products/Georgette-blouse.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (13,'Black','#242424','M',12,'images/products/Georgette-blouse.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (13,'Black','#242424','L',8,'images/products/Georgette-blouse.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (13,'Black','#242424','XL',4,'images/products/Georgette-blouse.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (13,'images/products/Georgette-blouse.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (13,'images/products/Georgette-blouse1.jpg',1) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO products (id,name,description,price,image_url,category,filter_tag) VALUES (14,'Clean Cut T-Shirt','Clean Cut T-Shirt in a refined silhouette, selected for a versatile professional wardrobe.',19.99,'images/products/Clean-Cut-Tshirt.jpg','Tops','Internship') ON DUPLICATE KEY UPDATE name=VALUES(name),description=VALUES(description),price=VALUES(price),image_url=VALUES(image_url),category=VALUES(category),filter_tag=VALUES(filter_tag);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (14,'White','#FFFFFF','XS',5,'images/products/Clean-Cut-Tshirt.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (14,'White','#FFFFFF','S',10,'images/products/Clean-Cut-Tshirt.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (14,'White','#FFFFFF','M',12,'images/products/Clean-Cut-Tshirt.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (14,'White','#FFFFFF','L',8,'images/products/Clean-Cut-Tshirt.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (14,'White','#FFFFFF','XL',4,'images/products/Clean-Cut-Tshirt.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (14,'images/products/Clean-Cut-Tshirt.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (14,'images/products/Clean-Cut-Tshirt1.jpg',1) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO products (id,name,description,price,image_url,category,filter_tag) VALUES (15,'Chocolate Midi Skirt','Chocolate Midi Skirt in a refined silhouette, selected for a versatile professional wardrobe.',29.99,'images/products/brown-midi-skirt.jpg','Skirts','Corporate Sleek') ON DUPLICATE KEY UPDATE name=VALUES(name),description=VALUES(description),price=VALUES(price),image_url=VALUES(image_url),category=VALUES(category),filter_tag=VALUES(filter_tag);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (15,'Chocolate','#62463B','XS',5,'images/products/brown-midi-skirt.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (15,'Chocolate','#62463B','S',10,'images/products/brown-midi-skirt.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (15,'Chocolate','#62463B','M',12,'images/products/brown-midi-skirt.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (15,'Chocolate','#62463B','L',8,'images/products/brown-midi-skirt.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (15,'Chocolate','#62463B','XL',4,'images/products/brown-midi-skirt.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (15,'images/products/brown-midi-skirt.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (15,'images/products/brown-midi-skirt1.jpg',1) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO products (id,name,description,price,image_url,category,filter_tag) VALUES (16,'Charcoal Tailored Midi Skirt','Charcoal Tailored Midi Skirt in a refined silhouette, selected for a versatile professional wardrobe.',32.99,'images/products/tailored-midi-skirt.jpg','Skirts','Interview') ON DUPLICATE KEY UPDATE name=VALUES(name),description=VALUES(description),price=VALUES(price),image_url=VALUES(image_url),category=VALUES(category),filter_tag=VALUES(filter_tag);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (16,'Charcoal','#555555','XS',5,'images/products/tailored-midi-skirt.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (16,'Charcoal','#555555','S',10,'images/products/tailored-midi-skirt.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (16,'Charcoal','#555555','M',12,'images/products/tailored-midi-skirt.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (16,'Charcoal','#555555','L',8,'images/products/tailored-midi-skirt.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (16,'Charcoal','#555555','XL',4,'images/products/tailored-midi-skirt.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (16,'images/products/tailored-midi-skirt.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (16,'images/products/tailored-midi-skirt1.jpg',1) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO products (id,name,description,price,image_url,category,filter_tag) VALUES (17,'Black Leather Loafers','Black Leather Loafers in a refined silhouette, selected for a versatile professional wardrobe.',34.99,'images/products/black-leather-loafers1.jpg','Shoes','Internship') ON DUPLICATE KEY UPDATE name=VALUES(name),description=VALUES(description),price=VALUES(price),image_url=VALUES(image_url),category=VALUES(category),filter_tag=VALUES(filter_tag);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (17,'Black','#242424','36',5,'images/products/black-leather-loafers1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (17,'Black','#242424','37',10,'images/products/black-leather-loafers1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (17,'Black','#242424','38',12,'images/products/black-leather-loafers1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (17,'Black','#242424','39',8,'images/products/black-leather-loafers1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (17,'Black','#242424','40',4,'images/products/black-leather-loafers1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (17,'Black','#242424','41',3,'images/products/black-leather-loafers1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (17,'images/products/black-leather-loafers1.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (17,'images/products/black-leather-loafers.jpg',1) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO products (id,name,description,price,image_url,category,filter_tag) VALUES (18,'Chocolate Heeled Loafers','Chocolate Heeled Loafers in a refined silhouette, selected for a versatile professional wardrobe.',39.99,'images/products/heeled-loafers.jpg','Shoes','Corporate Sleek') ON DUPLICATE KEY UPDATE name=VALUES(name),description=VALUES(description),price=VALUES(price),image_url=VALUES(image_url),category=VALUES(category),filter_tag=VALUES(filter_tag);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (18,'Chocolate','#62463B','36',5,'images/products/heeled-loafers.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (18,'Chocolate','#62463B','37',10,'images/products/heeled-loafers.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (18,'Chocolate','#62463B','38',12,'images/products/heeled-loafers.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (18,'Chocolate','#62463B','39',8,'images/products/heeled-loafers.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (18,'Chocolate','#62463B','40',4,'images/products/heeled-loafers.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (18,'Chocolate','#62463B','41',3,'images/products/heeled-loafers.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (18,'images/products/heeled-loafers.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (18,'images/products/heeled-loafers1.jpg',1) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO products (id,name,description,price,image_url,category,filter_tag) VALUES (19,'Pointed Slingback Heels','Pointed Slingback Heels in a refined silhouette, selected for a versatile professional wardrobe.',34.99,'images/products/pointed-heels1.jpg','Shoes','Interview') ON DUPLICATE KEY UPDATE name=VALUES(name),description=VALUES(description),price=VALUES(price),image_url=VALUES(image_url),category=VALUES(category),filter_tag=VALUES(filter_tag);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (19,'Black','#242424','36',5,'images/products/pointed-heels1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (19,'Black','#242424','37',10,'images/products/pointed-heels1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (19,'Black','#242424','38',12,'images/products/pointed-heels1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (19,'Black','#242424','39',8,'images/products/pointed-heels1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (19,'Black','#242424','40',4,'images/products/pointed-heels1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (19,'Black','#242424','41',3,'images/products/pointed-heels1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (19,'images/products/pointed-heels1.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (19,'images/products/pointed-heels.jpg',1) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO products (id,name,description,price,image_url,category,filter_tag) VALUES (20,'Structured Tote','Structured Tote in a refined silhouette, selected for a versatile professional wardrobe.',39.99,'images/products/structered-tote.jpg','Bags','Interview') ON DUPLICATE KEY UPDATE name=VALUES(name),description=VALUES(description),price=VALUES(price),image_url=VALUES(image_url),category=VALUES(category),filter_tag=VALUES(filter_tag);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (20,'Black','#242424','One Size',5,'images/products/structered-tote.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (20,'images/products/structered-tote.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (20,'images/products/structered-tote1.jpg',1) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO products (id,name,description,price,image_url,category,filter_tag) VALUES (21,'Chocolate Shoulder Bag','Chocolate Shoulder Bag in a refined silhouette, selected for a versatile professional wardrobe.',39.99,'images/products/Chocolate-leather-bag1.jpg','Bags','Corporate Sleek') ON DUPLICATE KEY UPDATE name=VALUES(name),description=VALUES(description),price=VALUES(price),image_url=VALUES(image_url),category=VALUES(category),filter_tag=VALUES(filter_tag);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (21,'Chocolate','#62463B','One Size',5,'images/products/Chocolate-leather-bag1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (21,'images/products/Chocolate-leather-bag1.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (21,'images/products/Chocolate-leather-bag.jpg',1) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO products (id,name,description,price,image_url,category,filter_tag) VALUES (22,'Slim Belt','Slim Belt in a refined silhouette, selected for a versatile professional wardrobe.',14.99,'images/products/slim-belt.jpg','Accessories','Internship') ON DUPLICATE KEY UPDATE name=VALUES(name),description=VALUES(description),price=VALUES(price),image_url=VALUES(image_url),category=VALUES(category),filter_tag=VALUES(filter_tag);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (22,'Black','#242424','S',5,'images/products/slim-belt.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (22,'Black','#242424','M',10,'images/products/slim-belt.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (22,'Black','#242424','L',12,'images/products/slim-belt.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (22,'images/products/slim-belt.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (22,'images/products/slim-belt1.jpg',1) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
UPDATE product_variants SET image_url='images/products/Cream-blazer.jpg' WHERE product_id=1 AND colour='Oatmeal';
UPDATE product_variants SET image_url='images/products/Chocolate-blazer.jpg' WHERE product_id=1 AND colour='Chocolate';
COMMIT;

USE korporatechikka;
ALTER TABLE products ADD COLUMN colour_family VARCHAR(50) NULL;
UPDATE products SET colour_family='midi-skirt', name='The Midi Skirt' WHERE id IN (5,15,16);

USE korporatechikka;
START TRANSACTION;
UPDATE products SET colour_family='tailored-blazer', name='The Tailored Blazer' WHERE id IN (1,6,7,8);
UPDATE products SET colour_family='tailored-trousers', name='The Tailored Trouser' WHERE id IN (2,9,10,11);
DELETE FROM product_variants WHERE product_id=1 AND colour IN ('Oatmeal','Chocolate');
COMMIT;

USE korporatechikka;
CREATE TABLE IF NOT EXISTS inspiration_images (
 id INT PRIMARY KEY,
 image_url VARCHAR(255) NOT NULL,
 sort_order INT NOT NULL
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS saved_inspiration (
 user_id INT NOT NULL,
 inspiration_id INT NOT NULL,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 PRIMARY KEY (user_id, inspiration_id),
 FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
 FOREIGN KEY (inspiration_id) REFERENCES inspiration_images(id) ON DELETE CASCADE
) ENGINE=InnoDB;
INSERT INTO inspiration_images (id,image_url,sort_order) VALUES
(1,'images/inspiration/1.jpg',1),
(2,'images/inspiration/2.jpg',2),
(3,'images/inspiration/3.jpg',3),
(4,'images/inspiration/4.jpg',4),
(5,'images/inspiration/5.jpg',5),
(6,'images/inspiration/6.jpg',6),
(7,'images/inspiration/7.jpg',7),
(8,'images/inspiration/8.jpg',8),
(9,'images/inspiration/9.jpg',9),
(10,'images/inspiration/10.jpg',10),
(11,'images/inspiration/11.jpg',11),
(12,'images/inspiration/12.jpg',12),
(13,'images/inspiration/13.jpg',13),
(14,'images/inspiration/14.jpg',14),
(15,'images/inspiration/15.jpg',15),
(16,'images/inspiration/16.jpg',16),
(17,'images/inspiration/17.jpg',17),
(18,'images/inspiration/18.jpg',18),
(19,'images/inspiration/19.jpg',19),
(20,'images/inspiration/20.jpg',20),
(21,'images/inspiration/21.jpg',21),
(22,'images/inspiration/22.jpg',22),
(23,'images/inspiration/23.jpg',23),
(24,'images/inspiration/24.jpg',24)
ON DUPLICATE KEY UPDATE image_url=VALUES(image_url), sort_order=VALUES(sort_order);

USE korporatechikka;
START TRANSACTION;
INSERT INTO products (id,name,description,price,image_url,category,filter_tag) VALUES (23,'Striped Polo Sweater','A relaxed striped knit with a polo collar.',29.99,'images/look-internship1.jpg','Tops','Internship') ON DUPLICATE KEY UPDATE name=VALUES(name),description=VALUES(description),price=VALUES(price),image_url=VALUES(image_url),category=VALUES(category),filter_tag=VALUES(filter_tag);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (23,'Brown Stripe','#654638','XS',5,'images/look-internship1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (23,'Brown Stripe','#654638','S',10,'images/look-internship1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (23,'Brown Stripe','#654638','M',12,'images/look-internship1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (23,'Brown Stripe','#654638','L',8,'images/look-internship1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (23,'Brown Stripe','#654638','XL',4,'images/look-internship1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (23,'images/look-internship1.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO products (id,name,description,price,image_url,category,filter_tag) VALUES (24,'Contrast Collar Knit Top','A fitted navy knit with a contrasting blue collar.',24.99,'images/look-interview1.jpg','Tops','Interview') ON DUPLICATE KEY UPDATE name=VALUES(name),description=VALUES(description),price=VALUES(price),image_url=VALUES(image_url),category=VALUES(category),filter_tag=VALUES(filter_tag);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (24,'Navy','#18243C','XS',5,'images/look-interview1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (24,'Navy','#18243C','S',10,'images/look-interview1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (24,'Navy','#18243C','M',12,'images/look-interview1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (24,'Navy','#18243C','L',8,'images/look-interview1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (24,'Navy','#18243C','XL',4,'images/look-interview1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (24,'images/look-interview1.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO products (id,name,description,price,image_url,category,filter_tag) VALUES (25,'Ribbed Polo Shirt','A black short-sleeved polo with understated texture.',24.99,'images/look-corporate1.jpg','Tops','Corporate Sleek') ON DUPLICATE KEY UPDATE name=VALUES(name),description=VALUES(description),price=VALUES(price),image_url=VALUES(image_url),category=VALUES(category),filter_tag=VALUES(filter_tag);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (25,'Black','#242424','XS',5,'images/look-corporate1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (25,'Black','#242424','S',10,'images/look-corporate1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (25,'Black','#242424','M',12,'images/look-corporate1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (25,'Black','#242424','L',8,'images/look-corporate1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES (25,'Black','#242424','XL',4,'images/look-corporate1.jpg') ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
INSERT INTO product_images (product_id,image_url,sort_order) VALUES (25,'images/look-corporate1.jpg',0) ON DUPLICATE KEY UPDATE image_url=VALUES(image_url);
UPDATE bundles SET description='Relaxed sophistication for the beginning of your career.' WHERE id=2;
UPDATE bundles SET description='A polished combination of clean lines and modern knitwear.' WHERE id=1;
UPDATE bundles SET description='Understated monochrome dressing for the modern working wardrobe.' WHERE id=3;
DELETE FROM bundle_items WHERE bundle_id IN (1,2,3);
INSERT INTO bundle_items (bundle_id,product_id,quantity) VALUES (2,23,1),(2,2,1),(2,17,1),(1,24,1),(1,2,1),(1,19,1),(3,25,1),(3,2,1),(3,17,1),(3,22,1);
COMMIT;
