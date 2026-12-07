-- MetroEats: proposed constrained logical schema (DuckDB SQL).
-- Run only in a NEW empty database; do not overwrite the existing dbt marts.
-- dbt materializes the actual marts with CTAS; tests validate their logical constraints.
-- Nullable tip and discount preserve unknown amounts; NULL expiration means current.
-- Source row IDs and line keys are stable within this fixed extract.

CREATE TABLE dim_customer (
    customer_key VARCHAR NOT NULL PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    first_name VARCHAR NOT NULL,
    last_name VARCHAR NOT NULL,
    zip VARCHAR NOT NULL,
    city VARCHAR NOT NULL,
    state VARCHAR NOT NULL,
    loyalty_tier VARCHAR NOT NULL,
    signup_date DATE NOT NULL,
    effective_date TIMESTAMP NOT NULL,
    expiration_date TIMESTAMP,
    is_current BOOLEAN NOT NULL,
    UNIQUE (customer_id, effective_date),
    CHECK (expiration_date IS NULL OR expiration_date > effective_date),
    CHECK (is_current = (expiration_date IS NULL))
);

CREATE TABLE dim_restaurant (
    restaurant_key VARCHAR NOT NULL PRIMARY KEY,
    restaurant_id INTEGER NOT NULL UNIQUE,
    restaurant_name VARCHAR NOT NULL,
    cuisine VARCHAR NOT NULL,
    zip VARCHAR NOT NULL,
    city VARCHAR NOT NULL,
    state VARCHAR NOT NULL,
    commission_rate DECIMAL(5,4) NOT NULL,
    is_active INTEGER NOT NULL
);

CREATE TABLE dim_driver (
    driver_key VARCHAR NOT NULL PRIMARY KEY,
    driver_id INTEGER NOT NULL UNIQUE,
    driver_name VARCHAR NOT NULL,
    vehicle_type VARCHAR NOT NULL,
    region VARCHAR NOT NULL,
    hire_date DATE NOT NULL,
    status VARCHAR NOT NULL
);

CREATE TABLE dim_menu_item (
    menu_item_key VARCHAR NOT NULL PRIMARY KEY,
    item_id INTEGER NOT NULL UNIQUE,
    item_name VARCHAR NOT NULL,
    item_category VARCHAR NOT NULL,
    base_price DECIMAL(10,2) NOT NULL,
    catalog_restaurant_id INTEGER NOT NULL,
    catalog_restaurant_name VARCHAR NOT NULL,
    catalog_cuisine VARCHAR NOT NULL
);

CREATE TABLE dim_date (
    date_key INTEGER NOT NULL PRIMARY KEY,
    full_date DATE NOT NULL UNIQUE,
    year_number BIGINT NOT NULL,
    quarter_number BIGINT NOT NULL,
    month_number BIGINT NOT NULL,
    month_name VARCHAR NOT NULL,
    day_number BIGINT NOT NULL,
    day_name VARCHAR NOT NULL,
    is_weekend BOOLEAN NOT NULL
);

CREATE TABLE fct_orders (
    order_key VARCHAR NOT NULL PRIMARY KEY,
    order_id INTEGER NOT NULL UNIQUE,
    order_datetime TIMESTAMP NOT NULL,
    customer_key VARCHAR NOT NULL,
    FOREIGN KEY (customer_key) REFERENCES dim_customer(customer_key),
    restaurant_key VARCHAR NOT NULL,
    FOREIGN KEY (restaurant_key) REFERENCES dim_restaurant(restaurant_key),
    driver_key VARCHAR NOT NULL,
    FOREIGN KEY (driver_key) REFERENCES dim_driver(driver_key),
    date_key INTEGER NOT NULL,
    FOREIGN KEY (date_key) REFERENCES dim_date(date_key),
    payment_method VARCHAR NOT NULL,
    order_status VARCHAR NOT NULL,
    tip DECIMAL(10,2),
    order_line_count BIGINT NOT NULL,
    gross_ordered_value DECIMAL(38,2) NOT NULL,
    unusual_quantity_count BIGINT NOT NULL,
    order_count INTEGER NOT NULL,
    is_baseline_customer_attribution BOOLEAN NOT NULL,
    CHECK (order_status IN ('delivered', 'cancelled')),
    CHECK (order_count = 1)
);

CREATE TABLE fct_order_lines (
    order_line_key VARCHAR NOT NULL PRIMARY KEY,
    source_row_id BIGINT NOT NULL UNIQUE,
    order_id INTEGER NOT NULL,
    line_number BIGINT NOT NULL,
    customer_key VARCHAR NOT NULL,
    FOREIGN KEY (customer_key) REFERENCES dim_customer(customer_key),
    restaurant_key VARCHAR NOT NULL,
    FOREIGN KEY (restaurant_key) REFERENCES dim_restaurant(restaurant_key),
    catalog_restaurant_key VARCHAR NOT NULL,
    FOREIGN KEY (catalog_restaurant_key) REFERENCES dim_restaurant(restaurant_key),
    menu_item_key VARCHAR NOT NULL,
    FOREIGN KEY (menu_item_key) REFERENCES dim_menu_item(menu_item_key),
    driver_key VARCHAR NOT NULL,
    FOREIGN KEY (driver_key) REFERENCES dim_driver(driver_key),
    date_key INTEGER NOT NULL,
    FOREIGN KEY (date_key) REFERENCES dim_date(date_key),
    order_status VARCHAR NOT NULL,
    payment_method VARCHAR NOT NULL,
    quantity INTEGER NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    gross_ordered_value DECIMAL(12,2) NOT NULL,
    discount DECIMAL(10,2),
    line_count INTEGER NOT NULL,
    source_customer_city VARCHAR NOT NULL,
    is_unusual_quantity BOOLEAN NOT NULL,
    is_restaurant_mismatch BOOLEAN NOT NULL,
    is_customer_city_mismatch BOOLEAN NOT NULL,
    is_before_customer_signup BOOLEAN NOT NULL,
    is_before_driver_hire BOOLEAN NOT NULL,
    is_discount_missing BOOLEAN NOT NULL,
    is_duplicate_record BOOLEAN NOT NULL,
    is_baseline_customer_attribution BOOLEAN NOT NULL,
    CHECK (order_status IN ('delivered', 'cancelled')),
    UNIQUE (order_id, line_number),
    CHECK (line_count = 1),
    CHECK (quantity > 0)
);

-- order_id is a shared degenerate dimension; its correspondence across facts
-- is validated by dbt. Do not add gross values across the two grains.
-- Exactly one current version per customer and non-overlapping SCD periods
-- are cross-row rules enforced by dbt tests, not by these row constraints.
