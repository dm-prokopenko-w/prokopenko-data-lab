DROP TABLE IF EXISTS current_rates;
DROP TABLE IF EXISTS rates_history;
DROP TABLE IF EXISTS load_watermarks;

CREATE TABLE current_rates (
    currency_code     VARCHAR(3)     PRIMARY KEY,
    currency_code_num INTEGER        NOT NULL,
    currency_name     VARCHAR(100)   NOT NULL,
    rate              NUMERIC(14, 6) NOT NULL,
    rate_date         DATE           NOT NULL
);

CREATE TABLE rates_history (
    currency_code VARCHAR(3)     NOT NULL,
    currency_name VARCHAR(100)   NOT NULL,
    rate          NUMERIC(14, 6) NOT NULL,
    rate_date     DATE           NOT NULL,
    PRIMARY KEY (currency_code, rate_date)
);

CREATE TABLE load_watermarks (
    pipeline_name    TEXT PRIMARY KEY,
    last_loaded_date DATE NOT NULL
);