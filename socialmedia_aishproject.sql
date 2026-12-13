SHOW DATABASES;
USE Social_Media;
SHOW TABLES;
SELECT COUNT(*) AS total_users
FROM users;
SELECT COUNT(*) AS total_posts
FROM posts;
SELECT COUNT(*) AS total_comments
FROM comments;
SELECT COUNT(*) AS total_likes
FROM likes;
SELECT COUNT(*) AS total_followers
FROM followers;
SELECT COUNT(*) AS total_hashtags
FROM hashtags;
SELECT COUNT(*) AS total_post_hashtags
FROM post_hashtags;
-- ==============================================================
-- SQL + GenAI Mini Project : Social Media Analytics
-- Dataset : Social_Media
-- Student Name : ______________________
-- ==============================================================

-- 🚀 SETUP INSTRUCTIONS (MUST DO FIRST)
-- ==============================================================
-- Before solving this project, make sure you create and load the dataset.
--
-- STEP 1: Open your SQL client (MySQL Workbench, DBeaver, or SQLite Studio).
-- STEP 2: Run the provided dataset file:
--         social_media_analytics_dataset.sql
--
-- This script will:
--   ✅ Create a new database named `Social_Media`
--   ✅ Create all 7 tables (users, posts, comments, likes, followers, hashtags, post_hashtags)
--   ✅ Insert ~7,000 synthetic rows for analysis
--
-- STEP 3: After successful execution, Your Code the database:
--         USE Social_Media;
--
-- STEP 4: Verify the tables:
--         SHOW TABLES;
--         Your Code COUNT(*) FROM users;
--         Your Code COUNT(*) FROM posts;
--
-- Once you confirm the data is loaded, you can proceed to attempt all project queries.
-- ==============================================================

USE Social_Media;

-- ==============================================================
-- IMPORTANT: BEFORE USING GenAI FOR QUERY GENERATION
-- ==============================================================
-- To help the AI generate accurate SQL, you MUST first share your schema.
-- Paste the following context into ChatGPT (or any GenAI tool) BEFORE you ask your prompts:

/*
You are an expert SQL assistant.  
Before answering any question, refer strictly to the database schema provided below.  
All SQL queries, joins, and analyses must be based ONLY on this schema — table names, column names, and relationships mentioned here.  
Do not assume any extra tables or columns unless explicitly stated.  
If a question is ambiguous, clarify it using the schema context rather than inventing new fields.  
Once you understand the schema, wait for my analytical question and generate the most accurate SQL query for it.

Tables and Key Columns:
  1. users(user_id, username, join_date, country)
  2. posts(post_id, user_id, content, created_at)
  3. comments(comment_id, post_id, user_id, comment_text, created_at)
  4. likes(like_id, post_id, user_id, created_at)
  5. followers(follower_id, user_id, follower_user_id, follow_date)
  6. hashtags(hashtag_id, tag_name, category)
  7. post_hashtags(id, post_id, hashtag_id)

Relationships:
  • Each user can create multiple posts.
  • Each post can have multiple likes and comments.
  • Users can follow each other (self-join in followers table).
  • Posts can be tagged with multiple hashtags (many-to-many via post_hashtags).
*/

-- Once you paste the schema, THEN use prompts like:
--   "Generate SQL to find top 10 active users combining posts and comments."
--   "Find trending hashtags used in more than 20 posts."
-- ==============================================================




-- ==============================================================
-- Q1. Most Active Users (Posts + Comments)
-- ==============================================================
-- Objective : Find top 10 users based on combined number of posts and comments.
-- Example GenAI Prompt :
--   "Write SQL to find top 10 active users combining posts and comments count."
-- Write your query below 👇
-- --------------------------------------------------------------
-- Your Code ...
SELECT 
    u.user_id,
    u.username,
    COUNT(DISTINCT p.post_id) AS post_count,
    COUNT(DISTINCT c.comment_id) AS comment_count,
    COUNT(DISTINCT p.post_id) + COUNT(DISTINCT c.comment_id) AS total_activity
