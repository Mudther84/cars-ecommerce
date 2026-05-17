CREATE DATABASE IF NOT EXISTS cars_ecommerce
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE cars_ecommerce;

CREATE TABLE IF NOT EXISTS admins (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    username    VARCHAR(50)  NOT NULL UNIQUE,
    email       VARCHAR(100) NOT NULL UNIQUE,
    password    VARCHAR(255) NOT NULL,
    full_name   VARCHAR(100) NOT NULL,
    avatar      VARCHAR(255) DEFAULT NULL,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_login  TIMESTAMP NULL,
    INDEX idx_admins_email   (email),
    INDEX idx_admins_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS cars (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    brand           VARCHAR(100) NOT NULL,
    model           VARCHAR(100) NOT NULL,
    year            INT          NOT NULL,
    color           VARCHAR(50)  NOT NULL,
    price           DECIMAL(12,2) NOT NULL,
    mileage         INT DEFAULT 0,
    fuel_type       ENUM('بنزين','ديزل','كهربائي','هجين') NOT NULL DEFAULT 'بنزين',
    transmission    ENUM('أوتوماتيك','يدوي') NOT NULL DEFAULT 'أوتوماتيك',
    status          ENUM('متاح','محجوز','مباع') NOT NULL DEFAULT 'متاح',
    image           VARCHAR(255) DEFAULT NULL,
    description     TEXT         DEFAULT NULL,
    vin             VARCHAR(50)  UNIQUE DEFAULT NULL,
    engine_size     VARCHAR(20)  DEFAULT NULL,
    doors           TINYINT      DEFAULT 4,
    seats           TINYINT      DEFAULT 5,
    is_featured     TINYINT(1)   DEFAULT 0,
    views_count     INT          DEFAULT 0,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_cars_status   (status),
    INDEX idx_cars_brand    (brand),
    INDEX idx_cars_model    (model),
    INDEX idx_cars_price    (price),
    INDEX idx_cars_year     (year),
    INDEX idx_cars_fuel     (fuel_type),
    INDEX idx_cars_featured (is_featured),
    INDEX idx_cars_created  (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS car_images (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    car_id      INT          NOT NULL,
    image_path  VARCHAR(255) NOT NULL,
    is_primary  TINYINT(1)   DEFAULT 0,
    sort_order  INT          DEFAULT 0,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (car_id) REFERENCES cars(id) ON DELETE CASCADE,
    INDEX idx_images_car (car_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS customers (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    full_name       VARCHAR(100) NOT NULL,
    email           VARCHAR(100) NOT NULL UNIQUE,
    password        VARCHAR(255) NOT NULL,
    phone           VARCHAR(20)  DEFAULT NULL,
    address         TEXT         DEFAULT NULL,
    city            VARCHAR(100) DEFAULT NULL,
    state           VARCHAR(100) DEFAULT NULL,
    avatar          VARCHAR(255) DEFAULT NULL,
    is_verified     TINYINT(1)   DEFAULT 0,
    verify_token    VARCHAR(100) DEFAULT NULL,
    reset_token     VARCHAR(100) DEFAULT NULL,
    status          ENUM('نشط','موقوف') DEFAULT 'نشط',
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_login      TIMESTAMP NULL,
    INDEX idx_customers_email  (email),
    INDEX idx_customers_phone  (phone),
    INDEX idx_customers_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS orders (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    order_number    VARCHAR(20)   NOT NULL UNIQUE,
    customer_id     INT           NOT NULL,
    car_id          INT           NOT NULL,
    order_type      ENUM('شراء','حجز') NOT NULL DEFAULT 'حجز',
    status          ENUM('انتظار','مؤكد','ملغي','مكتمل') NOT NULL DEFAULT 'انتظار',
    total_price     DECIMAL(12,2) NOT NULL,
    deposit_amount  DECIMAL(12,2) DEFAULT 0.00,
    notes           TEXT          DEFAULT NULL,
    customer_name   VARCHAR(100)  NOT NULL,
    customer_phone  VARCHAR(20)   NOT NULL,
    customer_email  VARCHAR(100)  NOT NULL,
    admin_notes     TEXT          DEFAULT NULL,
    confirmed_at    TIMESTAMP     NULL,
    completed_at    TIMESTAMP     NULL,
    created_at      TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE,
    FOREIGN KEY (car_id)      REFERENCES cars(id)      ON DELETE RESTRICT,
    INDEX idx_orders_customer (customer_id),
    INDEX idx_orders_car      (car_id),
    INDEX idx_orders_status   (status),
    INDEX idx_orders_number   (order_number),
    INDEX idx_orders_created  (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS cart (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT       NOT NULL,
    car_id      INT       NOT NULL,
    added_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE,
    FOREIGN KEY (car_id)      REFERENCES cars(id)      ON DELETE CASCADE,
    UNIQUE KEY uq_cart (customer_id, car_id),
    INDEX idx_cart_customer (customer_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS wishlist (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT       NOT NULL,
    car_id      INT       NOT NULL,
    added_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE,
    FOREIGN KEY (car_id)      REFERENCES cars(id)      ON DELETE CASCADE,
    UNIQUE KEY uq_wishlist (customer_id, car_id),
    INDEX idx_wishlist_customer (customer_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS reviews (
    id          INT       AUTO_INCREMENT PRIMARY KEY,
    car_id      INT       NOT NULL,
    customer_id INT       NOT NULL,
    rating      TINYINT   NOT NULL,
    comment     TEXT      DEFAULT NULL,
    is_approved TINYINT(1) DEFAULT 0,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_rating CHECK (rating BETWEEN 1 AND 5),
    FOREIGN KEY (car_id)      REFERENCES cars(id)      ON DELETE CASCADE,
    FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE,
    UNIQUE KEY uq_review (car_id, customer_id),
    INDEX idx_reviews_car      (car_id),
    INDEX idx_reviews_customer (customer_id),
    INDEX idx_reviews_approved (is_approved),
    INDEX idx_reviews_rating   (rating)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS activity_log (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    admin_id    INT          NOT NULL,
    action      VARCHAR(50)  NOT NULL,
    details     TEXT         DEFAULT NULL,
    ip_address  VARCHAR(45)  DEFAULT NULL,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (admin_id) REFERENCES admins(id) ON DELETE CASCADE,
    INDEX idx_log_admin   (admin_id),
    INDEX idx_log_action  (action),
    INDEX idx_log_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS site_settings (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    setting_key VARCHAR(100) NOT NULL UNIQUE,
    setting_val TEXT         DEFAULT NULL,
    updated_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_settings_key (setting_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO admins (username, email, password, full_name) VALUES
('admin', 'admin@carsstore.com',
 '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi',
 'مدير النظام');

INSERT INTO site_settings (setting_key, setting_val) VALUES
('site_name',      'معرض السيارات الوطني'),
('site_name_en',   'National Cars Showroom'),
('contact_phone',  '+249-123-456-789'),
('contact_email',  'info@carsstore.com'),
('address',        'الخرطوم، السودان'),
('currency',       'SDG'),
('currency_symbol','ج.س'),
('whatsapp',       '+249123456789'),
('about_text',     'معرض السيارات الوطني — وجهتك الأولى لشراء وحجز أفضل السيارات'),
('banner_title',   'اكتشف سيارتك المثالية'),
('banner_subtitle','أوسع تشكيلة من السيارات بأفضل الأسعار');

INSERT INTO cars
    (brand, model, year, color, price, mileage, fuel_type, transmission, status, description, is_featured, engine_size, doors, seats)
VALUES
('تويوتا',  'كامري',       2023, 'أبيض لؤلؤي',  9500000.00, 15000, 'بنزين', 'أوتوماتيك', 'متاح',   'سيارة فاخرة بحالة ممتازة، مجهزة بأحدث التقنيات ونظام صوتي متطور', 1, '2.5L', 4, 5),
('هوندا',   'أكورد',       2022, 'أسود معدني',   8800000.00, 22000, 'بنزين', 'أوتوماتيك', 'متاح',   'سيارة عائلية مريحة بتصميم أنيق وأداء متميز',                        1, '1.5T', 4, 5),
('BMW',      'X5',          2023, 'رمادي غرافيت', 25000000.00, 8000, 'بنزين', 'أوتوماتيك', 'متاح',   'SUV رياضي فاخر بتجهيزات استثنائية وأداء عالٍ',                       1, '3.0L', 4, 7),
('مرسيدس',  'C200',        2022, 'أبيض',         22000000.00,12000, 'بنزين', 'أوتوماتيك', 'محجوز',  'فخامة ألمانية بامتياز — تجهيز AMG كامل',                            0, '2.0T', 4, 5),
('كيا',     'سيراتو',      2023, 'أحمر',          6500000.00,  5000, 'بنزين', 'يدوي',      'متاح',   'اقتصادية في الاستهلاك، مثالية للمدينة',                              0, '1.6L', 4, 5),
('هيونداي', 'توسان',       2023, 'أزرق',         11000000.00, 18000, 'هجين',  'أوتوماتيك', 'متاح',  'SUV عائلي هجين بكفاءة وقود استثنائية',                               1, '1.6T', 4, 5),
('نيسان',   'باترول',      2022, 'أبيض',         30000000.00, 35000, 'بنزين', 'أوتوماتيك', 'متاح',  'ملك الطرق الوعرة — قوة وفخامة لا مثيل لهما',                        1, '5.6L', 4, 8),
('لكزس',    'LX600',       2023, 'ذهبي',         45000000.00,  5000, 'بنزين', 'أوتوماتيك', 'متاح',  'قمة الفخامة اليابانية — لمن يستحق الأفضل',                           1, '3.5T', 4, 7);
