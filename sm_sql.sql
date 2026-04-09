create database Social_Media_Analytics;
use Social_Media_Analytics;
create table users(user_id int auto_increment PRIMARY KEY,username varchar(50) NOT NULL UNIQUE,join_date date,bio varchar(255));
create table posts(post_id INT auto_increment primary key,user_id int,content text,post_date datetime,foreign key (user_id) references users(user_id));
create table comments(comment_id int auto_increment primary key,post_id int ,user_id int,comment_text text,comment_date datetime,foreign key (post_id)references posts(post_id),FOREIGN KEY(user_id) references users(user_id));
create table likes(like_id int auto_increment primary key,post_id int,user_id int,like_date datetime,foreign key (post_id)references posts(post_id),FOREIGN KEY(user_id) references users(user_id));
create table follow(follower_id int,followee_id int,follow_date datetime,primary key (follower_id,followee_id),foreign key (follower_id) references users(user_id),foreign key (followee_id)references users(user_id));

INSERT INTO users (username, join_date, bio) VALUES
('alice', '2024-01-10', 'Food lover'),
('bob', '2024-02-15', 'Tech blogger'),
('charlie', '2024-03-01', 'Traveler'),
('david', '2024-03-20', 'Photographer'),
('emma', '2024-04-05', 'Artist');
select * from users;
INSERT INTO posts (user_id, content, post_date) VALUES
(1, 'My first post!', '2024-05-01'),
(1, 'Trying new recipes', '2024-05-10'),
(2, 'Learning SQL today', '2024-05-03'),
(3, 'Traveling to Goa!', '2024-05-04'),
(4, 'Sunset photography', '2024-05-02'),
(5, 'My sketchbook update', '2024-05-06'),
(2, 'Tech gadgets review', '2024-05-08');
select * from posts;
INSERT INTO comments (post_id, user_id, comment_text, comment_date) VALUES
(1, 2, 'Nice post!', '2024-05-02'),
(1, 3, 'Great start!', '2024-05-02'),
(2, 4, 'Looks delicious!', '2024-05-11'),
(3, 1, 'Keep learning!', '2024-05-04'),
(4, 2, 'Enjoy your trip!', '2024-05-05'),
(5, 3, 'Beautiful picture!', '2024-05-03'),
(7, 5, 'Good review!', '2024-05-09');
select * from comments;
INSERT INTO likes (post_id, user_id, like_date) VALUES
(1, 3, '2024-05-02'),
(1, 4, '2024-05-03'),
(2, 2, '2024-05-11'),
(3, 1, '2024-05-04'),
(4, 5, '2024-05-05'),
(5, 1, '2024-05-03'),
(7, 3, '2024-05-09'),
(7, 4, '2024-05-09'),
(7, 1, '2024-05-10');
select * from likes;
INSERT INTO follow (follower_id, followee_id, follow_date) VALUES
(1, 2, '2024-05-01'),
(2, 1, '2024-05-01'),   -- mutual follow
(1, 3, '2024-05-02'),
(3, 1, '2024-05-02'),   -- mutual follow
(2, 3, '2024-05-03'),
(3, 4, '2024-05-04'),
(4, 5, '2024-05-05'),
(5, 4, '2024-05-05'),   -- mutual follow
(5, 1, '2024-05-06');
select * from follow;
# 1. total number of posts made by each user

SELECT u.username, COUNT(p.post_id) AS total_posts
FROM users u
LEFT JOIN posts p ON u.user_id = p.user_id
GROUP BY u.user_id;

#2 .average number of likes per post

SELECT p.post_id, COUNT(l.like_id) AS total_likes,
       (COUNT(l.like_id)) AS avg_likes_per_post
FROM posts p
LEFT JOIN likes l ON p.post_id = l.post_id
GROUP BY p.post_id;

#3.identify the most active user (posts+comment+likes)

SELECT u.username,
       (COALESCE(p.post_count,0) + COALESCE(c.comment_count,0) + COALESCE(l.like_count,0)) AS activity_score
FROM users u
LEFT JOIN (
    SELECT user_id, COUNT(*) AS post_count FROM posts GROUP BY user_id
) p ON u.user_id = p.user_id
LEFT JOIN (
    SELECT user_id, COUNT(*) AS comment_count FROM comments GROUP BY user_id
) c ON u.user_id = c.user_id
LEFT JOIN (
    SELECT user_id, COUNT(*) AS like_count FROM likes GROUP BY user_id
) l ON u.user_id = l.user_id
ORDER BY activity_score DESC
LIMIT 1;

#4.4.List all comments on a specific user's posts.

SELECT c.comment_text, c.comment_date, u.username AS commenter
FROM comments c
JOIN posts p ON c.post_id = p.post_id
JOIN users u ON c.user_id = u.user_id
WHERE p.user_id = 1;

#5.5.Find users who have not made any posts (inactive users).

SELECT u.username
FROM users u
LEFT JOIN posts p ON u.user_id = p.user_id
WHERE p.post_id IS NULL;

#6.6.Find the post with the highest number of comments.

SELECT p.post_id, COUNT(c.comment_id) AS comment_count
FROM posts p
LEFT JOIN comments c ON p.post_id = c.post_id
GROUP BY p.post_id
ORDER BY comment_count DESC
LIMIT 1;

#7.7.Calculate the number of new followers gained per user per month.

SELECT followee_id AS user_id,
       DATE_FORMAT(follow_date, '%Y-%m') AS month,
       COUNT(*) AS new_followers
FROM follow
GROUP BY followee_id, DATE_FORMAT(follow_date, '%Y-%m');

#8.8.Identify users who are followed by more than 2 people.

SELECT u.username, COUNT(f.follower_id) AS total_followers
FROM users u
JOIN follow f ON u.user_id = f.followee_id
GROUP BY u.user_id
HAVING COUNT(f.follower_id) > 2;

#9.9.List the top 3 posts with the highest engagement (likes + comments).

SELECT p.post_id,
       (COUNT(DISTINCT l.like_id) + COUNT(DISTINCT c.comment_id)) AS engagement
FROM posts p
LEFT JOIN likes l ON p.post_id = l.post_id
LEFT JOIN comments c ON p.post_id = c.post_id
GROUP BY p.post_id
ORDER BY engagement DESC
LIMIT 3;

#10.10.Find mutual follows (pairs of users who follow each other).

SELECT u1.username AS userA, u2.username AS userB
FROM follow f1
JOIN follow f2 ON f1.follower_id = f2.followee_id 
               AND f1.followee_id = f2.follower_id
JOIN users u1 ON f1.follower_id = u1.user_id
JOIN users u2 ON f1.followee_id = u2.user_id;

















































































































