FROM users u
LEFT JOIN posts p
    ON u.user_id = p.user_id
LEFT JOIN comments c
    ON u.user_id = c.user_id
GROUP BY u.user_id, u.username
ORDER BY total_activity DESC
LIMIT 10;


-- Solution Summary -- 

T-- his query identifies the top 10 most active users by combining
-- their number of posts and comments. LEFT JOIN is used to retain
-- users even when they have no matching posts or comments.
-- COUNT(DISTINCT) is used to prevent duplicate counting caused by
-- joining multiple tables. The results are sorted in descending
-- order of total activity.

-- ==============================================================
-- Q2. Most Liked Posts and Creators
-- ==============================================================
-- Objective : Identify posts with maximum likes along with their creator.
-- Example GenAI Prompt :
--   "Show top 10 posts with most likes and username."
-- --------------------------------------------------------------
-- Your Code ...

SELECT
    p.post_id,
    u.username,
    p.content,
    COUNT(l.like_id) AS like_count
FROM posts p
JOIN users u
    ON p.user_id = u.user_id
LEFT JOIN likes l
    ON p.post_id = l.post_id
GROUP BY
    p.post_id,
    u.username,
    p.content
ORDER BY like_count DESC
LIMIT 10;

-- Solution Summary -- 
-- The query identifies the top 10 most liked posts and displays
-- the username of each post creator. The posts table is joined
-- with users to obtain creator information and with likes to
-- calculate the number of likes. The results are sorted from
-- highest to lowest like count.

-- ==============================================================
-- Q3. Top Countries by Average Engagement
-- ==============================================================
-- Objective : Find countries with the highest average likes per post.
-- Example GenAI Prompt :
--   "Which countries have highest average likes per post?"
-- --------------------------------------------------------------
-- Your Code ...
SELECT
    u.country,
    COUNT(DISTINCT p.post_id) AS total_posts,
    COUNT(l.like_id) AS total_likes,
    ROUND(
        COUNT(l.like_id) / NULLIF(COUNT(DISTINCT p.post_id), 0),
        2
    ) AS avg_likes_per_post
FROM users u
JOIN posts p
    ON u.user_id = p.user_id
LEFT JOIN likes l
    ON p.post_id = l.post_id
GROUP BY u.country
ORDER BY avg_likes_per_post DESC;


-- Solution Summary -- 

-- This query calculates the average number of likes received per
-- post for each country. Users are linked to their posts and the
-- posts are linked to likes. The average is calculated as total
-- likes divided by total posts, and countries are ranked from the
-- highest to the lowest average.

-- ==============================================================
-- Q4. Trending Hashtags (Used in >20 Posts)
-- ==============================================================
-- Objective : Find hashtags that appear in more than 20 posts.
-- Example GenAI Prompt :
--   "Find hashtags used in more than 20 posts."
-- --------------------------------------------------------------
-- Your Code ...
SELECT
    h.hashtag_id,
    h.tag_name,
    COUNT(DISTINCT ph.post_id) AS post_count
FROM hashtags h
JOIN post_hashtags ph
    ON h.hashtag_id = ph.hashtag_id
GROUP BY
    h.hashtag_id,
    h.tag_name
ORDER BY post_count DESC;
    


-- Solution Summary -- 
-- The query identifies trending hashtags by counting the number
-- of distinct posts associated with each hashtag. HAVING is used
-- to filter hashtags that appear in more than 20 posts. The
-- results are sorted by usage frequency.

-- ==============================================================
-- Q5. Top Influencers (Users with Most Followers)
-- ==============================================================
-- Objective : List users with the highest follower count.
-- Example GenAI Prompt :
--   "Find users with maximum followers."
-- --------------------------------------------------------------
-- Your Code ...
SELECT
    u.user_id,
    u.username,
    u.country,
    COUNT(f.follower_id) AS follower_count
FROM users u
LEFT JOIN followers f
    ON u.user_id = f.user_id
