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

-- KorporateChikka catalogue expansion, 27 December 2026.
-- Run once on the current database (existing product IDs 1-25).
-- Existing products, stock, users, orders, wishlists and lookbooks are unchanged.
USE korporatechikka;
START TRANSACTION;

INSERT INTO products (id,name,description,price,image_url,category,filter_tag,colour_family) VALUES
(26,'The Relaxed Crew Neck','A simple black crew-neck top for easy everyday layering.',24.99,'images/products/black-top.jpg','Tops','Internship',NULL),
(27,'The Off-Shoulder Top','A clean off-shoulder neckline with a softly fitted silhouette.',26.99,'images/products/brown-top.jpg','Tops','Corporate Sleek',NULL),
(28,'The Striped Crew Neck','A relaxed long-sleeve striped top for understated everyday styling.',29.99,'images/products/striped-top.jpg','Tops','Internship',NULL),
(29,'The Tailored Co-ord','A coordinated fitted button-front top and matching trousers.',59.99,'images/products/brown-set.jpg','Sets','Corporate Sleek',NULL),
(30,'The Relaxed Wide-Leg Trouser','A fluid wide-leg silhouette for comfortable, considered dressing.',34.99,'images/products/black-bottoms.jpg','Trousers','Internship','relaxed-wide-leg'),
(31,'The Relaxed Wide-Leg Trouser','A fluid wide-leg silhouette for comfortable, considered dressing.',34.99,'images/products/choco-bottoms.jpg','Trousers','Internship','relaxed-wide-leg'),
(32,'The Relaxed Wide-Leg Trouser','A fluid wide-leg silhouette for comfortable, considered dressing.',34.99,'images/products/cream-bottoms.jpg','Trousers','Internship','relaxed-wide-leg'),
(33,'The Relaxed Wide-Leg Trouser','A fluid wide-leg silhouette for comfortable, considered dressing.',34.99,'images/products/Image 49.jpg','Trousers','Internship','relaxed-wide-leg'),
(34,'The Sculpted Trouser','A charcoal trouser with a gently sculpted leg.',34.99,'images/products/charcoal-bottoms.jpg','Trousers','Corporate Sleek',NULL),
(35,'The Fitted Shirt','A clean blue button-front shirt with a shaped silhouette.',29.99,'images/products/blue-shirt.jpg','Tops','Interview',NULL),
(36,'The Relaxed Poplin Shirt','A soft pink button-front shirt with an easy fit.',29.99,'images/products/pink-shirt.jpg','Tops','Internship',NULL),
(37,'The Striped Shirt','A blue striped collared shirt with a clean button front.',29.99,'images/products/striped-blue-shirt.jpg','Tops','Interview',NULL),
(38,'The Longline Coat','A long, understated coat for an elegant layered wardrobe.',69.99,'images/products/black-coat.jpg','Coats','Corporate Sleek','longline-coat'),
(39,'The Longline Coat','A long, understated coat for an elegant layered wardrobe.',69.99,'images/products/choco-coat.jpg','Coats','Corporate Sleek','longline-coat'),
(40,'The Longline Coat','A long, understated coat for an elegant layered wardrobe.',69.99,'images/products/cream-coat.jpg','Coats','Corporate Sleek','longline-coat'),
(41,'The Camel Tailored Coat','A warm camel-toned structured coat with a tailored silhouette.',69.99,'images/products/brown-coat.jpg','Coats','Corporate Sleek',NULL),
(42,'The High-Neck Jacket','A voluminous high-neck jacket for refined transitional layering.',49.99,'images/products/brown-highneck1.jpg','Jackets','Corporate Sleek','high-neck-jacket'),
(43,'The High-Neck Jacket','A voluminous high-neck jacket for refined transitional layering.',49.99,'images/products/grey-highneck.jpg','Jackets','Corporate Sleek','high-neck-jacket'),
(44,'The Faux-Fur Jacket','A plush, fur-look jacket with a softly structured silhouette.',59.99,'images/products/brown-fur.jpg','Jackets','Corporate Sleek','fur-jacket'),
(45,'The Faux-Fur Jacket','A plush, fur-look jacket with a softly structured silhouette.',59.99,'images/products/grey-fur.jpg','Jackets','Corporate Sleek','fur-jacket'),
(46,'The Balloon Jacket','A relaxed cropped jacket with softly rounded sleeves.',49.99,'images/products/beige-baloonjacket.jpg','Jackets','Internship','balloon-jacket'),
(47,'The Balloon Jacket','A relaxed cropped jacket with softly rounded sleeves.',49.99,'images/products/choco-brown-baloonjacket.jpg','Jackets','Internship','balloon-jacket'),
(48,'The Balloon Jacket','A relaxed cropped jacket with softly rounded sleeves.',49.99,'images/products/deep-red-baloonjacket.jpg','Jackets','Internship','balloon-jacket'),
(49,'The Draped Jacket','A dark chocolate jacket with a dramatic collar and relaxed shape.',49.99,'images/products/choco-jacket.jpg','Jackets','Corporate Sleek',NULL),
(50,'The Open-Front Jacket','A minimal navy jacket with a clean open front.',49.99,'images/products/navy-jacket.jpg','Jackets','Interview',NULL),
(51,'The Bow Ballet Flat','A feminine ballet flat finished with a subtle bow.',29.99,'images/products/black-bow-flats.jpg','Shoes','Internship','bow-ballet-flat'),
(52,'The Bow Ballet Flat','A feminine ballet flat finished with a subtle bow.',29.99,'images/products/silver-bow-flats.jpg','Shoes','Internship','bow-ballet-flat'),
(53,'The Soft Loafer','A low-profile loafer with a neat decorative front.',34.99,'images/products/black-flats.jpg','Shoes','Interview','soft-loafer'),
(54,'The Soft Loafer','A low-profile loafer with a neat decorative front.',34.99,'images/products/brown-flats.jpg','Shoes','Interview','soft-loafer'),
(55,'The Bow Mule','A heeled mule with a softly gathered bow detail.',34.99,'images/products/black-heels.jpg','Shoes','Corporate Sleek','bow-mule'),
(56,'The Bow Mule','A heeled mule with a softly gathered bow detail.',34.99,'images/products/beige-heels.jpg','Shoes','Corporate Sleek','bow-mule'),
(57,'The Strappy Flat Sandal','A minimal strappy sandal with a low heel.',24.99,'images/products/khai-shoes.jpg','Shoes','Internship','strappy-flat-sandal'),
(58,'The Strappy Flat Sandal','A minimal strappy sandal with a low heel.',24.99,'images/products/pink-shoes.jpg','Shoes','Internship','strappy-flat-sandal'),
(59,'The Contrast Handle Bag','A compact carry bag with contrast handles and trim.',39.99,'images/products/black-bag.jpg','Bags','Corporate Sleek','contrast-handle-bag'),
(60,'The Contrast Handle Bag','A compact carry bag with contrast handles and trim.',39.99,'images/products/navy-bag.jpg','Bags','Corporate Sleek','contrast-handle-bag'),
(61,'The Everyday Shoulder Bag','A spacious shoulder bag with slim handles and a clean silhouette.',39.99,'images/products/black-shoulder-bag.jpg','Bags','Corporate Sleek','everyday-shoulder-bag'),
(62,'The Everyday Shoulder Bag','A spacious shoulder bag with slim handles and a clean silhouette.',39.99,'images/products/brown-shoulder-bag.jpg','Bags','Corporate Sleek','everyday-shoulder-bag'),
(63,'The Everyday Shoulder Bag','A spacious shoulder bag with slim handles and a clean silhouette.',39.99,'images/products/chocobrown-shoulder-bag.jpg','Bags','Corporate Sleek','everyday-shoulder-bag'),
(64,'The Everyday Shoulder Bag','A spacious shoulder bag with slim handles and a clean silhouette.',39.99,'images/products/seude-brown-shoulder-bag.jpg','Bags','Corporate Sleek','everyday-shoulder-bag'),
(65,'The Cotton Tote','An easy carryall for everyday essentials.',24.99,'images/products/cotton-tote.jpg','Bags','Internship','cotton-tote'),
(66,'The Cotton Tote','An easy carryall for everyday essentials.',24.99,'images/products/army-cotton-tote.jpg','Bags','Internship','cotton-tote');

