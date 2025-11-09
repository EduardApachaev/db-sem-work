CREATE SCHEMA core;
CREATE SCHEMA orders;
CREATE SCHEMA users;

CREATE TABLESPACE shop_core
LOCATION 'D:/Projects/education/DB/model_shop/core';

CREATE TABLESPACE shop_indexes
LOCATION 'D:/Projects/education/DB/model_shop/index';

CREATE TABLE core.brands(
    brand_id SERIAL,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    country VARCHAR(50),
    email VARCHAR(255) NOT NULL,
    logo_url VARCHAR(255) NOT NULL,
    CONSTRAINT pk_brands PRIMARY KEY (brand_id) USING INDEX TABLESPACE shop_indexes,
    CONSTRAINT uk_brands_email UNIQUE (email),
    CONSTRAINT uk_brands_logo_url UNIQUE (logo_url)
) TABLESPACE shop_core;

CREATE TABLE core.scales(
    scale_id SERIAL,
    ratio VARCHAR(20) NOT NULL,
    CONSTRAINT pk_scales PRIMARY KEY (scale_id) USING INDEX TABLESPACE shop_indexes,
    CONSTRAINT uk_scales_ratio UNIQUE (ratio)
) TABLESPACE shop_core;

CREATE TABLE core.categories(
    category_id SERIAL,
    name VARCHAR(200) NOT NULL,
    parent_category_id INTEGER,
    description TEXT,
    CONSTRAINT pk_categories PRIMARY KEY (category_id) USING INDEX TABLESPACE shop_indexes,
    CONSTRAINT fk_categories_parent FOREIGN KEY (parent_category_id) REFERENCES core.categories(category_id) ON DELETE SET NULL
) TABLESPACE shop_core;

CREATE TABLE core.products(
    product_id SERIAL,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    scale_id INTEGER NOT NULL,
    brand_id INTEGER NOT NULL,
    category_id INTEGER NOT NULL,
    stock_quantity INTEGER NOT NULL,
    article VARCHAR(100) NOT NULL,
    price NUMERIC(10,2) NOT NULL,
    purchase_count INTEGER,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_products PRIMARY KEY (product_id) USING INDEX TABLESPACE shop_indexes,
    CONSTRAINT fk_products_scale FOREIGN KEY (scale_id) REFERENCES core.scales(scale_id) ON DELETE RESTRICT,
    CONSTRAINT fk_products_brand FOREIGN KEY (brand_id) REFERENCES core.brands(brand_id) ON DELETE RESTRICT,
    CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES core.categories(category_id) ON DELETE RESTRICT,
    CONSTRAINT chk_products_stock_quantity CHECK (stock_quantity >= 0),
    CONSTRAINT chk_products_price CHECK (price >= 0),
    CONSTRAINT chk_products_purchase_count CHECK (purchase_count >= 0),
    CONSTRAINT unq_products_article UNIQUE (article)
) TABLESPACE shop_core;

CREATE TABLE core.product_images(
    image_id SERIAL,
    product_id INTEGER NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    alt_text VARCHAR(255),
    is_primary BOOLEAN DEFAULT FALSE,
    CONSTRAINT pk_product_images PRIMARY KEY (image_id) USING INDEX TABLESPACE shop_indexes,
    CONSTRAINT fk_product_images_product FOREIGN KEY (product_id) REFERENCES core.products(product_id) ON DELETE CASCADE
) TABLESPACE shop_core;

CREATE TABLE users.users(
    user_id SERIAL,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    email VARCHAR(255) NOT NULL,
    email_verified BOOLEAN DEFAULT FALSE,
    phone_number VARCHAR(20),
    password_hash VARCHAR(255) NOT NULL,
    CONSTRAINT pk_users PRIMARY KEY (user_id) USING INDEX TABLESPACE shop_indexes,
    CONSTRAINT uk_users_email UNIQUE (email)
) TABLESPACE shop_core;

CREATE TABLE users.addresses(
    address_id SERIAL,
    user_id INTEGER NOT NULL,
    postal_code VARCHAR(20) NOT NULL,
    address VARCHAR(255) NOT NULL,
    CONSTRAINT pk_addresses PRIMARY KEY (address_id) USING INDEX TABLESPACE shop_indexes,
    CONSTRAINT fk_addresses_user FOREIGN KEY (user_id) REFERENCES users.users(user_id) ON DELETE CASCADE
) TABLESPACE shop_core;

