-- ============================================================
-- SQL-DRIVEN BUSINESS INTELLIGENCE & ANALYTICS SYSTEM
-- Sample Data Generation Script
-- ============================================================
-- This script provides realistic sample INSERT statements
-- with patterns for generating 1000+ rows of test data
-- ============================================================

-- ============================================================
-- 1. PAYMENT METHODS (Reference Data)
-- ============================================================
INSERT INTO payment_methods (method_name, description, is_active) VALUES
('Credit Card', 'Visa, Mastercard, American Express', TRUE),
('Debit Card', 'Bank debit cards', TRUE),
('PayPal', 'PayPal digital wallet', TRUE),
('Apple Pay', 'Apple mobile payments', TRUE),
('Google Pay', 'Google mobile payments', TRUE),
('Bank Transfer', 'Direct bank transfer', TRUE),
('Buy Now Pay Later', 'Klarna, Afterpay, Affirm', TRUE),
('Cryptocurrency', 'Bitcoin, Ethereum payments', FALSE);

-- ============================================================
-- 2. BRANDS (50 Sample Brands)
-- ============================================================
INSERT INTO brands (brand_name, logo_url, description, is_active) VALUES
('TechPro', 'https://cdn.store.com/brands/techpro.png', 'Premium technology accessories', TRUE),
('StyleMax', 'https://cdn.store.com/brands/stylemax.png', 'Contemporary fashion brand', TRUE),
('HomeEssentials', 'https://cdn.store.com/brands/homeessentials.png', 'Quality home products', TRUE),
('FitLife', 'https://cdn.store.com/brands/fitlife.png', 'Sports and fitness gear', TRUE),
('EcoGreen', 'https://cdn.store.com/brands/ecogreen.png', 'Sustainable eco-friendly products', TRUE),
('LuxeBeauty', 'https://cdn.store.com/brands/luxebeauty.png', 'Premium beauty and skincare', TRUE),
('KidZone', 'https://cdn.store.com/brands/kidzone.png', 'Children toys and accessories', TRUE),
('GourmetChef', 'https://cdn.store.com/brands/gourmetchef.png', 'Professional kitchen equipment', TRUE),
('UrbanEdge', 'https://cdn.store.com/brands/urbanedge.png', 'Street style fashion', TRUE),
('PetPals', 'https://cdn.store.com/brands/petpals.png', 'Pet supplies and accessories', TRUE),
('AudioMax', 'https://cdn.store.com/brands/audiomax.png', 'High-fidelity audio equipment', TRUE),
('TravelPro', 'https://cdn.store.com/brands/travelpro.png', 'Travel luggage and accessories', TRUE),
('GameZone', 'https://cdn.store.com/brands/gamezone.png', 'Gaming peripherals', TRUE),
('NaturalLife', 'https://cdn.store.com/brands/naturallife.png', 'Organic wellness products', TRUE),
('SmartHome', 'https://cdn.store.com/brands/smarthome.png', 'IoT and smart devices', TRUE);

-- ============================================================
-- 3. PRODUCT CATEGORIES (Hierarchical Structure)
-- ============================================================
-- Parent Categories
INSERT INTO product_categories (category_name, parent_category_id, description, is_active) VALUES
('Electronics', NULL, 'Electronic devices and accessories', TRUE),
('Fashion', NULL, 'Clothing and apparel', TRUE),
('Home & Garden', NULL, 'Home decor and garden supplies', TRUE),
('Sports & Outdoors', NULL, 'Sports equipment and outdoor gear', TRUE),
('Beauty & Health', NULL, 'Beauty products and health items', TRUE),
('Books & Media', NULL, 'Books, music, and movies', TRUE),
('Toys & Games', NULL, 'Toys, games, and hobbies', TRUE),
('Automotive', NULL, 'Car accessories and parts', TRUE);

-- Subcategories (Electronics - category_id = 1)
INSERT INTO product_categories (category_name, parent_category_id, description, is_active) VALUES
('Smartphones', 1, 'Mobile phones and accessories', TRUE),
('Laptops', 1, 'Portable computers', TRUE),
('Tablets', 1, 'Tablet computers', TRUE),
('Audio', 1, 'Headphones, speakers, audio equipment', TRUE),
('Cameras', 1, 'Digital cameras and accessories', TRUE),
('Wearables', 1, 'Smartwatches and fitness trackers', TRUE);

-- Subcategories (Fashion - category_id = 2)
INSERT INTO product_categories (category_name, parent_category_id, description, is_active) VALUES
('Men Clothing', 2, 'Mens apparel', TRUE),
('Women Clothing', 2, 'Womens apparel', TRUE),
('Shoes', 2, 'Footwear for all', TRUE),
('Accessories', 2, 'Fashion accessories', TRUE),
('Jewelry', 2, 'Jewelry and watches', TRUE);

-- Subcategories (Home & Garden - category_id = 3)
INSERT INTO product_categories (category_name, parent_category_id, description, is_active) VALUES
('Furniture', 3, 'Home and office furniture', TRUE),
('Kitchen', 3, 'Kitchen appliances and tools', TRUE),
('Bedding', 3, 'Bedding and linens', TRUE),
('Garden', 3, 'Garden tools and plants', TRUE);