INSERT INTO product_variants (product_id,colour,colour_hex,size,stock,image_url) VALUES
(26,'Black','#242424','XS',5,'images/products/black-top.jpg'),
(26,'Black','#242424','S',10,'images/products/black-top.jpg'),
(26,'Black','#242424','M',12,'images/products/black-top.jpg'),
(26,'Black','#242424','L',8,'images/products/black-top.jpg'),
(26,'Black','#242424','XL',4,'images/products/black-top.jpg'),
(27,'Chocolate','#62463B','XS',5,'images/products/brown-top.jpg'),
(27,'Chocolate','#62463B','S',10,'images/products/brown-top.jpg'),
(27,'Chocolate','#62463B','M',12,'images/products/brown-top.jpg'),
(27,'Chocolate','#62463B','L',8,'images/products/brown-top.jpg'),
(27,'Chocolate','#62463B','XL',4,'images/products/brown-top.jpg'),
(28,'Brown Stripe','#654638','XS',5,'images/products/striped-top.jpg'),
(28,'Brown Stripe','#654638','S',10,'images/products/striped-top.jpg'),
(28,'Brown Stripe','#654638','M',12,'images/products/striped-top.jpg'),
(28,'Brown Stripe','#654638','L',8,'images/products/striped-top.jpg'),
(28,'Brown Stripe','#654638','XL',4,'images/products/striped-top.jpg'),
(29,'Chocolate','#62463B','XS',5,'images/products/brown-set.jpg'),
(29,'Chocolate','#62463B','S',10,'images/products/brown-set.jpg'),
(29,'Chocolate','#62463B','M',12,'images/products/brown-set.jpg'),
(29,'Chocolate','#62463B','L',8,'images/products/brown-set.jpg'),
(29,'Chocolate','#62463B','XL',4,'images/products/brown-set.jpg'),
(30,'Black','#242424','XS',5,'images/products/black-bottoms.jpg'),
(30,'Black','#242424','S',10,'images/products/black-bottoms.jpg'),
(30,'Black','#242424','M',12,'images/products/black-bottoms.jpg'),
(30,'Black','#242424','L',8,'images/products/black-bottoms.jpg'),
(30,'Black','#242424','XL',4,'images/products/black-bottoms.jpg'),
(31,'Chocolate','#62463B','XS',5,'images/products/choco-bottoms.jpg'),
(31,'Chocolate','#62463B','S',10,'images/products/choco-bottoms.jpg'),
(31,'Chocolate','#62463B','M',12,'images/products/choco-bottoms.jpg'),
(31,'Chocolate','#62463B','L',8,'images/products/choco-bottoms.jpg'),
(31,'Chocolate','#62463B','XL',4,'images/products/choco-bottoms.jpg'),
(32,'Cream','#F5F2ED','XS',5,'images/products/cream-bottoms.jpg'),
(32,'Cream','#F5F2ED','S',10,'images/products/cream-bottoms.jpg'),
(32,'Cream','#F5F2ED','M',12,'images/products/cream-bottoms.jpg'),
(32,'Cream','#F5F2ED','L',8,'images/products/cream-bottoms.jpg'),
(32,'Cream','#F5F2ED','XL',4,'images/products/cream-bottoms.jpg'),
(33,'Blush','#E8C9C8','XS',5,'images/products/Image 49.jpg'),
(33,'Blush','#E8C9C8','S',10,'images/products/Image 49.jpg'),
(33,'Blush','#E8C9C8','M',12,'images/products/Image 49.jpg'),
(33,'Blush','#E8C9C8','L',8,'images/products/Image 49.jpg'),
(33,'Blush','#E8C9C8','XL',4,'images/products/Image 49.jpg'),
(34,'Charcoal','#48484B','XS',5,'images/products/charcoal-bottoms.jpg'),
(34,'Charcoal','#48484B','S',10,'images/products/charcoal-bottoms.jpg'),
(34,'Charcoal','#48484B','M',12,'images/products/charcoal-bottoms.jpg'),
(34,'Charcoal','#48484B','L',8,'images/products/charcoal-bottoms.jpg'),
(34,'Charcoal','#48484B','XL',4,'images/products/charcoal-bottoms.jpg'),
(35,'Light Blue','#B6CDE5','XS',5,'images/products/blue-shirt.jpg'),
(35,'Light Blue','#B6CDE5','S',10,'images/products/blue-shirt.jpg'),
(35,'Light Blue','#B6CDE5','M',12,'images/products/blue-shirt.jpg'),
(35,'Light Blue','#B6CDE5','L',8,'images/products/blue-shirt.jpg'),
(35,'Light Blue','#B6CDE5','XL',4,'images/products/blue-shirt.jpg'),
(36,'Pink','#E9ADC9','XS',5,'images/products/pink-shirt.jpg'),
(36,'Pink','#E9ADC9','S',10,'images/products/pink-shirt.jpg'),
(36,'Pink','#E9ADC9','M',12,'images/products/pink-shirt.jpg'),
(36,'Pink','#E9ADC9','L',8,'images/products/pink-shirt.jpg'),
(36,'Pink','#E9ADC9','XL',4,'images/products/pink-shirt.jpg'),
(37,'Blue Stripe','#9EAFD3','XS',5,'images/products/striped-blue-shirt.jpg'),
(37,'Blue Stripe','#9EAFD3','S',10,'images/products/striped-blue-shirt.jpg'),
(37,'Blue Stripe','#9EAFD3','M',12,'images/products/striped-blue-shirt.jpg'),
(37,'Blue Stripe','#9EAFD3','L',8,'images/products/striped-blue-shirt.jpg'),
(37,'Blue Stripe','#9EAFD3','XL',4,'images/products/striped-blue-shirt.jpg'),
(38,'Black','#242424','XS',5,'images/products/black-coat.jpg'),
(38,'Black','#242424','S',10,'images/products/black-coat.jpg'),
(38,'Black','#242424','M',12,'images/products/black-coat.jpg'),
(38,'Black','#242424','L',8,'images/products/black-coat.jpg'),
(38,'Black','#242424','XL',4,'images/products/black-coat.jpg'),
(39,'Chocolate','#49352C','XS',5,'images/products/choco-coat.jpg'),
(39,'Chocolate','#49352C','S',10,'images/products/choco-coat.jpg'),
(39,'Chocolate','#49352C','M',12,'images/products/choco-coat.jpg'),
(39,'Chocolate','#49352C','L',8,'images/products/choco-coat.jpg'),
(39,'Chocolate','#49352C','XL',4,'images/products/choco-coat.jpg'),
(40,'Cream','#D8CBB7','XS',5,'images/products/cream-coat.jpg'),
(40,'Cream','#D8CBB7','S',10,'images/products/cream-coat.jpg'),
(40,'Cream','#D8CBB7','M',12,'images/products/cream-coat.jpg'),
(40,'Cream','#D8CBB7','L',8,'images/products/cream-coat.jpg'),
(40,'Cream','#D8CBB7','XL',4,'images/products/cream-coat.jpg'),
(41,'Camel','#926A4D','XS',5,'images/products/brown-coat.jpg'),
(41,'Camel','#926A4D','S',10,'images/products/brown-coat.jpg'),
(41,'Camel','#926A4D','M',12,'images/products/brown-coat.jpg'),
(41,'Camel','#926A4D','L',8,'images/products/brown-coat.jpg'),
(41,'Camel','#926A4D','XL',4,'images/products/brown-coat.jpg'),
(42,'Chocolate','#62463B','XS',5,'images/products/brown-highneck1.jpg'),
(42,'Chocolate','#62463B','S',10,'images/products/brown-highneck1.jpg'),
(42,'Chocolate','#62463B','M',12,'images/products/brown-highneck1.jpg'),
(42,'Chocolate','#62463B','L',8,'images/products/brown-highneck1.jpg'),
(42,'Chocolate','#62463B','XL',4,'images/products/brown-highneck1.jpg'),
(43,'Charcoal','#4C5150','XS',5,'images/products/grey-highneck.jpg'),
(43,'Charcoal','#4C5150','S',10,'images/products/grey-highneck.jpg'),
(43,'Charcoal','#4C5150','M',12,'images/products/grey-highneck.jpg'),
(43,'Charcoal','#4C5150','L',8,'images/products/grey-highneck.jpg'),
(43,'Charcoal','#4C5150','XL',4,'images/products/grey-highneck.jpg'),
(44,'Chocolate','#503B30','XS',5,'images/products/brown-fur.jpg'),
(44,'Chocolate','#503B30','S',10,'images/products/brown-fur.jpg'),
(44,'Chocolate','#503B30','M',12,'images/products/brown-fur.jpg'),
(44,'Chocolate','#503B30','L',8,'images/products/brown-fur.jpg'),
(44,'Chocolate','#503B30','XL',4,'images/products/brown-fur.jpg'),
(45,'Light Grey','#DEDEDA','XS',5,'images/products/grey-fur.jpg'),
(45,'Light Grey','#DEDEDA','S',10,'images/products/grey-fur.jpg'),
(45,'Light Grey','#DEDEDA','M',12,'images/products/grey-fur.jpg'),
(45,'Light Grey','#DEDEDA','L',8,'images/products/grey-fur.jpg'),
(45,'Light Grey','#DEDEDA','XL',4,'images/products/grey-fur.jpg'),
(46,'Beige','#C3B4A3','XS',5,'images/products/beige-baloonjacket.jpg'),
(46,'Beige','#C3B4A3','S',10,'images/products/beige-baloonjacket.jpg'),
(46,'Beige','#C3B4A3','M',12,'images/products/beige-baloonjacket.jpg'),
(46,'Beige','#C3B4A3','L',8,'images/products/beige-baloonjacket.jpg'),
(46,'Beige','#C3B4A3','XL',4,'images/products/beige-baloonjacket.jpg'),
(47,'Chocolate','#604733','XS',5,'images/products/choco-brown-baloonjacket.jpg'),
(47,'Chocolate','#604733','S',10,'images/products/choco-brown-baloonjacket.jpg'),
(47,'Chocolate','#604733','M',12,'images/products/choco-brown-baloonjacket.jpg'),
(47,'Chocolate','#604733','L',8,'images/products/choco-brown-baloonjacket.jpg'),
(47,'Chocolate','#604733','XL',4,'images/products/choco-brown-baloonjacket.jpg'),
(48,'Deep Red','#653638','XS',5,'images/products/deep-red-baloonjacket.jpg'),
(48,'Deep Red','#653638','S',10,'images/products/deep-red-baloonjacket.jpg'),
(48,'Deep Red','#653638','M',12,'images/products/deep-red-baloonjacket.jpg'),
(48,'Deep Red','#653638','L',8,'images/products/deep-red-baloonjacket.jpg'),
(48,'Deep Red','#653638','XL',4,'images/products/deep-red-baloonjacket.jpg'),
(49,'Chocolate','#49352C','XS',5,'images/products/choco-jacket.jpg'),
(49,'Chocolate','#49352C','S',10,'images/products/choco-jacket.jpg'),
(49,'Chocolate','#49352C','M',12,'images/products/choco-jacket.jpg'),
(49,'Chocolate','#49352C','L',8,'images/products/choco-jacket.jpg'),
(49,'Chocolate','#49352C','XL',4,'images/products/choco-jacket.jpg'),
(50,'Navy','#18243C','XS',5,'images/products/navy-jacket.jpg'),
(50,'Navy','#18243C','S',10,'images/products/navy-jacket.jpg'),
(50,'Navy','#18243C','M',12,'images/products/navy-jacket.jpg'),
(50,'Navy','#18243C','L',8,'images/products/navy-jacket.jpg'),
(50,'Navy','#18243C','XL',4,'images/products/navy-jacket.jpg'),
(51,'Black','#242424','36',5,'images/products/black-bow-flats.jpg'),
(51,'Black','#242424','37',10,'images/products/black-bow-flats.jpg'),
(51,'Black','#242424','38',12,'images/products/black-bow-flats.jpg'),
(51,'Black','#242424','39',8,'images/products/black-bow-flats.jpg'),
(51,'Black','#242424','40',4,'images/products/black-bow-flats.jpg'),
(51,'Black','#242424','41',3,'images/products/black-bow-flats.jpg'),
(52,'Silver','#C0C0C0','36',5,'images/products/silver-bow-flats.jpg'),
(52,'Silver','#C0C0C0','37',10,'images/products/silver-bow-flats.jpg'),
(52,'Silver','#C0C0C0','38',12,'images/products/silver-bow-flats.jpg'),
(52,'Silver','#C0C0C0','39',8,'images/products/silver-bow-flats.jpg'),
(52,'Silver','#C0C0C0','40',4,'images/products/silver-bow-flats.jpg'),
(52,'Silver','#C0C0C0','41',3,'images/products/silver-bow-flats.jpg'),
(53,'Black','#242424','36',5,'images/products/black-flats.jpg'),
(53,'Black','#242424','37',10,'images/products/black-flats.jpg'),
(53,'Black','#242424','38',12,'images/products/black-flats.jpg'),
(53,'Black','#242424','39',8,'images/products/black-flats.jpg'),
(53,'Black','#242424','40',4,'images/products/black-flats.jpg'),
(53,'Black','#242424','41',3,'images/products/black-flats.jpg'),
(54,'Chocolate','#62463B','36',5,'images/products/brown-flats.jpg'),
(54,'Chocolate','#62463B','37',10,'images/products/brown-flats.jpg'),
(54,'Chocolate','#62463B','38',12,'images/products/brown-flats.jpg'),
(54,'Chocolate','#62463B','39',8,'images/products/brown-flats.jpg'),
(54,'Chocolate','#62463B','40',4,'images/products/brown-flats.jpg'),
(54,'Chocolate','#62463B','41',3,'images/products/brown-flats.jpg'),
(55,'Black','#242424','36',5,'images/products/black-heels.jpg'),
(55,'Black','#242424','37',10,'images/products/black-heels.jpg'),
(55,'Black','#242424','38',12,'images/products/black-heels.jpg'),
(55,'Black','#242424','39',8,'images/products/black-heels.jpg'),
(55,'Black','#242424','40',4,'images/products/black-heels.jpg'),
(55,'Black','#242424','41',3,'images/products/black-heels.jpg'),
(56,'Beige','#B8A38A','36',5,'images/products/beige-heels.jpg'),
(56,'Beige','#B8A38A','37',10,'images/products/beige-heels.jpg'),
(56,'Beige','#B8A38A','38',12,'images/products/beige-heels.jpg'),
(56,'Beige','#B8A38A','39',8,'images/products/beige-heels.jpg'),
(56,'Beige','#B8A38A','40',4,'images/products/beige-heels.jpg'),
(56,'Beige','#B8A38A','41',3,'images/products/beige-heels.jpg'),
(57,'Khaki','#A18C63','36',5,'images/products/khai-shoes.jpg'),
(57,'Khaki','#A18C63','37',10,'images/products/khai-shoes.jpg'),
(57,'Khaki','#A18C63','38',12,'images/products/khai-shoes.jpg'),
(57,'Khaki','#A18C63','39',8,'images/products/khai-shoes.jpg'),
(57,'Khaki','#A18C63','40',4,'images/products/khai-shoes.jpg'),
(57,'Khaki','#A18C63','41',3,'images/products/khai-shoes.jpg'),
(58,'Blush','#E8C2C5','36',5,'images/products/pink-shoes.jpg'),
(58,'Blush','#E8C2C5','37',10,'images/products/pink-shoes.jpg'),
(58,'Blush','#E8C2C5','38',12,'images/products/pink-shoes.jpg'),
(58,'Blush','#E8C2C5','39',8,'images/products/pink-shoes.jpg'),
(58,'Blush','#E8C2C5','40',4,'images/products/pink-shoes.jpg'),
(58,'Blush','#E8C2C5','41',3,'images/products/pink-shoes.jpg'),
(59,'Black','#242424','One Size',10,'images/products/black-bag.jpg'),
(60,'Navy','#18243C','One Size',10,'images/products/navy-bag.jpg'),
(61,'Black','#242424','One Size',10,'images/products/black-shoulder-bag.jpg'),
(62,'Taupe','#A08776','One Size',10,'images/products/brown-shoulder-bag.jpg'),
(63,'Chocolate','#62463B','One Size',10,'images/products/chocobrown-shoulder-bag.jpg'),
(64,'Suede Brown','#735441','One Size',10,'images/products/seude-brown-shoulder-bag.jpg'),
(65,'Chocolate','#62463B','One Size',10,'images/products/cotton-tote.jpg'),
(66,'Camouflage','#72765B','One Size',10,'images/products/army-cotton-tote.jpg');

