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
);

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
);