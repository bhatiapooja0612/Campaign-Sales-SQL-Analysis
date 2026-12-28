CREATE DATABASE campaign_sql_project;
USE campaign_sql_project;
-- Table 1: Creators Master Data
CREATE TABLE creators (
    creator_id INT PRIMARY KEY,
    creator_name VARCHAR(50),
    category VARCHAR(30),
    city VARCHAR(30),
    followers INT
);

INSERT INTO creators VALUES
(101, 'Aarav Sharma', 'Fitness', 'Gurugram', 45000),
(102, 'Neha Verma', 'Nutrition', 'Noida', 62000),
(103, 'Rohan Das', 'Lifestyle', 'Delhi', 38000),
(104, 'Priya Singh', 'Beauty', 'Gurugram', 85000),
(105, 'Kabir Khan', 'Tech', 'Noida', 95000),
(106, 'Ananya Roy', 'Fitness', 'Delhi', 51000);

-- Table 2: Campaign Performance Data
CREATE TABLE campaigns (
    campaign_id VARCHAR(10) PRIMARY KEY,
    creator_id INT,
    deliverable VARCHAR(30),
    status VARCHAR(20),
    views INT,
    conversions INT,
    revenue INT
);

INSERT INTO campaigns VALUES
('CMP-01', 101, '1 Reel', 'Posted', 18500, 42, 42000),
('CMP-02', 102, '1 Reel + 2 Stories', 'Posted', 32000, 78, 78000),
('CMP-03', 103, '2 Stories', 'Pending', 0, 0, 0),
('CMP-04', 104, '1 Reel', 'Posted', 49000, 115, 115000),
('CMP-05', 105, '1 Reel + 1 Story', 'Posted', 61000, 140, 140000),
('CMP-06', 106, '1 Reel', 'Posted', 21000, 50, 50000),
('CMP-07', 101, '2 Stories', 'Posted', 9500, 18, 18000),
('CMP-08', 104, '1 Reel + 2 Stories', 'Pending', 0, 0, 0);
-- Q1: Sabhi 'Posted' campaigns ki list aur revenue dekhein
SELECT campaign_id, deliverable, views, revenue
FROM campaigns
WHERE status = 'Posted';

-- Q2: Har city mein kitne creators hain (GROUP BY)
SELECT city, COUNT(creator_id) AS total_creators
FROM creators
GROUP BY city;

-- Q3: Total views aur total revenue kitna generate hua
SELECT SUM(views) AS total_views, SUM(revenue) AS total_revenue
FROM campaigns
WHERE status = 'Posted';

-- Q4: Har creator ka naam, category aur unke campaign ke views dekhein (INNER JOIN)
SELECT c.creator_name, c.category, cmp.campaign_id, cmp.views, cmp.revenue
FROM creators c
INNER JOIN campaigns cmp ON c.creator_id = cmp.creator_id
WHERE cmp.status = 'Posted';

-- Q5: Category-wise total revenue aur average views nikalein (JOIN + GROUP BY)
SELECT c.category, 
       COUNT(cmp.campaign_id) AS total_campaigns,
       SUM(cmp.revenue) AS category_revenue,
       ROUND(AVG(cmp.views), 0) AS avg_views
FROM creators c
INNER JOIN campaigns cmp ON c.creator_id = cmp.creator_id
WHERE cmp.status = 'Posted'
GROUP BY c.category
ORDER BY category_revenue DESC;

-- Q6: Top 3 creators jo sabse zyada revenue laaye hain
SELECT c.creator_name, c.city, SUM(cmp.revenue) AS total_revenue
FROM creators c
INNER JOIN campaigns cmp ON c.creator_id = cmp.creator_id
GROUP BY c.creator_name, c.city
ORDER BY total_revenue DESC
LIMIT 3;

-- Q7: Pending campaigns wale creators ki details nikalein (Follow-up list)
SELECT cmp.campaign_id, c.creator_name, c.city, cmp.deliverable
FROM campaigns cmp
INNER JOIN creators c ON cmp.creator_id = c.creator_id
WHERE cmp.status = 'Pending';

-- Q8: City-wise campaign conversions dekhein
SELECT c.city, SUM(cmp.conversions) AS total_orders
FROM creators c
INNER JOIN campaigns cmp ON c.creator_id = cmp.creator_id
GROUP BY c.city;

-- Q9: Sirf un categories ko dikhayein jinka total revenue 50,000 se zyada hai (HAVING)
SELECT c.category, SUM(cmp.revenue) AS total_revenue
FROM creators c
INNER JOIN campaigns cmp ON c.creator_id = cmp.creator_id
GROUP BY c.category
HAVING SUM(cmp.revenue) > 50000;

-- Q10: Har creator ka conversion rate % nikalein (Views se Orders)
SELECT c.creator_name, 
       SUM(cmp.views) AS total_views,
       SUM(cmp.conversions) AS total_conversions,
       ROUND((SUM(cmp.conversions) * 100.0) / SUM(cmp.views), 2) AS conversion_rate_pct
FROM creators c
INNER JOIN campaigns cmp ON c.creator_id = cmp.creator_id
WHERE cmp.status = 'Posted'
GROUP BY c.creator_name
ORDER BY conversion_rate_pct DESC;