INSERT INTO product_images (product_id,image_url,sort_order) VALUES
(26,'images/products/black-top.jpg',0),
(26,'images/products/black-top1.jpg',1),
(27,'images/products/brown-top.jpg',0),
(27,'images/products/brown-top1.jpg',1),
(28,'images/products/striped-top.jpg',0),
(28,'images/products/striped-top1.jpg',1),
(29,'images/products/brown-set.jpg',0),
(29,'images/products/brown-set1.jpg',1),
(29,'images/products/brown-set3.jpg',2),
(29,'images/products/brown-set4.jpg',3),
(30,'images/products/black-bottoms.jpg',0),
(31,'images/products/choco-bottoms.jpg',0),
(32,'images/products/cream-bottoms.jpg',0),
(33,'images/products/Image 49.jpg',0),
(34,'images/products/charcoal-bottoms.jpg',0),
(35,'images/products/blue-shirt.jpg',0),
(36,'images/products/pink-shirt.jpg',0),
(37,'images/products/striped-blue-shirt.jpg',0),
(38,'images/products/black-coat.jpg',0),
(39,'images/products/choco-coat.jpg',0),
(39,'images/products/choco-coat1.jpg',1),
(40,'images/products/cream-coat.jpg',0),
(41,'images/products/brown-coat.jpg',0),
(42,'images/products/brown-highneck1.jpg',0),
(42,'images/products/brown-highneck.jpg',1),
(43,'images/products/grey-highneck.jpg',0),
(43,'images/products/grey-highneck1.jpg',1),
(44,'images/products/brown-fur.jpg',0),
(44,'images/products/brown-fur1.jpg',1),
(45,'images/products/grey-fur.jpg',0),
(46,'images/products/beige-baloonjacket.jpg',0),
(47,'images/products/choco-brown-baloonjacket.jpg',0),
(48,'images/products/deep-red-baloonjacket.jpg',0),
(49,'images/products/choco-jacket.jpg',0),
(50,'images/products/navy-jacket.jpg',0),
(51,'images/products/black-bow-flats.jpg',0),
(52,'images/products/silver-bow-flats.jpg',0),
(53,'images/products/black-flats.jpg',0),
(54,'images/products/brown-flats.jpg',0),
(55,'images/products/black-heels.jpg',0),
(56,'images/products/beige-heels.jpg',0),
(57,'images/products/khai-shoes.jpg',0),
(58,'images/products/pink-shoes.jpg',0),
(59,'images/products/black-bag.jpg',0),
(60,'images/products/navy-bag.jpg',0),
(61,'images/products/black-shoulder-bag.jpg',0),
(62,'images/products/brown-shoulder-bag.jpg',0),
(63,'images/products/chocobrown-shoulder-bag.jpg',0),
(64,'images/products/seude-brown-shoulder-bag.jpg',0),
(65,'images/products/cotton-tote.jpg',0),
(66,'images/products/army-cotton-tote.jpg',0);

