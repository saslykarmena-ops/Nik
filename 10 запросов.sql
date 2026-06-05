-- 1. Топ-5 курсов по средней оценке (рейтингу)
SELECT TOP 5 
    c.title, 
    AVG(CAST(cm.rating AS FLOAT)) AS avg_rating, 
    COUNT(cm.id) AS reviews_count
FROM Courses c
LEFT JOIN Comments cm ON c.id = cm.course_id
WHERE cm.is_approved = 1
GROUP BY c.id, c.title
ORDER BY avg_rating DESC;
GO

-- 2. Активные пользователи, которые оставили больше всего комментариев
SELECT TOP 10 
    u.username, 
    COUNT(cm.id) AS comments_count
FROM Users u
INNER JOIN Comments cm ON u.id = cm.user_id
WHERE u.is_active = 1
GROUP BY u.id, u.username
ORDER BY comments_count DESC;
GO

-- 3. Курсы с количеством комментариев и средней оценкой (только опубликованные)
SELECT 
    c.title, 
    c.level,
    c.price,
    COUNT(cm.id) AS total_comments,
    ISNULL(AVG(CAST(cm.rating AS FLOAT)), 0) AS avg_rating
FROM Courses c
LEFT JOIN Comments cm ON c.id = cm.course_id AND cm.is_approved = 1
WHERE c.is_published = 1
GROUP BY c.id, c.title, c.level, c.price
ORDER BY avg_rating DESC;
GO

-- 4. Преподаватели и количество их курсов
SELECT 
    u.full_name, 
    COUNT(c.id) AS courses_count
FROM Users u
INNER JOIN Courses c ON u.id = c.teacher_id
WHERE u.role = 'teacher'
GROUP BY u.id, u.full_name
ORDER BY courses_count DESC;
GO

-- 5. Последние 10 комментариев с именами пользователей и названиями курсов
SELECT TOP 10
    u.username,
    c.title AS course_title,
    cm.content,
    cm.rating,
    cm.created_at
FROM Comments cm
INNER JOIN Users u ON cm.user_id = u.id
INNER JOIN Courses c ON cm.course_id = c.id
WHERE cm.is_approved = 1
ORDER BY cm.created_at DESC;
GO

-- 6. Самые обсуждаемые курсы (по количеству комментариев)
SELECT TOP 5 
    c.title, 
    COUNT(cm.id) AS discussion_count
FROM Courses c
INNER JOIN Comments cm ON c.id = cm.course_id
GROUP BY c.id, c.title
ORDER BY discussion_count DESC;
GO

-- 7. Бесплатные курсы (price = 0) с высоким рейтингом (>4)
SELECT 
    c.title, 
    c.level, 
    AVG(CAST(cm.rating AS FLOAT)) AS avg_rating
FROM Courses c
LEFT JOIN Comments cm ON c.id = cm.course_id
WHERE c.price = 0 AND c.is_published = 1
GROUP BY c.id, c.title, c.level
HAVING AVG(CAST(cm.rating AS FLOAT)) > 4 OR AVG(CAST(cm.rating AS FLOAT)) IS NULL
ORDER BY avg_rating DESC;
GO

-- 8. Пользователи, которые не оставили ни одного комментария
SELECT 
    u.username, 
    u.registered_at
FROM Users u
LEFT JOIN Comments cm ON u.id = cm.user_id
WHERE cm.id IS NULL AND u.role = 'student'
ORDER BY u.registered_at DESC;
GO

-- 9. Иерархия комментариев (ответы на комментарии) для конкретного курса (курс с id=1)
SELECT 
    cm1.id AS comment_id,
    u1.username AS author,
    cm1.content,
    cm2.id AS reply_id,
    u2.username AS reply_author,
    cm2.content AS reply_content
FROM Comments cm1
LEFT JOIN Comments cm2 ON cm1.id = cm2.parent_comment_id
LEFT JOIN Users u1 ON cm1.user_id = u1.id
LEFT JOIN Users u2 ON cm2.user_id = u2.id
WHERE cm1.course_id = 1 AND cm1.parent_comment_id IS NULL
ORDER BY cm1.created_at;
GO

-- 10. Статистика по уровням сложности курсов (исправлено: убрано FIELD)
SELECT 
    level,
    COUNT(*) AS courses_count,
    AVG(price) AS avg_price,
    AVG(duration_hours) AS avg_duration
FROM Courses
WHERE is_published = 1
GROUP BY level
ORDER BY 
    CASE level
        WHEN 'beginner' THEN 1
        WHEN 'intermediate' THEN 2
        WHEN 'advanced' THEN 3
        ELSE 4
    END;
GO