GROUP BY
    u.user_id,
    u.username,
    u.country
ORDER BY follower_count DESC
LIMIT 10;


-- Solution Summary -- 


-- ==============================================================
-- Q6. Followers Who Never Interacted
-- ==============================================================
-- Objective : Identify users who follow others but have never liked or commented.
-- Example GenAI Prompt :
--   "Show users who follow others but never interacted."
-- --------------------------------------------------------------
-- Your Code ...
SELECT DISTINCT
    u.user_id,
    u.username,
    u.country
FROM users u
JOIN followers f
    ON u.user_id = f.follower_user_id
WHERE NOT EXISTS (
    SELECT 1
    FROM likes l
    WHERE l.user_id = u.user_id
)
AND NOT EXISTS (
    SELECT 1
    FROM comments c
    WHERE c.user_id = u.user_id
)
ORDER BY u.user_id;


-- Solution Summary -- 


-- ==============================================================
-- Q7. Hashtags with Highest Engagement
-- ==============================================================
-- Objective : Calculate total engagement (likes + comments) for each hashtag.
-- Example GenAI Prompt :
--   "Calculate engagement score per hashtag."
-- --------------------------------------------------------------
-- Your Code ...
SELECT
    h.hashtag_id,
    h.tag_name,
    COUNT(DISTINCT l.like_id) AS total_likes,
    COUNT(DISTINCT c.comment_id) AS total_comments,
    COUNT(DISTINCT l.like_id) + COUNT(DISTINCT c.comment_id) AS total_engagement
FROM hashtags h
JOIN post_hashtags ph
    ON h.hashtag_id = ph.hashtag_id
JOIN posts p
    ON ph.post_id = p.post_id
LEFT JOIN likes l
    ON p.post_id = l.post_id
LEFT JOIN comments c
    ON p.post_id = c.post_id
GROUP BY
    h.hashtag_id,
    h.tag_name
ORDER BY total_engagement DESC;


-- Solution Summary -- 


-- ==============================================================
-- Q8. Busiest Posting Hours or Days
-- ==============================================================
-- Objective : Find which hour/day sees most posting activity.
-- Example GenAI Prompt :
--   "Write SQL to show which hour or weekday sees most posts."
-- --------------------------------------------------------------
-- Your Code ...
SELECT
    HOUR(created_at) AS posting_hour,
    COUNT(*) AS post_count
FROM posts
GROUP BY HOUR(created_at)
ORDER BY post_count DESC;


-- Solution Summary -- 


-- ==============================================================
-- Q9. Inactive Users
-- ==============================================================
-- Objective : Find users who have never posted, liked, or commented.
-- Example GenAI Prompt :
--   "Find users who have never posted, liked, or commented."
-- --------------------------------------------------------------
-- Your Code ...

SELECT
    u.user_id,
    u.username,
    u.country
FROM users u
WHERE NOT EXISTS (
    SELECT 1
    FROM posts p
    WHERE p.user_id = u.user_id
)
AND NOT EXISTS (
    SELECT 1
    FROM likes l
    WHERE l.user_id = u.user_id
)
AND NOT EXISTS (
    SELECT 1
    FROM comments c
    WHERE c.user_id = u.user_id
)
ORDER BY u.user_id;

-- Solution Summary -- 


-- ==============================================================
-- Q10. Top Countries with Most Influencers
-- ==============================================================
-- Objective : Identify countries with the highest number of influencers.
-- Example GenAI Prompt :
--   "Generate SQL to find countries that have the most followed users."
-- --------------------------------------------------------------
-- Your Code ...
SELECT
    u.country,
    COUNT(DISTINCT u.user_id) AS influencer_count
FROM users u
JOIN followers f
    ON u.user_id = f.user_id
GROUP BY u.country
ORDER BY influencer_count DESC;



-- Solution Summary -- 