COMMIT;

CREATE TABLE IF NOT EXISTS editorial_looks (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    image_url VARCHAR(255) NOT NULL,
    bundle_id INT NULL,
    sort_order INT NOT NULL,
    FOREIGN KEY (bundle_id)
        REFERENCES bundles(id)
        ON DELETE SET NULL
) ENGINE=InnoDB;

INSERT INTO editorial_looks
(id, title, image_url, bundle_id, sort_order)
VALUES
(1, 'The Next Chapter', 'images/selector/chapter.jpg', 2, 1),
(2, 'First Impressions', 'images/selector/impressions.jpg', 1, 2),
(3, 'Quiet Authority', 'images/selector/authority.jpg', 3, 3),
(4, 'The Chocolate Edit', 'images/selector/chocolate.jpg', NULL, 4),
(5, 'The Soft Statement', 'images/selector/statement.jpg', NULL, 5),
(6, 'The Modern Muse', 'images/selector/modern-muse.jpg', NULL, 6),
(7, 'Clean Lines', 'images/selector/clean-lines.jpg', NULL, 7),
(8, 'Off-Duty Chic', 'images/selector/off-duty.jpg', NULL, 8)
ON DUPLICATE KEY UPDATE
    title = VALUES(title),
    image_url = VALUES(image_url),
    bundle_id = VALUES(bundle_id),
    sort_order = VALUES(sort_order);