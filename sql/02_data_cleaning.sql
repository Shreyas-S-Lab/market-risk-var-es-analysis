-- Audit check for abnormal daily jumps (> 15%) caused by corporate actions
WITH price_jumps AS (
    SELECT 
        trade_date,
        adj_close,
        LAG(adj_close) OVER (ORDER BY trade_date) AS prev_close,
        ROUND(((adj_close - LAG(adj_close) OVER (ORDER BY trade_date)) / 
               NULLIF(LAG(adj_close) OVER (ORDER BY trade_date), 0) * 100)::NUMERIC, 2) AS pct_change
    FROM market_prices
)
SELECT *
FROM price_jumps
WHERE ABS(pct_change) > 15
ORDER BY trade_date;

-- Fix 10x double-split artifact on Dec 19-20, 2019 (10-for-1 ETF split)
UPDATE market_prices
SET adj_close = adj_close * 10
WHERE ticker = 'NIFTYBEES.NS'
  AND trade_date IN ('2019-12-19', '2019-12-20')
  AND adj_close < 20;
