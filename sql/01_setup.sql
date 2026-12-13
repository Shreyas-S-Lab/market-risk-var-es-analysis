-- ==========================================
-- PART 1: Run while connected to 'postgres'
-- ==========================================
CREATE DATABASE risk_db;


-- ==========================================
-- PART 2: Switch connection to 'risk_db', then run
-- ==========================================
CREATE TABLE IF NOT EXISTS market_prices (
    ticker VARCHAR(20) NOT NULL,
    trade_date DATE NOT NULL,
    adj_close NUMERIC(12, 4) NOT NULL,
    volume BIGINT,
    period_tag VARCHAR(20) GENERATED ALWAYS AS (
        CASE 
            WHEN trade_date BETWEEN '2019-01-01' AND '2019-12-31' THEN 'NORMAL_2019'
            WHEN trade_date BETWEEN '2020-01-01' AND '2020-12-31' THEN 'STRESSED_2020'
            ELSE 'OTHER'
        END
    ) STORED,
    PRIMARY KEY (ticker, trade_date)
);

CREATE INDEX IF NOT EXISTS idx_market_prices_date ON market_prices(trade_date);