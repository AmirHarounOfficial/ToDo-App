-- SQL Queries for ToDo List System

-- 1. Query to retrieve tasks for a specific user and column
SELECT 
    t.id,
    t.title,
    t.description,
    t.column,
    t.created_at,
    t.updated_at,
    u.username
FROM task t
JOIN user u ON t.user_id = u.id
WHERE u.id = ? AND t.column = ?
ORDER BY t.created_at DESC;

-- Example usage:
-- SELECT t.id, t.title, t.description, t.column, t.created_at, t.updated_at, u.username
-- FROM task t
-- JOIN user u ON t.user_id = u.id
-- WHERE u.id = 1 AND t.column = 'In Progress'
-- ORDER BY t.created_at DESC;

-- 2. Query to count tasks in each column
SELECT 
    t.column,
    COUNT(*) as task_count
FROM task t
GROUP BY t.column
ORDER BY 
    CASE t.column
        WHEN 'Backlog' THEN 1
        WHEN 'In Progress' THEN 2
        WHEN 'Review' THEN 3
        WHEN 'Done' THEN 4
        ELSE 5
    END;

-- 3. Query to list all tasks with related user/column info using JOINs
SELECT 
    t.id as task_id,
    t.title,
    t.description,
    t.column,
    t.created_at as task_created,
    t.updated_at as task_updated,
    u.id as user_id,
    u.username,
    u.email,
    COUNT(t2.id) as user_total_tasks
FROM task t
JOIN user u ON t.user_id = u.id
LEFT JOIN task t2 ON t2.user_id = u.id
GROUP BY t.id, t.title, t.description, t.column, t.created_at, t.updated_at, u.id, u.username, u.email
ORDER BY t.created_at DESC;

-- Additional useful queries:

-- 4. Query to get task distribution by user
SELECT 
    u.username,
    u.email,
    COUNT(t.id) as total_tasks,
    SUM(CASE WHEN t.column = 'Backlog' THEN 1 ELSE 0 END) as backlog_count,
    SUM(CASE WHEN t.column = 'In Progress' THEN 1 ELSE 0 END) as in_progress_count,
    SUM(CASE WHEN t.column = 'Review' THEN 1 ELSE 0 END) as review_count,
    SUM(CASE WHEN t.column = 'Done' THEN 1 ELSE 0 END) as done_count
FROM user u
LEFT JOIN task t ON u.id = t.user_id
GROUP BY u.id, u.username, u.email
ORDER BY total_tasks DESC;

-- 5. Query to get recent activity (tasks created or updated in last 7 days)
SELECT 
    t.id,
    t.title,
    t.column,
    u.username,
    t.created_at,
    t.updated_at,
    CASE 
        WHEN DATE(t.created_at) = DATE(t.updated_at) THEN 'Created'
        ELSE 'Updated'
    END as activity_type
FROM task t
JOIN user u ON t.user_id = u.id
WHERE t.updated_at >= DATE('now', '-7 days')
ORDER BY t.updated_at DESC;