CREATE TABLE orders.orders(
    order_id SERIAL,
    user_id INTEGER NOT NULL,
    address_id INTEGER NOT NULL,
    order_date TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    tracking_number VARCHAR(100),
    payment_status VARCHAR(50) DEFAULT 'pending',
    status VARCHAR(50) NOT NULL DEFAULT 'processing',
    total_amount NUMERIC(10,2) NOT NULL,
    CONSTRAINT pk_orders PRIMARY KEY (order_id) USING INDEX TABLESPACE shop_indexes,
    CONSTRAINT fk_orders_user FOREIGN KEY (user_id) REFERENCES users.users(user_id) ON DELETE RESTRICT,
    CONSTRAINT fk_orders_address FOREIGN KEY (address_id) REFERENCES users.addresses(address_id) ON DELETE RESTRICT,
    CONSTRAINT chk_orders_payment_status CHECK (payment_status IN ('pending', 'paid', 'failed', 'refunded')),
    CONSTRAINT chk_orders_status CHECK (status IN ('processing', 'shipped', 'delivered', 'cancelled')),
    CONSTRAINT chk_orders_total_amount CHECK (total_amount >= 0)
) TABLESPACE shop_core;

CREATE TABLE orders.order_items(
    order_item_id SERIAL,
    order_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL,
    price NUMERIC(10,2) NOT NULL,
    CONSTRAINT pk_order_items PRIMARY KEY (order_item_id) USING INDEX TABLESPACE shop_indexes,
    CONSTRAINT fk_order_items_order FOREIGN KEY (order_id) REFERENCES orders.orders(order_id) ON DELETE CASCADE,
    CONSTRAINT fk_order_items_product FOREIGN KEY (product_id) REFERENCES core.products(product_id) ON DELETE RESTRICT,
    CONSTRAINT chk_order_items_quantity CHECK (quantity > 0),
    CONSTRAINT chk_order_items_price CHECK (price >= 0)
) TABLESPACE shop_core;

CREATE TABLE users.wishlists(
    wishlist_id SERIAL,
    user_id INTEGER NOT NULL,
    CONSTRAINT pk_wishlists PRIMARY KEY (wishlist_id) USING INDEX TABLESPACE shop_indexes,
    CONSTRAINT fk_wishlists_user FOREIGN KEY (user_id) REFERENCES users.users(user_id) ON DELETE CASCADE
) TABLESPACE shop_core;

CREATE TABLE users.wishlist_items(
    wishlist_item_id SERIAL,
    wishlist_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    CONSTRAINT pk_wishlist_items PRIMARY KEY (wishlist_item_id) USING INDEX TABLESPACE shop_indexes,
    CONSTRAINT fk_wishlist_items_wishlist FOREIGN KEY (wishlist_id) REFERENCES users.wishlists(wishlist_id) ON DELETE CASCADE,
    CONSTRAINT fk_wishlist_items_product FOREIGN KEY (product_id) REFERENCES core.products(product_id) ON DELETE CASCADE,
    CONSTRAINT unq_wishlist_items_product UNIQUE(wishlist_id, product_id)
) TABLESPACE shop_core;

CREATE TABLE core.reviews(
    review_id SERIAL,
    user_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    rating INTEGER NOT NULL,
    comment TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    is_approved BOOLEAN DEFAULT FALSE,
    CONSTRAINT pk_reviews PRIMARY KEY (review_id) USING INDEX TABLESPACE shop_indexes,
    CONSTRAINT fk_reviews_product FOREIGN KEY (product_id) REFERENCES core.products(product_id) ON DELETE CASCADE,
    CONSTRAINT fk_reviews_user FOREIGN KEY (user_id) REFERENCES users.users(user_id) ON DELETE CASCADE,
    CONSTRAINT unq_reviews_user_product UNIQUE(user_id, product_id),
    CONSTRAINT chk_reviews_rating CHECK (rating BETWEEN 1 AND 5)
) TABLESPACE shop_core;

CREATE TABLE users.carts(
    cart_id SERIAL,
    user_id INTEGER NOT NULL,
    CONSTRAINT pk_carts PRIMARY KEY (cart_id) USING INDEX TABLESPACE shop_indexes,
    CONSTRAINT fk_carts_user FOREIGN KEY (user_id) REFERENCES users.users(user_id) ON DELETE CASCADE,
    CONSTRAINT unq_carts_user UNIQUE (user_id)
) TABLESPACE shop_core;

