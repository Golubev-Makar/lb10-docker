CREATE TABLE customers (
    customer_id      SERIAL PRIMARY KEY,
    name             VARCHAR(100) NOT NULL,
    email            VARCHAR(100) NOT NULL UNIQUE,
    delivery_address VARCHAR(255) NOT NULL
);

CREATE TABLE products (
    product_id     SERIAL PRIMARY KEY,
    name           VARCHAR(150) NOT NULL,
    description    TEXT,
    price          NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    stock_quantity INTEGER NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0)
);

CREATE TABLE orders (
    order_id     SERIAL PRIMARY KEY,
    customer_id  INTEGER NOT NULL REFERENCES customers(customer_id),
    order_date   DATE NOT NULL DEFAULT CURRENT_DATE,
    status       VARCHAR(20) NOT NULL DEFAULT 'новый'
                 CHECK (status IN ('новый', 'оплачен', 'отправлен', 'доставлен')),
    total_amount NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (total_amount >= 0)
);

CREATE TABLE order_items (
    order_id   INTEGER NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    product_id INTEGER NOT NULL REFERENCES products(product_id),
    quantity   INTEGER NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0),
    PRIMARY KEY (order_id, product_id)
);

INSERT INTO customers (name, email, delivery_address) VALUES
 ('Иван Петров',      'ivan.petrov@mail.ru',    'г. Москва, ул. Ленина, д. 10, кв. 5'),
 ('Мария Смирнова',   'maria.smirnova@mail.ru', 'г. Казань, ул. Баумана, д. 3, кв. 12'),
 ('Алексей Кузнецов', 'a.kuznetsov@gmail.com',  'г. Тверь, пр-т Победы, д. 21, кв. 40');

INSERT INTO products (name, description, price, stock_quantity) VALUES
 ('Ноутбук Lenovo IdeaPad', '15.6", 8 ГБ ОЗУ, SSD 512 ГБ', 54990.00, 15),
 ('Смартфон Samsung A15',   '6.5", 128 ГБ',                16990.00, 40),
 ('Наушники Sony WH-CH520', 'Беспроводные, Bluetooth',      5490.00, 60),
 ('Мышь Logitech M185',     'Беспроводная, USB',             990.00, 120),
 ('Клавиатура Defender',    'Проводная, USB',               1290.00, 2);

INSERT INTO orders (customer_id, order_date, status) VALUES
 (1, '2026-11-01', 'оплачен'),
 (2, '2026-11-03', 'новый'),
 (1, '2026-11-10', 'доставлен'),
 (3, '2026-11-12', 'отправлен');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
 (1, 1, 1, 54990.00), (1, 4, 2, 990.00),
 (2, 2, 1, 16990.00), (2, 3, 1, 5490.00),
 (3, 3, 2, 5490.00),
 (4, 5, 1, 1290.00), (4, 4, 1, 990.00);

UPDATE orders o SET total_amount =
  (SELECT SUM(quantity * unit_price) FROM order_items oi WHERE oi.order_id = o.order_id);
