CREATE TABLE IF NOT EXISTS order_bundle_pieces (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_bundle_id INT NOT NULL,
    product_name VARCHAR(100) NOT NULL,
    colour VARCHAR(50) NOT NULL,
    size VARCHAR(20) NOT NULL,
    quantity INT NOT NULL,
    FOREIGN KEY (order_bundle_id) REFERENCES order_bundles(id) ON DELETE CASCADE
) ENGINE=InnoDB;