CREATE TABLE users.cart_items(
    cart_item_id SERIAL,
    cart_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL,
    CONSTRAINT pk_cart_items PRIMARY KEY (cart_item_id) USING INDEX TABLESPACE shop_indexes,
    CONSTRAINT fk_cart_items_product FOREIGN KEY (product_id) REFERENCES core.products(product_id) ON DELETE CASCADE,
    CONSTRAINT fk_cart_items_cart FOREIGN KEY (cart_id) REFERENCES users.carts(cart_id) ON DELETE CASCADE,
    CONSTRAINT unq_cart_items_product UNIQUE (cart_id, product_id),
    CONSTRAINT chk_cart_items_quantity CHECK (quantity > 0)
) TABLESPACE shop_core;

COMMENT ON TABLE core.brands IS 'Производители масштабных моделей';
COMMENT ON COLUMN core.brands.brand_id IS 'Уникальный идентификатор бренда';
COMMENT ON COLUMN core.brands.name IS 'Название бренда';
COMMENT ON COLUMN core.brands.description IS 'Описание бренда, история производителя';
COMMENT ON COLUMN core.brands.country IS 'Страна происхождения бренда';
COMMENT ON COLUMN core.brands.email IS 'Контактный email бренда';
COMMENT ON COLUMN core.brands.logo_url IS 'URL логотипа бренда';

COMMENT ON TABLE core.scales IS 'Масштабы моделей';
COMMENT ON COLUMN core.scales.scale_id IS 'Уникальный идентификатор масштаба';
COMMENT ON COLUMN core.scales.ratio IS 'Соотношение масштаба в формате 1:XX';

COMMENT ON TABLE core.categories IS 'Категории товаров';
COMMENT ON COLUMN core.categories.category_id IS 'Уникальный идентификатор категории';
COMMENT ON COLUMN core.categories.name IS 'Название категории';
COMMENT ON COLUMN core.categories.parent_category_id IS 'Родительская категория';
COMMENT ON COLUMN core.categories.description IS 'Описание категории';

COMMENT ON TABLE core.products IS 'Основная таблица товаров';
COMMENT ON COLUMN core.products.product_id IS 'Уникальный идентификатор товара';
COMMENT ON COLUMN core.products.name IS 'Название модели/товара';
COMMENT ON COLUMN core.products.description IS 'Подробное описание модели, характеристики';
COMMENT ON COLUMN core.products.scale_id IS 'Ссылка на масштаб модели';
COMMENT ON COLUMN core.products.brand_id IS 'Ссылка на бренд производителя';
COMMENT ON COLUMN core.products.category_id IS 'Ссылка на категорию товара';
COMMENT ON COLUMN core.products.stock_quantity IS 'Количество товара на складе';
COMMENT ON COLUMN core.products.article IS 'Артикул товара (уникальный)';
COMMENT ON COLUMN core.products.price IS 'Цена товара';
COMMENT ON COLUMN core.products.purchase_count IS 'Счетчик покупок';
COMMENT ON COLUMN core.products.is_active IS 'Флаг активности товара';
COMMENT ON COLUMN core.products.created_at IS 'Дата и время создания записи';
COMMENT ON COLUMN core.products.updated_at IS 'Дата и время последнего обновления';

COMMENT ON TABLE core.product_images IS 'Изображения товаров';
COMMENT ON COLUMN core.product_images.image_id IS 'Уникальный идентификатор изображения';
COMMENT ON COLUMN core.product_images.product_id IS 'Ссылка на товар';
COMMENT ON COLUMN core.product_images.image_url IS 'URL изображения товара';
COMMENT ON COLUMN core.product_images.alt_text IS 'Альтернативный текст для доступности';
COMMENT ON COLUMN core.product_images.is_primary IS 'Флаг основного изображения товара';

COMMENT ON TABLE users.users IS 'Пользователи интернет-магазина';
COMMENT ON COLUMN users.users.user_id IS 'Уникальный идентификатор пользователя';
COMMENT ON COLUMN users.users.first_name IS 'Имя пользователя';
COMMENT ON COLUMN users.users.last_name IS 'Фамилия пользователя';
COMMENT ON COLUMN users.users.email IS 'Email пользователя (логин)';
COMMENT ON COLUMN users.users.email_verified IS 'Флаг подтверждения email';
COMMENT ON COLUMN users.users.phone_number IS 'Номер телефона пользователя';
COMMENT ON COLUMN users.users.password_hash IS 'Хэш пароля пользователя';