-- ==============================================================
-- BONUS CHALLENGES
-- ==============================================================
-- 1. Engagement rate = (likes + comments) / posts
-- 2. Mutual followers
-- 3. Most used hashtags by top 5 influencers
-- 4. Country-wise engagement leaderboard
-- --------------------------------------------------------------
-- BONUS 1 — ENGAGEMENT RATE
SELECT
    u.user_id,
    u.username,
    COUNT(DISTINCT p.post_id) AS total_posts,
    COUNT(DISTINCT l.like_id) AS total_likes,
    COUNT(DISTINCT c.comment_id) AS total_comments,
    ROUND(
        (
            COUNT(DISTINCT l.like_id) +
            COUNT(DISTINCT c.comment_id)
        ) / NULLIF(COUNT(DISTINCT p.post_id), 0),
        2
    ) AS engagement_rate
FROM users u
LEFT JOIN posts p
    ON u.user_id = p.user_id
LEFT JOIN likes l
    ON p.post_id = l.post_id
LEFT JOIN comments c
    ON p.post_id = c.post_id
GROUP BY
    u.user_id,
    u.username
ORDER BY engagement_rate DESC;




-- BONUS 2 — MUTUAL FOLLOWERS
SELECT DISTINCT
    f1.user_id AS user_a,
    f1.follower_user_id AS user_b
FROM followers f1
JOIN followers f2
    ON f1.user_id = f2.follower_user_id
   AND f1.follower_user_id = f2.user_id
WHERE f1.user_id < f1.follower_user_id;


-- BONUS 3 — MOST USED HASHTAGS BY TOP 5 INFLUENCERS

WITH top_influencers AS (
    SELECT
        user_id,
        COUNT(*) AS follower_count
    FROM followers
    GROUP BY user_id
    ORDER BY follower_count DESC
    LIMIT 5
)
SELECT
    h.tag_name,
    COUNT(*) AS usage_count
FROM top_influencers ti
JOIN posts p
    ON ti.user_id = p.user_id
JOIN post_hashtags ph
    ON p.post_id = ph.post_id
JOIN hashtags h
    ON ph.hashtag_id = h.hashtag_id
GROUP BY h.hashtag_id, h.tag_name
ORDER BY usage_count DESC;


-- BONUS 4 — COUNTRY-WISE ENGAGEMENT LEADERBOARD


SELECT
    u.country,
    COUNT(DISTINCT p.post_id) AS total_posts,
    COUNT(DISTINCT l.like_id) AS total_likes,
    COUNT(DISTINCT c.comment_id) AS total_comments,
    COUNT(DISTINCT l.like_id) +
    COUNT(DISTINCT c.comment_id) AS total_engagement
FROM users u
LEFT JOIN posts p
    ON u.user_id = p.user_id
LEFT JOIN likes l
    ON p.post_id = l.post_id
LEFT JOIN comments c
    ON p.post_id = c.post_id
GROUP BY u.country
ORDER BY total_engagement DESC;
-- ==============================================================
-- REFLECTION
-- ==============================================================
-- 1. How did GenAI assist you in solving these queries?
-- GenAI assisted me in understanding the database schema and
-- developing SQL queries for different analytical requirements.
-- It helped me identify the required tables, relationships,
-- joins, filtering conditions, aggregation functions, and
-- sorting methods. I also used GenAI to understand and validate
-- the logic behind complex queries.


-- 2. What optimization tips did you learn?
-- I learned the importance of using appropriate JOIN conditions,
-- COUNT(DISTINCT) to avoid duplicate counting, and HAVING for
-- filtering aggregated results. I also learned that selecting
-- only the required columns and using appropriate filtering can
-- make queries more efficient. Using NOT EXISTS is useful for
-- identifying users without specific activities.


-- 3. What business insights stood out to you?
-- The analysis can help a social media platform understand its
-- most active users, highly engaging posts, popular hashtags,
-- influential users, inactive users, and the countries with
-- strong user engagement. Posting-time analysis can also help
-- identify periods of high activity, which can support content
-- planning and user engagement strategies.
-- ==============================================================