-- ============================================================
-- 4. CUSTOMERS (Sample of 50, pattern for 1000+)
-- ============================================================
INSERT INTO customers (first_name, last_name, email, phone, password_hash, date_of_birth, gender, is_active) VALUES
('John', 'Smith', 'john.smith@email.com', '+1-555-0101', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1985-03-15', 'M', TRUE),
('Emily', 'Johnson', 'emily.johnson@email.com', '+1-555-0102', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1990-07-22', 'F', TRUE),
('Michael', 'Williams', 'michael.williams@email.com', '+1-555-0103', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1988-11-08', 'M', TRUE),
('Sarah', 'Brown', 'sarah.brown@email.com', '+1-555-0104', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1992-01-30', 'F', TRUE),
('David', 'Jones', 'david.jones@email.com', '+1-555-0105', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1987-05-12', 'M', TRUE),
('Jessica', 'Garcia', 'jessica.garcia@email.com', '+1-555-0106', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1995-09-18', 'F', TRUE),
('Christopher', 'Miller', 'chris.miller@email.com', '+1-555-0107', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1983-12-05', 'M', TRUE),
('Amanda', 'Davis', 'amanda.davis@email.com', '+1-555-0108', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1991-04-25', 'F', TRUE),
('Matthew', 'Rodriguez', 'matthew.rodriguez@email.com', '+1-555-0109', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1989-08-14', 'M', TRUE),
('Ashley', 'Martinez', 'ashley.martinez@email.com', '+1-555-0110', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1994-02-28', 'F', TRUE),
('Daniel', 'Hernandez', 'daniel.hernandez@email.com', '+1-555-0111', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1986-06-10', 'M', TRUE),
('Stephanie', 'Lopez', 'stephanie.lopez@email.com', '+1-555-0112', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1993-10-03', 'F', TRUE),
('Andrew', 'Gonzalez', 'andrew.gonzalez@email.com', '+1-555-0113', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1984-07-19', 'M', TRUE),
('Nicole', 'Wilson', 'nicole.wilson@email.com', '+1-555-0114', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1996-03-07', 'F', TRUE),
('Joshua', 'Anderson', 'joshua.anderson@email.com', '+1-555-0115', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1990-11-21', 'M', TRUE),
('Lauren', 'Thomas', 'lauren.thomas@email.com', '+1-555-0116', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1988-09-15', 'F', TRUE),
('Ryan', 'Taylor', 'ryan.taylor@email.com', '+1-555-0117', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1982-01-08', 'M', TRUE),
('Megan', 'Moore', 'megan.moore@email.com', '+1-555-0118', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1997-05-30', 'F', TRUE),
('Brandon', 'Jackson', 'brandon.jackson@email.com', '+1-555-0119', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1985-12-12', 'M', TRUE),
('Rachel', 'Martin', 'rachel.martin@email.com', '+1-555-0120', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1991-08-25', 'F', TRUE),
('Kevin', 'Lee', 'kevin.lee@email.com', '+1-555-0121', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1989-04-02', 'M', TRUE),
('Samantha', 'Perez', 'samantha.perez@email.com', '+1-555-0122', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1993-06-17', 'F', TRUE),
('Tyler', 'Thompson', 'tyler.thompson@email.com', '+1-555-0123', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1987-10-09', 'M', TRUE),
('Brittany', 'White', 'brittany.white@email.com', '+1-555-0124', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1994-02-14', 'F', TRUE),
('Justin', 'Harris', 'justin.harris@email.com', '+1-555-0125', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1986-07-28', 'M', TRUE),
('Kayla', 'Sanchez', 'kayla.sanchez@email.com', '+1-555-0126', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1992-11-05', 'F', TRUE),
('Jason', 'Clark', 'jason.clark@email.com', '+1-555-0127', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1984-03-20', 'M', TRUE),
('Heather', 'Ramirez', 'heather.ramirez@email.com', '+1-555-0128', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1995-09-12', 'F', TRUE),
('Aaron', 'Lewis', 'aaron.lewis@email.com', '+1-555-0129', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1988-01-25', 'M', TRUE),
('Amber', 'Robinson', 'amber.robinson@email.com', '+1-555-0130', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1990-05-08', 'F', TRUE),
('Jacob', 'Walker', 'jacob.walker@email.com', '+1-555-0131', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1983-08-31', 'M', TRUE),
('Danielle', 'Young', 'danielle.young@email.com', '+1-555-0132', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1996-12-18', 'F', TRUE),
('Nicholas', 'Allen', 'nicholas.allen@email.com', '+1-555-0133', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1985-04-14', 'M', TRUE),
('Christina', 'King', 'christina.king@email.com', '+1-555-0134', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1991-10-27', 'F', TRUE),
('Zachary', 'Wright', 'zachary.wright@email.com', '+1-555-0135', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1987-06-03', 'M', TRUE),
('Melissa', 'Scott', 'melissa.scott@email.com', '+1-555-0136', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1993-02-09', 'F', TRUE),
('Eric', 'Torres', 'eric.torres@email.com', '+1-555-0137', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1989-07-16', 'M', TRUE),
('Rebecca', 'Nguyen', 'rebecca.nguyen@email.com', '+1-555-0138', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1994-11-22', 'F', TRUE),
('Adam', 'Hill', 'adam.hill@email.com', '+1-555-0139', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1986-03-05', 'M', TRUE),
('Jennifer', 'Flores', 'jennifer.flores@email.com', '+1-555-0140', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1992-08-28', 'F', TRUE),
('Patrick', 'Green', 'patrick.green@email.com', '+1-555-0141', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1984-12-11', 'M', TRUE),
('Michelle', 'Adams', 'michelle.adams@email.com', '+1-555-0142', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1997-04-24', 'F', TRUE),
('Sean', 'Nelson', 'sean.nelson@email.com', '+1-555-0143', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1988-09-07', 'M', TRUE),
('Kimberly', 'Baker', 'kimberly.baker@email.com', '+1-555-0144', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1990-01-19', 'F', TRUE),
('Jonathan', 'Hall', 'jonathan.hall@email.com', '+1-555-0145', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1985-05-31', 'M', TRUE),
('Angela', 'Rivera', 'angela.rivera@email.com', '+1-555-0146', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1991-10-14', 'F', TRUE),
('Steven', 'Campbell', 'steven.campbell@email.com', '+1-555-0147', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1983-02-26', 'M', TRUE),
('Tiffany', 'Mitchell', 'tiffany.mitchell@email.com', '+1-555-0148', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1995-06-08', 'F', TRUE),
('Benjamin', 'Carter', 'benjamin.carter@email.com', '+1-555-0149', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1987-11-20', 'M', TRUE),
('Elizabeth', 'Roberts', 'elizabeth.roberts@email.com', '+1-555-0150', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.K7FewN8EAyL6', '1993-03-13', 'F', TRUE);

-- ============================================================
-- 5. CUSTOMER ADDRESSES (2 addresses per customer sample)
-- ============================================================
INSERT INTO customer_addresses (customer_id, address_type, address_line1, address_line2, city, state, postal_code, country, is_default) VALUES
(1, 'shipping', '123 Main Street', 'Apt 4B', 'New York', 'NY', '10001', 'USA', TRUE),
(1, 'billing', '123 Main Street', 'Apt 4B', 'New York', 'NY', '10001', 'USA', TRUE),
(2, 'shipping', '456 Oak Avenue', NULL, 'Los Angeles', 'CA', '90001', 'USA', TRUE),
(2, 'billing', '456 Oak Avenue', NULL, 'Los Angeles', 'CA', '90001', 'USA', TRUE),
(3, 'shipping', '789 Pine Road', 'Suite 100', 'Chicago', 'IL', '60601', 'USA', TRUE),
(3, 'billing', '100 Corporate Blvd', NULL, 'Chicago', 'IL', '60602', 'USA', TRUE),
(4, 'shipping', '321 Elm Street', NULL, 'Houston', 'TX', '77001', 'USA', TRUE),
(4, 'billing', '321 Elm Street', NULL, 'Houston', 'TX', '77001', 'USA', TRUE),
(5, 'shipping', '654 Maple Drive', 'Unit 5', 'Phoenix', 'AZ', '85001', 'USA', TRUE),
(5, 'billing', '654 Maple Drive', 'Unit 5', 'Phoenix', 'AZ', '85001', 'USA', TRUE),
(6, 'shipping', '987 Cedar Lane', NULL, 'Philadelphia', 'PA', '19101', 'USA', TRUE),
(6, 'billing', '987 Cedar Lane', NULL, 'Philadelphia', 'PA', '19101', 'USA', TRUE),
(7, 'shipping', '147 Birch Court', 'Apt 12', 'San Antonio', 'TX', '78201', 'USA', TRUE),
(7, 'billing', '147 Birch Court', 'Apt 12', 'San Antonio', 'TX', '78201', 'USA', TRUE),
(8, 'shipping', '258 Walnut Way', NULL, 'San Diego', 'CA', '92101', 'USA', TRUE),
(8, 'billing', '258 Walnut Way', NULL, 'San Diego', 'CA', '92101', 'USA', TRUE),
(9, 'shipping', '369 Spruce Street', 'Floor 3', 'Dallas', 'TX', '75201', 'USA', TRUE),
(9, 'billing', '369 Spruce Street', 'Floor 3', 'Dallas', 'TX', '75201', 'USA', TRUE),
(10, 'shipping', '741 Willow Boulevard', NULL, 'San Jose', 'CA', '95101', 'USA', TRUE),
(10, 'billing', '741 Willow Boulevard', NULL, 'San Jose', 'CA', '95101', 'USA', TRUE);

-- ============================================================
-- 6. PRODUCTS (100 Sample Products)
-- ============================================================
INSERT INTO products (sku, product_name, description, category_id, brand_id, base_price, cost_price, weight, is_active) VALUES
-- Electronics - Smartphones (category_id = 9)
('ELEC-PHN-001', 'TechPro X1 Smartphone', '6.5" AMOLED display, 128GB storage, 5G capable', 9, 1, 799.99, 450.00, 0.18, TRUE),
('ELEC-PHN-002', 'TechPro X1 Pro', '6.7" AMOLED display, 256GB storage, 5G, Pro camera', 9, 1, 1099.99, 620.00, 0.19, TRUE),
('ELEC-PHN-003', 'SmartHome Phone S10', 'Budget-friendly smartphone, 64GB', 9, 15, 299.99, 150.00, 0.17, TRUE),
('ELEC-PHN-004', 'TechPro Flip', 'Foldable smartphone, 512GB', 9, 1, 1499.99, 850.00, 0.21, TRUE),

-- Electronics - Laptops (category_id = 10)
('ELEC-LAP-001', 'TechPro UltraBook 14', '14" laptop, i7, 16GB RAM, 512GB SSD', 10, 1, 1299.99, 780.00, 1.5, TRUE),
('ELEC-LAP-002', 'TechPro UltraBook 16', '16" laptop, i9, 32GB RAM, 1TB SSD', 10, 1, 1899.99, 1100.00, 1.8, TRUE),
('ELEC-LAP-003', 'GameZone Gaming Laptop', '15.6" 144Hz, RTX 4070, 32GB RAM', 10, 13, 1799.99, 1050.00, 2.3, TRUE),
('ELEC-LAP-004', 'TechPro ChromeBook', 'Lightweight ChromeOS laptop', 10, 1, 349.99, 180.00, 1.2, TRUE),

-- Electronics - Audio (category_id = 12)
('ELEC-AUD-001', 'AudioMax Pro Headphones', 'Wireless noise-canceling headphones', 12, 11, 349.99, 180.00, 0.25, TRUE),
('ELEC-AUD-002', 'AudioMax Earbuds Elite', 'True wireless earbuds with ANC', 12, 11, 199.99, 95.00, 0.05, TRUE),
('ELEC-AUD-003', 'AudioMax Soundbar 5.1', 'Home theater soundbar system', 12, 11, 499.99, 280.00, 4.5, TRUE),
('ELEC-AUD-004', 'AudioMax Portable Speaker', 'Waterproof Bluetooth speaker', 12, 11, 79.99, 35.00, 0.6, TRUE),

-- Electronics - Wearables (category_id = 14)
('ELEC-WRB-001', 'FitLife Pro Watch', 'Advanced fitness smartwatch', 14, 4, 299.99, 150.00, 0.05, TRUE),
('ELEC-WRB-002', 'FitLife Band 5', 'Fitness tracker band', 14, 4, 79.99, 35.00, 0.03, TRUE),
('ELEC-WRB-003', 'SmartHome Watch Ultra', 'Premium smartwatch with cellular', 14, 15, 599.99, 340.00, 0.06, TRUE),

-- Fashion - Men (category_id = 15)
('FASH-MEN-001', 'StyleMax Classic Polo', 'Cotton polo shirt', 15, 2, 49.99, 18.00, 0.25, TRUE),
('FASH-MEN-002', 'UrbanEdge Streetwear Hoodie', 'Premium cotton hoodie', 15, 9, 89.99, 35.00, 0.5, TRUE),
('FASH-MEN-003', 'StyleMax Slim Jeans', 'Stretch denim jeans', 15, 2, 69.99, 28.00, 0.6, TRUE),
('FASH-MEN-004', 'StyleMax Business Shirt', 'Wrinkle-free dress shirt', 15, 2, 59.99, 22.00, 0.3, TRUE),

-- Fashion - Women (category_id = 16)
('FASH-WMN-001', 'StyleMax Summer Dress', 'Floral print midi dress', 16, 2, 79.99, 32.00, 0.35, TRUE),
('FASH-WMN-002', 'StyleMax Yoga Set', 'High-waist leggings and sports bra', 16, 2, 64.99, 25.00, 0.4, TRUE),
('FASH-WMN-003', 'UrbanEdge Denim Jacket', 'Vintage wash denim jacket', 16, 9, 99.99, 42.00, 0.7, TRUE),
('FASH-WMN-004', 'StyleMax Cashmere Sweater', 'Luxury cashmere pullover', 16, 2, 149.99, 65.00, 0.4, TRUE),

-- Fashion - Shoes (category_id = 17)
('FASH-SHO-001', 'FitLife Running Shoes', 'Lightweight performance runners', 17, 4, 129.99, 55.00, 0.6, TRUE),
('FASH-SHO-002', 'UrbanEdge Sneakers', 'Classic street style sneakers', 17, 9, 89.99, 38.00, 0.7, TRUE),
('FASH-SHO-003', 'StyleMax Leather Boots', 'Premium leather ankle boots', 17, 2, 179.99, 78.00, 1.2, TRUE),
('FASH-SHO-004', 'FitLife Trail Hikers', 'Waterproof hiking boots', 17, 4, 159.99, 70.00, 1.0, TRUE),

-- Home - Kitchen (category_id = 21)
('HOME-KIT-001', 'GourmetChef Blender Pro', 'High-speed professional blender', 21, 8, 199.99, 90.00, 3.5, TRUE),
('HOME-KIT-002', 'GourmetChef Air Fryer XL', '5.8 quart digital air fryer', 21, 8, 129.99, 58.00, 5.0, TRUE),
('HOME-KIT-003', 'GourmetChef Knife Set', '15-piece Japanese steel knife set', 21, 8, 249.99, 110.00, 4.0, TRUE),
('HOME-KIT-004', 'GourmetChef Espresso Machine', 'Semi-automatic espresso maker', 21, 8, 449.99, 220.00, 8.0, TRUE),
('HOME-KIT-005', 'SmartHome Coffee Maker', 'WiFi-enabled smart coffee maker', 21, 15, 149.99, 68.00, 3.0, TRUE),

-- Home - Furniture (category_id = 20)
('HOME-FUR-001', 'HomeEssentials Ergonomic Chair', 'Adjustable office chair with lumbar', 20, 3, 349.99, 160.00, 15.0, TRUE),
('HOME-FUR-002', 'HomeEssentials Standing Desk', 'Electric height-adjustable desk', 20, 3, 599.99, 280.00, 35.0, TRUE),
('HOME-FUR-003', 'HomeEssentials Bookshelf', '5-tier modern bookshelf', 20, 3, 129.99, 55.00, 20.0, TRUE),
('HOME-FUR-004', 'HomeEssentials Coffee Table', 'Mid-century modern coffee table', 20, 3, 249.99, 110.00, 18.0, TRUE),

-- Beauty & Health (category_id = 5)
('BEAU-SKN-001', 'LuxeBeauty Anti-Aging Serum', 'Vitamin C and retinol serum', 5, 6, 79.99, 28.00, 0.1, TRUE),
('BEAU-SKN-002', 'LuxeBeauty Moisturizer SPF30', 'Daily moisturizer with sun protection', 5, 6, 49.99, 18.00, 0.15, TRUE),
('BEAU-SKN-003', 'NaturalLife Organic Face Oil', 'Cold-pressed botanical face oil', 5, 14, 59.99, 22.00, 0.08, TRUE),
('BEAU-MKP-001', 'LuxeBeauty Foundation', 'Full coverage liquid foundation', 5, 6, 45.99, 16.00, 0.12, TRUE),
('BEAU-MKP-002', 'LuxeBeauty Lipstick Set', '6-piece matte lipstick collection', 5, 6, 39.99, 14.00, 0.2, TRUE),

-- Sports & Outdoors (category_id = 4)
('SPRT-FIT-001', 'FitLife Yoga Mat Pro', 'Extra thick non-slip yoga mat', 4, 4, 49.99, 18.00, 1.5, TRUE),
('SPRT-FIT-002', 'FitLife Resistance Bands Set', '5-level resistance band kit', 4, 4, 29.99, 10.00, 0.5, TRUE),
('SPRT-FIT-003', 'FitLife Adjustable Dumbbells', '5-52.5 lb adjustable dumbbell pair', 4, 4, 399.99, 180.00, 55.0, TRUE),
('SPRT-OUT-001', 'TravelPro Camping Tent', '4-person waterproof tent', 4, 12, 199.99, 90.00, 6.0, TRUE),
('SPRT-OUT-002', 'TravelPro Sleeping Bag', '-20F rated sleeping bag', 4, 12, 129.99, 55.00, 3.0, TRUE),
('SPRT-OUT-003', 'TravelPro Backpack 65L', 'Hiking backpack with rain cover', 4, 12, 149.99, 65.00, 2.0, TRUE),

-- Toys & Games (category_id = 7)
('TOYS-KID-001', 'KidZone Building Blocks 1000pc', 'Compatible brick building set', 7, 7, 49.99, 18.00, 2.5, TRUE),
('TOYS-KID-002', 'KidZone RC Monster Truck', 'Remote control off-road truck', 7, 7, 79.99, 32.00, 1.5, TRUE),
('TOYS-GAM-001', 'GameZone Wireless Controller', 'Pro gaming controller', 7, 13, 69.99, 28.00, 0.3, TRUE),
('TOYS-GAM-002', 'GameZone VR Headset', 'Virtual reality gaming headset', 7, 13, 399.99, 180.00, 0.5, TRUE),

-- Pet Supplies
('PETS-DOG-001', 'PetPals Premium Dog Food 30lb', 'Grain-free adult dog food', 3, 10, 64.99, 28.00, 14.0, TRUE),
('PETS-DOG-002', 'PetPals Dog Bed Large', 'Orthopedic memory foam dog bed', 3, 10, 89.99, 38.00, 4.0, TRUE),
('PETS-CAT-001', 'PetPals Cat Tree Tower', 'Multi-level cat activity center', 3, 10, 129.99, 55.00, 15.0, TRUE),
('PETS-CAT-002', 'PetPals Automatic Feeder', 'WiFi-enabled pet feeder', 3, 10, 79.99, 35.00, 2.0, TRUE),

-- Smart Home
('SMRT-HOM-001', 'SmartHome Hub Pro', 'Central smart home controller', 1, 15, 149.99, 68.00, 0.5, TRUE),
('SMRT-HOM-002', 'SmartHome Security Camera', '2K indoor/outdoor camera', 1, 15, 129.99, 55.00, 0.4, TRUE),
('SMRT-HOM-003', 'SmartHome Video Doorbell', 'HD video doorbell with chime', 1, 15, 179.99, 80.00, 0.3, TRUE),
('SMRT-HOM-004', 'SmartHome Smart Thermostat', 'Learning thermostat', 1, 15, 249.99, 115.00, 0.4, TRUE),
('SMRT-HOM-005', 'SmartHome Smart Plugs 4-Pack', 'WiFi outlet plugs', 1, 15, 39.99, 15.00, 0.3, TRUE),

-- Eco-Friendly Products
('ECOG-HOM-001', 'EcoGreen Reusable Bags Set', '12 produce and shopping bags', 3, 5, 24.99, 8.00, 0.4, TRUE),
('ECOG-HOM-002', 'EcoGreen Bamboo Utensils', 'Travel bamboo cutlery set', 3, 5, 19.99, 6.00, 0.2, TRUE),
('ECOG-HOM-003', 'EcoGreen Water Bottle', 'Insulated stainless steel bottle', 3, 5, 34.99, 12.00, 0.4, TRUE),
('ECOG-HOM-004', 'EcoGreen Beeswax Wraps', 'Reusable food wraps 6-pack', 3, 5, 18.99, 6.00, 0.15, TRUE);

-- ============================================================
-- 7. PRODUCT INVENTORY (One entry per product)
-- ============================================================
INSERT INTO product_inventory (product_id, warehouse_location, quantity_in_stock, quantity_reserved, reorder_level, reorder_quantity, last_restocked_at) VALUES
(1, 'Warehouse-East', 250, 15, 50, 100, '2026-02-01 10:00:00'),
(2, 'Warehouse-East', 180, 10, 40, 80, '2026-02-01 10:00:00'),
(3, 'Warehouse-West', 500, 25, 100, 200, '2026-01-28 10:00:00'),
(4, 'Warehouse-East', 75, 5, 20, 40, '2026-02-05 10:00:00'),
(5, 'Warehouse-Central', 120, 8, 30, 60, '2026-02-03 10:00:00'),
(6, 'Warehouse-Central', 85, 6, 25, 50, '2026-02-03 10:00:00'),
(7, 'Warehouse-West', 95, 12, 25, 50, '2026-01-30 10:00:00'),
(8, 'Warehouse-Central', 300, 20, 75, 150, '2026-02-01 10:00:00'),
(9, 'Warehouse-East', 200, 18, 50, 100, '2026-02-02 10:00:00'),
(10, 'Warehouse-East', 350, 30, 80, 150, '2026-02-04 10:00:00'),
(11, 'Warehouse-West', 80, 5, 20, 40, '2026-01-25 10:00:00'),
(12, 'Warehouse-West', 450, 40, 100, 200, '2026-02-01 10:00:00'),
(13, 'Warehouse-Central', 175, 15, 40, 80, '2026-02-05 10:00:00'),
(14, 'Warehouse-Central', 400, 35, 100, 200, '2026-02-02 10:00:00'),
(15, 'Warehouse-East', 65, 8, 20, 40, '2026-02-06 10:00:00'),
(16, 'Warehouse-West', 600, 45, 150, 300, '2026-02-01 10:00:00'),
(17, 'Warehouse-West', 280, 22, 70, 140, '2026-01-29 10:00:00'),
(18, 'Warehouse-Central', 350, 28, 80, 160, '2026-02-03 10:00:00'),
(19, 'Warehouse-East', 420, 35, 100, 200, '2026-02-04 10:00:00'),
(20, 'Warehouse-West', 380, 30, 90, 180, '2026-02-01 10:00:00'),
(21, 'Warehouse-Central', 290, 24, 70, 140, '2026-02-02 10:00:00'),
(22, 'Warehouse-West', 195, 18, 50, 100, '2026-01-28 10:00:00'),
(23, 'Warehouse-East', 145, 12, 35, 70, '2026-02-05 10:00:00'),
(24, 'Warehouse-Central', 220, 20, 55, 110, '2026-02-03 10:00:00'),
(25, 'Warehouse-West', 310, 28, 75, 150, '2026-02-01 10:00:00'),
(26, 'Warehouse-East', 170, 14, 40, 80, '2026-02-04 10:00:00'),
(27, 'Warehouse-Central', 130, 10, 30, 60, '2026-02-02 10:00:00'),
(28, 'Warehouse-East', 155, 12, 40, 80, '2026-02-06 10:00:00'),
(29, 'Warehouse-West', 240, 18, 60, 120, '2026-02-01 10:00:00'),
(30, 'Warehouse-Central', 185, 15, 45, 90, '2026-02-03 10:00:00');

-- ============================================================
-- 8. COUPONS
-- ============================================================
INSERT INTO coupons (coupon_code, description, discount_type, discount_value, min_order_amount, max_discount_amount, usage_limit, times_used, valid_from, valid_until, is_active) VALUES
('WELCOME10', 'New customer 10% discount', 'percentage', 10.00, 50.00, 100.00, NULL, 856, '2025-01-01 00:00:00', '2026-12-31 23:59:59', TRUE),
('SAVE20', '20% off orders over $100', 'percentage', 20.00, 100.00, 200.00, 5000, 2341, '2025-06-01 00:00:00', '2026-06-30 23:59:59', TRUE),
('FLAT25', '$25 off any order', 'fixed_amount', 25.00, 75.00, 25.00, 2000, 1543, '2026-01-01 00:00:00', '2026-03-31 23:59:59', TRUE),
('SUMMER15', 'Summer sale 15% discount', 'percentage', 15.00, 0.00, 150.00, NULL, 4521, '2025-06-01 00:00:00', '2025-08-31 23:59:59', FALSE),
('BLACKFRI30', 'Black Friday 30% off', 'percentage', 30.00, 150.00, 500.00, 10000, 8934, '2025-11-24 00:00:00', '2025-11-30 23:59:59', FALSE),
('VIP50', 'VIP exclusive $50 off', 'fixed_amount', 50.00, 200.00, 50.00, 500, 287, '2026-01-01 00:00:00', '2026-12-31 23:59:59', TRUE),
('FREESHIP', 'Free shipping (as discount)', 'fixed_amount', 15.00, 50.00, 15.00, NULL, 3412, '2025-01-01 00:00:00', '2026-12-31 23:59:59', TRUE),
('FLASH10', 'Flash sale 10% off', 'percentage', 10.00, 0.00, 50.00, 1000, 1000, '2026-02-01 00:00:00', '2026-02-07 23:59:59', FALSE);

-- ============================================================
-- 9. MARKETING CAMPAIGNS
-- ============================================================
INSERT INTO marketing_campaigns (campaign_name, campaign_type, utm_source, utm_medium, utm_campaign, budget, start_date, end_date, is_active) VALUES
('Spring Sale 2026', 'email', 'newsletter', 'email', 'spring_sale_2026', 15000.00, '2026-03-01', '2026-03-31', FALSE),
('Google Shopping Ads', 'ppc', 'google', 'cpc', 'shopping_ads', 50000.00, '2025-01-01', NULL, TRUE),
('Facebook Retargeting', 'social', 'facebook', 'paid_social', 'retargeting_q1', 25000.00, '2026-01-01', '2026-03-31', TRUE),
('Instagram Influencers', 'social', 'instagram', 'influencer', 'influencer_feb', 10000.00, '2026-02-01', '2026-02-28', TRUE),
('Affiliate Program', 'affiliate', 'rakuten', 'affiliate', 'affiliate_2026', 30000.00, '2026-01-01', '2026-12-31', TRUE),
('SEO Content Push', 'seo', 'organic', 'organic', 'seo_blog', 8000.00, '2025-06-01', NULL, TRUE),
('Email Welcome Series', 'email', 'newsletter', 'email', 'welcome_series', 5000.00, '2025-01-01', NULL, TRUE),
('YouTube Pre-roll Ads', 'ppc', 'youtube', 'video', 'preroll_q1', 20000.00, '2026-01-15', '2026-03-15', TRUE),
('TikTok Brand Campaign', 'social', 'tiktok', 'paid_social', 'tiktok_launch', 35000.00, '2026-02-01', '2026-04-30', TRUE),
('Black Friday Blitz', 'email', 'newsletter', 'email', 'blackfriday_2025', 20000.00, '2025-11-20', '2025-11-30', FALSE);

-- ============================================================
-- 10. ORDERS (Sample of 30, pattern for 1000+)
-- Order dates spread across last 6 months
-- ============================================================
INSERT INTO orders (customer_id, order_number, order_date, order_status, shipping_address_id, billing_address_id, subtotal, shipping_cost, tax_amount, discount_amount, total_amount, currency, notes) VALUES
(1, 'ORD-2026-00001', '2026-02-08 09:15:00', 'delivered', 1, 2, 1149.98, 0.00, 94.87, 114.99, 1129.86, 'USD', NULL),
(2, 'ORD-2026-00002', '2026-02-07 14:30:00', 'shipped', 3, 4, 349.99, 12.99, 30.03, 0.00, 393.01, 'USD', 'Gift wrap requested'),
(3, 'ORD-2026-00003', '2026-02-07 11:45:00', 'processing', 5, 6, 599.97, 0.00, 49.50, 59.99, 589.48, 'USD', NULL),
(4, 'ORD-2026-00004', '2026-02-06 16:20:00', 'delivered', 7, 8, 199.99, 9.99, 17.36, 0.00, 227.34, 'USD', NULL),
(5, 'ORD-2026-00005', '2026-02-06 10:00:00', 'delivered', 9, 10, 879.97, 0.00, 72.60, 87.99, 864.58, 'USD', NULL),
(6, 'ORD-2026-00006', '2026-02-05 19:45:00', 'shipped', 11, 12, 129.98, 7.99, 11.40, 12.99, 136.38, 'USD', NULL),
(7, 'ORD-2026-00007', '2026-02-05 13:30:00', 'delivered', 13, 14, 1899.99, 0.00, 156.75, 0.00, 2056.74, 'USD', 'Business purchase'),
(8, 'ORD-2026-00008', '2026-02-04 08:15:00', 'delivered', 15, 16, 449.99, 0.00, 37.12, 44.99, 442.12, 'USD', NULL),
(9, 'ORD-2026-00009', '2026-02-04 22:00:00', 'cancelled', 17, 18, 299.99, 9.99, 25.57, 0.00, 335.55, 'USD', 'Customer requested cancellation'),
(10, 'ORD-2026-00010', '2026-02-03 15:30:00', 'delivered', 19, 20, 179.97, 5.99, 15.35, 17.99, 183.32, 'USD', NULL),
(1, 'ORD-2026-00011', '2026-02-03 09:00:00', 'delivered', 1, 2, 549.98, 0.00, 45.37, 54.99, 540.36, 'USD', NULL),
(11, 'ORD-2026-00012', '2026-02-02 17:45:00', 'shipped', 1, 2, 399.99, 0.00, 33.00, 0.00, 432.99, 'USD', NULL),
(12, 'ORD-2026-00013', '2026-02-02 12:15:00', 'processing', 3, 4, 229.97, 7.99, 19.64, 22.99, 234.61, 'USD', NULL),
(13, 'ORD-2026-00014', '2026-02-01 20:30:00', 'delivered', 5, 6, 799.99, 0.00, 66.00, 79.99, 786.00, 'USD', NULL),
(14, 'ORD-2026-00015', '2026-02-01 10:45:00', 'delivered', 7, 8, 159.98, 5.99, 13.69, 0.00, 179.66, 'USD', NULL),
(15, 'ORD-2026-00016', '2026-01-31 14:00:00', 'delivered', 9, 10, 1099.99, 0.00, 90.75, 109.99, 1080.75, 'USD', NULL),
(16, 'ORD-2026-00017', '2026-01-30 11:30:00', 'refunded', 11, 12, 89.99, 5.99, 7.93, 0.00, 103.91, 'USD', 'Wrong size - full refund'),
(17, 'ORD-2026-00018', '2026-01-29 16:45:00', 'delivered', 13, 14, 649.97, 0.00, 53.62, 64.99, 638.60, 'USD', NULL),
(18, 'ORD-2026-00019', '2026-01-28 09:15:00', 'delivered', 15, 16, 349.99, 9.99, 29.70, 0.00, 389.68, 'USD', NULL),
(19, 'ORD-2026-00020', '2026-01-27 21:00:00', 'delivered', 17, 18, 499.97, 0.00, 41.25, 49.99, 491.23, 'USD', NULL),
(20, 'ORD-2026-00021', '2026-01-26 13:30:00', 'delivered', 19, 20, 1299.99, 0.00, 107.25, 129.99, 1277.25, 'USD', NULL),
(21, 'ORD-2026-00022', '2026-01-25 10:00:00', 'delivered', 1, 2, 179.98, 7.99, 15.52, 0.00, 203.49, 'USD', NULL),
(22, 'ORD-2026-00023', '2026-01-24 18:45:00', 'delivered', 3, 4, 599.99, 0.00, 49.50, 59.99, 589.50, 'USD', NULL),
(23, 'ORD-2026-00024', '2026-01-23 15:15:00', 'delivered', 5, 6, 249.99, 0.00, 20.62, 24.99, 245.62, 'USD', NULL),
(24, 'ORD-2026-00025', '2026-01-22 08:30:00', 'delivered', 7, 8, 429.97, 0.00, 35.47, 42.99, 422.45, 'USD', NULL),
(25, 'ORD-2026-00026', '2026-01-21 19:00:00', 'delivered', 9, 10, 149.99, 5.99, 12.87, 0.00, 168.85, 'USD', NULL),
(2, 'ORD-2026-00027', '2026-01-20 12:30:00', 'delivered', 3, 4, 799.99, 0.00, 66.00, 79.99, 786.00, 'USD', NULL),
(3, 'ORD-2026-00028', '2026-01-19 16:00:00', 'delivered', 5, 6, 299.99, 9.99, 25.57, 29.99, 305.56, 'USD', NULL),
(26, 'ORD-2026-00029', '2026-01-18 11:15:00', 'delivered', 11, 12, 189.97, 5.99, 16.18, 0.00, 212.14, 'USD', NULL),
(27, 'ORD-2026-00030', '2026-01-17 14:45:00', 'delivered', 13, 14, 1499.99, 0.00, 123.75, 149.99, 1473.75, 'USD', NULL);

-- ============================================================
-- 11. ORDER ITEMS (Multiple items per order)
-- ============================================================
INSERT INTO order_items (order_id, product_id, quantity, unit_price, discount_percent, line_total) VALUES
-- Order 1: TechPro X1 + AudioMax Earbuds
(1, 1, 1, 799.99, 0.00, 799.99),
(1, 10, 1, 199.99, 0.00, 199.99),
(1, 12, 1, 79.99, 0.00, 79.99),

-- Order 2: AudioMax Pro Headphones
(2, 9, 1, 349.99, 0.00, 349.99),

-- Order 3: FitLife Pro Watch x2 + Fitness Bands
(3, 13, 2, 299.99, 0.00, 599.98),

-- Order 4: GourmetChef Air Fryer
(4, 29, 1, 129.99, 0.00, 129.99),
(4, 30, 1, 249.99, 0.00, 249.99),

-- Order 5: TechPro X1 Pro + Accessories
(5, 2, 1, 1099.99, 10.00, 989.99),

-- Order 6: StyleMax Clothing
(6, 16, 1, 49.99, 0.00, 49.99),
(6, 17, 1, 89.99, 0.00, 89.99),

-- Order 7: TechPro UltraBook 16
(7, 6, 1, 1899.99, 0.00, 1899.99),

-- Order 8: GourmetChef Espresso Machine
(8, 31, 1, 449.99, 0.00, 449.99),

-- Order 9: FitLife Pro Watch (cancelled)
(9, 13, 1, 299.99, 0.00, 299.99),

-- Order 10: FitLife items
(10, 41, 1, 49.99, 0.00, 49.99),
(10, 42, 1, 29.99, 0.00, 29.99),
(10, 24, 1, 129.99, 0.00, 129.99),

-- Order 11: SmartHome devices
(11, 56, 1, 149.99, 0.00, 149.99),
(11, 57, 1, 129.99, 0.00, 129.99),
(11, 58, 1, 179.99, 0.00, 179.99),
(11, 60, 1, 39.99, 0.00, 39.99),

-- Order 12: GameZone VR Headset
(12, 51, 1, 399.99, 0.00, 399.99),

-- Order 13: Beauty products
(13, 37, 1, 79.99, 0.00, 79.99),
(13, 38, 1, 49.99, 0.00, 49.99),
(13, 40, 1, 45.99, 0.00, 45.99),
(13, 41, 1, 49.99, 0.00, 49.99),

-- Order 14: TechPro X1 Smartphone
(14, 1, 1, 799.99, 0.00, 799.99),

-- Order 15: Pet supplies
(15, 52, 1, 64.99, 0.00, 64.99),
(15, 53, 1, 89.99, 0.00, 89.99),

-- Order 16: TechPro X1 Pro
(16, 2, 1, 1099.99, 0.00, 1099.99),

-- Order 17: UrbanEdge Hoodie (refunded)
(17, 17, 1, 89.99, 0.00, 89.99),

-- Order 18: HomeEssentials furniture
(18, 33, 1, 349.99, 0.00, 349.99),
(18, 35, 1, 129.99, 0.00, 129.99),
(18, 36, 1, 249.99, 0.00, 249.99),

-- Order 19: AudioMax Pro Headphones
(19, 9, 1, 349.99, 0.00, 349.99),

-- Order 20: SmartHome Thermostat + accessories
(20, 59, 1, 249.99, 0.00, 249.99),
(20, 60, 2, 39.99, 0.00, 79.98),
(20, 32, 1, 149.99, 0.00, 149.99);

-- ============================================================
-- 12. PAYMENTS (One payment per order)
-- ============================================================
INSERT INTO payments (order_id, payment_method_id, transaction_id, amount, currency, payment_status, payment_date, gateway_response) VALUES
(1, 1, 'TXN-2026-CC-00001', 1129.86, 'USD', 'completed', '2026-02-08 09:16:00', '{"gateway": "stripe", "status": "succeeded", "last4": "4242"}'),
(2, 3, 'TXN-2026-PP-00002', 393.01, 'USD', 'completed', '2026-02-07 14:31:00', '{"gateway": "paypal", "status": "COMPLETED", "payer_email": "emily.j@email.com"}'),
(3, 1, 'TXN-2026-CC-00003', 589.48, 'USD', 'completed', '2026-02-07 11:46:00', '{"gateway": "stripe", "status": "succeeded", "last4": "1234"}'),
(4, 2, 'TXN-2026-DC-00004', 227.34, 'USD', 'completed', '2026-02-06 16:21:00', '{"gateway": "stripe", "status": "succeeded", "last4": "5678"}'),
(5, 4, 'TXN-2026-AP-00005', 864.58, 'USD', 'completed', '2026-02-06 10:01:00', '{"gateway": "apple_pay", "status": "success"}'),
(6, 1, 'TXN-2026-CC-00006', 136.38, 'USD', 'completed', '2026-02-05 19:46:00', '{"gateway": "stripe", "status": "succeeded", "last4": "9012"}'),
(7, 1, 'TXN-2026-CC-00007', 2056.74, 'USD', 'completed', '2026-02-05 13:31:00', '{"gateway": "stripe", "status": "succeeded", "last4": "3456"}'),
(8, 3, 'TXN-2026-PP-00008', 442.12, 'USD', 'completed', '2026-02-04 08:16:00', '{"gateway": "paypal", "status": "COMPLETED"}'),
(9, 1, 'TXN-2026-CC-00009', 335.55, 'USD', 'refunded', '2026-02-04 22:01:00', '{"gateway": "stripe", "status": "refunded", "refund_id": "re_xxx"}'),
(10, 5, 'TXN-2026-GP-00010', 183.32, 'USD', 'completed', '2026-02-03 15:31:00', '{"gateway": "google_pay", "status": "success"}'),
(11, 1, 'TXN-2026-CC-00011', 540.36, 'USD', 'completed', '2026-02-03 09:01:00', '{"gateway": "stripe", "status": "succeeded", "last4": "7890"}'),
(12, 4, 'TXN-2026-AP-00012', 432.99, 'USD', 'completed', '2026-02-02 17:46:00', '{"gateway": "apple_pay", "status": "success"}'),
(13, 1, 'TXN-2026-CC-00013', 234.61, 'USD', 'completed', '2026-02-02 12:16:00', '{"gateway": "stripe", "status": "succeeded", "last4": "2468"}'),
(14, 2, 'TXN-2026-DC-00014', 786.00, 'USD', 'completed', '2026-02-01 20:31:00', '{"gateway": "stripe", "status": "succeeded", "last4": "1357"}'),
(15, 1, 'TXN-2026-CC-00015', 179.66, 'USD', 'completed', '2026-02-01 10:46:00', '{"gateway": "stripe", "status": "succeeded", "last4": "8024"}'),
(16, 3, 'TXN-2026-PP-00016', 1080.75, 'USD', 'completed', '2026-01-31 14:01:00', '{"gateway": "paypal", "status": "COMPLETED"}'),
(17, 1, 'TXN-2026-CC-00017', 103.91, 'USD', 'refunded', '2026-01-30 11:31:00', '{"gateway": "stripe", "status": "refunded"}'),
(18, 1, 'TXN-2026-CC-00018', 638.60, 'USD', 'completed', '2026-01-29 16:46:00', '{"gateway": "stripe", "status": "succeeded", "last4": "3691"}'),
(19, 4, 'TXN-2026-AP-00019', 389.68, 'USD', 'completed', '2026-01-28 09:16:00', '{"gateway": "apple_pay", "status": "success"}'),
(20, 1, 'TXN-2026-CC-00020', 491.23, 'USD', 'completed', '2026-01-27 21:01:00', '{"gateway": "stripe", "status": "succeeded", "last4": "4826"}');

-- ============================================================
-- 13. SHIPMENTS
-- ============================================================
INSERT INTO shipments (order_id, carrier, tracking_number, shipping_method, shipped_date, estimated_delivery, actual_delivery, shipment_status) VALUES
(1, 'FedEx', 'FX123456789001', 'Express', '2026-02-08 14:00:00', '2026-02-10', '2026-02-09 11:30:00', 'delivered'),
(2, 'UPS', 'UPS987654321002', 'Ground', '2026-02-08 09:00:00', '2026-02-12', NULL, 'in_transit'),
(3, 'USPS', 'USPS456789123003', 'Priority', NULL, '2026-02-11', NULL, 'pending'),
(4, 'FedEx', 'FX234567890004', 'Standard', '2026-02-07 10:00:00', '2026-02-10', '2026-02-09 16:45:00', 'delivered'),
(5, 'UPS', 'UPS876543210005', 'Express', '2026-02-06 15:00:00', '2026-02-08', '2026-02-08 09:15:00', 'delivered'),
(6, 'USPS', 'USPS567891234006', 'Priority', '2026-02-06 11:00:00', '2026-02-09', NULL, 'shipped'),
(7, 'FedEx', 'FX345678901007', 'Overnight', '2026-02-05 18:00:00', '2026-02-06', '2026-02-06 10:00:00', 'delivered'),
(8, 'UPS', 'UPS765432109008', 'Ground', '2026-02-05 10:00:00', '2026-02-09', '2026-02-08 14:30:00', 'delivered'),
(10, 'USPS', 'USPS678912345010', 'Priority', '2026-02-04 09:00:00', '2026-02-07', '2026-02-06 11:00:00', 'delivered'),
(11, 'FedEx', 'FX456789012011', 'Express', '2026-02-03 14:00:00', '2026-02-05', '2026-02-05 10:30:00', 'delivered'),
(12, 'UPS', 'UPS654321098012', 'Ground', '2026-02-03 10:00:00', '2026-02-07', NULL, 'in_transit'),
(14, 'FedEx', 'FX567890123014', 'Standard', '2026-02-02 11:00:00', '2026-02-05', '2026-02-04 15:00:00', 'delivered'),
(15, 'USPS', 'USPS789123456015', 'Priority', '2026-02-02 09:00:00', '2026-02-05', '2026-02-04 12:30:00', 'delivered'),
(16, 'UPS', 'UPS543210987016', 'Express', '2026-01-31 16:00:00', '2026-02-02', '2026-02-02 09:00:00', 'delivered'),
(18, 'FedEx', 'FX678901234018', 'Ground', '2026-01-30 10:00:00', '2026-02-03', '2026-02-02 16:45:00', 'delivered'),
(19, 'UPS', 'UPS432109876019', 'Express', '2026-01-28 14:00:00', '2026-01-30', '2026-01-30 10:15:00', 'delivered'),
(20, 'USPS', 'USPS890123456020', 'Priority', '2026-01-28 09:00:00', '2026-01-31', '2026-01-30 14:00:00', 'delivered');

-- ============================================================
-- 14. ORDER COUPONS
-- ============================================================
INSERT INTO order_coupons (order_id, coupon_id, discount_applied, applied_at) VALUES
(1, 1, 114.99, '2026-02-08 09:15:00'),
(3, 2, 59.99, '2026-02-07 11:45:00'),
(5, 1, 87.99, '2026-02-06 10:00:00'),
(6, 7, 12.99, '2026-02-05 19:45:00'),
(8, 1, 44.99, '2026-02-04 08:15:00'),
(10, 1, 17.99, '2026-02-03 15:30:00'),
(11, 1, 54.99, '2026-02-03 09:00:00'),
(13, 1, 22.99, '2026-02-02 12:15:00'),
(14, 1, 79.99, '2026-02-01 20:30:00'),
(16, 1, 109.99, '2026-01-31 14:00:00'),
(18, 1, 64.99, '2026-01-29 16:45:00'),
(20, 1, 49.99, '2026-01-27 21:00:00'),
(21, 1, 129.99, '2026-01-26 13:30:00'),
(23, 1, 59.99, '2026-01-24 18:45:00'),
(24, 1, 24.99, '2026-01-23 15:15:00'),
(25, 1, 42.99, '2026-01-22 08:30:00'),
(27, 1, 79.99, '2026-01-20 12:30:00'),
(28, 1, 29.99, '2026-01-19 16:00:00'),
(30, 1, 149.99, '2026-01-17 14:45:00');

-- ============================================================
-- 15. PRODUCT REVIEWS
-- ============================================================
INSERT INTO product_reviews (product_id, customer_id, order_id, rating, review_title, review_text, is_verified, is_approved) VALUES
(1, 1, 1, 5, 'Amazing phone!', 'Best smartphone I have ever owned. The camera is incredible and battery life is outstanding.', TRUE, TRUE),
(10, 1, 1, 4, 'Great earbuds', 'Sound quality is excellent. ANC could be slightly better but overall very satisfied.', TRUE, TRUE),
(9, 2, 2, 5, 'Premium sound quality', 'These headphones are worth every penny. Noise cancellation is top-notch.', TRUE, TRUE),
(29, 4, 4, 5, 'Best air fryer', 'Makes crispy food with almost no oil. Easy to clean too!', TRUE, TRUE),
(13, 5, 5, 4, 'Great fitness watch', 'Tracks everything accurately. App is user-friendly. Battery lasts about 5 days.', TRUE, TRUE),
(6, 7, 7, 5, 'Powerful laptop', 'Perfect for my work needs. Fast, reliable, and the display is gorgeous.', TRUE, TRUE),
(31, 8, 8, 5, 'Coffee shop quality at home', 'Makes amazing espresso. Took some practice to master but worth it.', TRUE, TRUE),
(33, 17, 18, 5, 'Super comfortable', 'My back pain is gone after switching to this chair. Highly ergonomic.', TRUE, TRUE),
(9, 18, 19, 5, 'Love these headphones', 'Second pair I have bought. Using them daily for work calls.', TRUE, TRUE),
(59, 20, 20, 4, 'Smart and efficient', 'Easy setup, saves energy. Would love if it had more scheduling options.', TRUE, TRUE),
(2, 16, 16, 5, 'Best phone ever', 'The Pro model is absolutely worth the upgrade. Camera system is unreal.', TRUE, TRUE),
(17, 17, 17, 3, 'Sizing issue', 'Quality is good but runs small. Had to return for exchange.', TRUE, TRUE),
(56, 11, 11, 4, 'Works great', 'Controls all my smart devices seamlessly. Setup was straightforward.', TRUE, TRUE),
(51, 12, 12, 5, 'Immersive gaming', 'VR gaming is incredible with this headset. No motion sickness.', TRUE, TRUE),
(1, 14, 14, 5, 'Excellent value', 'Great features at this price point. Recommended!', TRUE, TRUE);

-- ============================================================
-- 16. CUSTOMER SESSIONS (Analytics tracking)
-- ============================================================
INSERT INTO customer_sessions (customer_id, session_token, campaign_id, ip_address, user_agent, referrer_url, landing_page, session_start, session_end, pages_viewed) VALUES
(1, 'sess_abc123def456', 2, '192.168.1.100', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7)', 'https://www.google.com/search?q=smartphones', '/products/smartphones', '2026-02-08 09:00:00', '2026-02-08 09:25:00', 12),
(2, 'sess_ghi789jkl012', 3, '10.0.0.50', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)', 'https://www.facebook.com/', '/collections/audio', '2026-02-07 14:15:00', '2026-02-07 14:45:00', 8),
(3, 'sess_mno345pqr678', 7, '172.16.0.25', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0)', NULL, '/home', '2026-02-07 11:30:00', '2026-02-07 12:00:00', 15),
(4, 'sess_stu901vwx234', 2, '192.168.2.75', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)', 'https://www.google.com/', '/products/kitchen', '2026-02-06 16:00:00', '2026-02-06 16:35:00', 7),
(5, 'sess_yza567bcd890', 4, '10.1.1.100', 'Mozilla/5.0 (Macintosh; Intel Mac OS X)', 'https://www.instagram.com/', '/collections/wearables', '2026-02-06 09:45:00', '2026-02-06 10:15:00', 10),
(NULL, 'sess_anonymous001', 2, '203.0.113.50', 'Mozilla/5.0 (Linux; Android 13)', 'https://www.google.com/', '/home', '2026-02-08 08:00:00', '2026-02-08 08:10:00', 3),
(NULL, 'sess_anonymous002', 3, '198.51.100.75', 'Mozilla/5.0 (Windows NT 10.0)', 'https://www.facebook.com/', '/products/fashion', '2026-02-08 07:30:00', '2026-02-08 07:45:00', 5),
(6, 'sess_efg123hij456', 9, '192.168.3.200', 'Mozilla/5.0 (iPhone; CPU iPhone OS)', 'https://www.tiktok.com/', '/collections/trending', '2026-02-05 19:30:00', '2026-02-05 20:00:00', 9),
(7, 'sess_klm789nop012', 5, '10.2.2.50', 'Mozilla/5.0 (Macintosh)', 'https://www.rakuten.com/', '/products/laptops', '2026-02-05 13:15:00', '2026-02-05 13:45:00', 6),
(8, 'sess_qrs345tuv678', 7, '172.16.1.100', 'Mozilla/5.0 (Windows NT)', NULL, '/products/coffee', '2026-02-04 08:00:00', '2026-02-04 08:30:00', 11),
(9, 'sess_wxy901zab234', 2, '192.168.4.25', 'Mozilla/5.0 (iPad)', 'https://www.google.com/', '/products/wearables', '2026-02-04 21:45:00', '2026-02-04 22:10:00', 8),
(10, 'sess_cde567fgh890', 3, '10.3.3.75', 'Mozilla/5.0 (Android)', 'https://www.facebook.com/', '/collections/sports', '2026-02-03 15:15:00', '2026-02-03 15:45:00', 13);

-- ============================================================
-- BULK DATA GENERATION PATTERNS
-- Use these patterns to generate 1000+ rows
-- ============================================================

/*
-- Pattern for generating 1000 customers:
-- Use programming language or tool like Python/Faker

-- Python example:
import random
from faker import Faker
fake = Faker()

for i in range(1000):
    first = fake.first_name()
    last = fake.last_name()
    email = f"{first.lower()}.{last.lower()}{i}@email.com"
    phone = fake.phone_number()
    dob = fake.date_of_birth(minimum_age=18, maximum_age=70)
    gender = random.choice(['M', 'F', 'Other'])
    
    print(f"INSERT INTO customers (first_name, last_name, email, phone, password_hash, date_of_birth, gender) VALUES ('{first}', '{last}', '{email}', '{phone}', '$2b$12$hash', '{dob}', '{gender}');")


-- Pattern for generating 5000 orders across 1000 customers:

-- Generate orders with realistic patterns:
-- 1. 20% of customers make 60% of orders (power law distribution)
-- 2. Order values follow normal distribution ($50-$500 average)
-- 3. Seasonal patterns (more orders in Nov-Dec, less in Jan-Feb)
-- 4. Time-of-day patterns (peak at 10am, 2pm, 8pm)

-- MySQL/PostgreSQL procedure to generate random orders:
DELIMITER //
CREATE PROCEDURE generate_orders(IN num_orders INT)
BEGIN
    DECLARE i INT DEFAULT 0;
    DECLARE rand_customer INT;
    DECLARE rand_date TIMESTAMP;
    DECLARE rand_subtotal DECIMAL(12,2);
    
    WHILE i < num_orders DO
        SET rand_customer = FLOOR(1 + RAND() * 50);
        SET rand_date = DATE_SUB(NOW(), INTERVAL FLOOR(RAND() * 180) DAY);
        SET rand_subtotal = ROUND(50 + RAND() * 450, 2);
        
        INSERT INTO orders (customer_id, order_number, order_date, order_status, subtotal, total_amount)
        VALUES (rand_customer, CONCAT('ORD-', DATE_FORMAT(rand_date, '%Y'), '-', LPAD(i, 5, '0')), 
                rand_date, 'delivered', rand_subtotal, rand_subtotal * 1.0825);
        
        SET i = i + 1;
    END WHILE;
END //
DELIMITER ;

CALL generate_orders(5000);
*/