COMMENT ON TABLE users.addresses IS 'Адреса доставки пользователей';
COMMENT ON COLUMN users.addresses.address_id IS 'Уникальный идентификатор адреса';
COMMENT ON COLUMN users.addresses.user_id IS 'Ссылка на пользователя';
COMMENT ON COLUMN users.addresses.postal_code IS 'Почтовый индекс';
COMMENT ON COLUMN users.addresses.address IS 'Полный адрес доставки';

COMMENT ON TABLE orders.orders IS 'Заказы покупателей';
COMMENT ON COLUMN orders.orders.order_id IS 'Уникальный идентификатор заказа';
COMMENT ON COLUMN orders.orders.user_id IS 'Ссылка на пользователя-заказчика';
COMMENT ON COLUMN orders.orders.address_id IS 'Ссылка на адрес доставки';
COMMENT ON COLUMN orders.orders.order_date IS 'Дата и время оформления заказа';
COMMENT ON COLUMN orders.orders.tracking_number IS 'Трек-номер для отслеживания отправления';
COMMENT ON COLUMN orders.orders.payment_status IS 'Статус оплаты: pending, paid, failed, refunded';
COMMENT ON COLUMN orders.orders.status IS 'Статус заказа: processing, shipped, delivered, cancelled';
COMMENT ON COLUMN orders.orders.total_amount IS 'Общая сумма заказа';

COMMENT ON TABLE orders.order_items IS 'Позиции в заказах';
COMMENT ON COLUMN orders.order_items.order_item_id IS 'Уникальный идентификатор позиции заказа';
COMMENT ON COLUMN orders.order_items.order_id IS 'Ссылка на заказ';
COMMENT ON COLUMN orders.order_items.product_id IS 'Ссылка на товар';
COMMENT ON COLUMN orders.order_items.quantity IS 'Количество товара в заказе';
COMMENT ON COLUMN orders.order_items.price IS 'Цена товара на момент заказа';

COMMENT ON TABLE users.wishlists IS 'Списки желаний пользователей';
COMMENT ON COLUMN users.wishlists.wishlist_id IS 'Уникальный идентификатор списка желаний';
COMMENT ON COLUMN users.wishlists.user_id IS 'Ссылка на пользователя';

COMMENT ON TABLE users.wishlist_items IS 'Товары в списках желаний';
COMMENT ON COLUMN users.wishlist_items.wishlist_item_id IS 'Уникальный идентификатор элемента списка желаний';
COMMENT ON COLUMN users.wishlist_items.wishlist_id IS 'Ссылка на список желаний';
COMMENT ON COLUMN users.wishlist_items.product_id IS 'Ссылка на товар';

COMMENT ON TABLE core.reviews IS 'Отзывы пользователей о товарах';
COMMENT ON COLUMN core.reviews.review_id IS 'Уникальный идентификатор отзыва';
COMMENT ON COLUMN core.reviews.user_id IS 'Ссылка на пользователя, оставившего отзыв';
COMMENT ON COLUMN core.reviews.product_id IS 'Ссылка на товар';
COMMENT ON COLUMN core.reviews.rating IS 'Оценка товара от 1 до 5 звезд';
COMMENT ON COLUMN core.reviews.comment IS 'Текст отзыва';
COMMENT ON COLUMN core.reviews.created_at IS 'Дата и время создания отзыва';
COMMENT ON COLUMN core.reviews.is_approved IS 'Флаг модерации отзыва';

COMMENT ON TABLE users.carts IS 'Корзины покупок пользователей';
COMMENT ON COLUMN users.carts.cart_id IS 'Уникальный идентификатор корзины';
COMMENT ON COLUMN users.carts.user_id IS 'Ссылка на пользователя';

COMMENT ON TABLE users.cart_items IS 'Товары в корзинах покупок';
COMMENT ON COLUMN users.cart_items.cart_item_id IS 'Уникальный идентификатор элемента корзины';
COMMENT ON COLUMN users.cart_items.cart_id IS 'Ссылка на корзину';
COMMENT ON COLUMN users.cart_items.product_id IS 'Ссылка на товар';
COMMENT ON COLUMN users.cart_items.quantity IS 'Количество товара в корзине';