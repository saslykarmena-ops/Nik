
-- ======================================================
-- Таблица 1: Users (Пользователи)
-- ======================================================
CREATE TABLE Users (
    id INT IDENTITY(1,1) PRIMARY KEY,
    username NVARCHAR(50) NOT NULL UNIQUE,
    email NVARCHAR(100) NOT NULL UNIQUE,
    password_hash NVARCHAR(255) NOT NULL,
    full_name NVARCHAR(100),
    role NVARCHAR(20) DEFAULT 'student',
    avatar_url NVARCHAR(255),
    registered_at DATETIME DEFAULT GETDATE(),
    last_login DATETIME NULL,
    is_active BIT DEFAULT 1,
    CONSTRAINT CHK_Users_role CHECK (role IN ('student', 'teacher', 'admin'))
);
GO

-- Создаем индексы
CREATE INDEX idx_users_email ON Users(email);
CREATE INDEX idx_users_username ON Users(username);
CREATE INDEX idx_users_role ON Users(role);
GO

-- ======================================================
-- Таблица 2: Courses (Курсы)
-- ======================================================
CREATE TABLE Courses (
    id INT IDENTITY(1,1) PRIMARY KEY,
    title NVARCHAR(200) NOT NULL,
    slug NVARCHAR(200) NOT NULL UNIQUE,
    description NVARCHAR(MAX),
    short_description NVARCHAR(500),
    teacher_id INT NOT NULL,
    category NVARCHAR(100),
    level NVARCHAR(20) DEFAULT 'beginner',
    price DECIMAL(10, 2) DEFAULT 0,
    duration_hours INT DEFAULT 0,
    lessons_count INT DEFAULT 0,
    thumbnail_url NVARCHAR(255),
    is_published BIT DEFAULT 0,
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME DEFAULT GETDATE(),
    CONSTRAINT CHK_Courses_level CHECK (level IN ('beginner', 'intermediate', 'advanced')),
    FOREIGN KEY (teacher_id) REFERENCES Users(id)
);
GO

-- Создаем индексы
CREATE INDEX idx_courses_teacher ON Courses(teacher_id);
CREATE INDEX idx_courses_category ON Courses(category);
CREATE INDEX idx_courses_level ON Courses(level);
CREATE INDEX idx_courses_slug ON Courses(slug);
CREATE INDEX idx_courses_published ON Courses(is_published);
GO

-- Создаем полнотекстовый поиск (для SQL Server требуется настройка)
-- Если полнотекстовый поиск не нужен, используем обычный LIKE
-- CREATE FULLTEXT CATALOG ft_catalog AS DEFAULT;
-- CREATE FULLTEXT INDEX ON Courses(title, description) KEY INDEX PK__Courses__3213E83F...;
GO

-- Триггер для автоматического обновления updated_at
CREATE TRIGGER trg_Courses_Update
ON Courses
AFTER UPDATE
AS
BEGIN
    UPDATE Courses
    SET updated_at = GETDATE()
    FROM Courses c
    INNER JOIN inserted i ON c.id = i.id;
END;
GO

-- ======================================================
-- Таблица 3: Comments (Комментарии к курсам)
-- ======================================================
CREATE TABLE Comments (
    id INT IDENTITY(1,1) PRIMARY KEY,
    user_id INT NOT NULL,
    course_id INT NOT NULL,
    parent_comment_id INT NULL,
    rating TINYINT NULL,
    content NVARCHAR(MAX) NOT NULL,
    is_approved BIT DEFAULT 0,
    likes_count INT DEFAULT 0,
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME DEFAULT GETDATE(),
    CONSTRAINT CHK_Comments_rating CHECK (rating >= 1 AND rating <= 5),
    FOREIGN KEY (user_id) REFERENCES Users(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES Courses(id) ON DELETE CASCADE,
    FOREIGN KEY (parent_comment_id) REFERENCES Comments(id)
);
GO

-- Создаем индексы
CREATE INDEX idx_comments_course ON Comments(course_id);
CREATE INDEX idx_comments_user ON Comments(user_id);
CREATE INDEX idx_comments_created ON Comments(created_at);
CREATE INDEX idx_comments_rating ON Comments(rating);
CREATE INDEX idx_comments_parent ON Comments(parent_comment_id);
GO

-- Триггер для обновления updated_at в Comments
CREATE TRIGGER trg_Comments_Update
ON Comments
AFTER UPDATE
AS
BEGIN
    UPDATE Comments
    SET updated_at = GETDATE()
    FROM Comments c
    INNER JOIN inserted i ON c.id = i.id;
END;
GO


-- ======================================================
-- Заполнение таблицы Users (20+ записей)
-- ======================================================
INSERT INTO Users (username, email, password_hash, full_name, role, avatar_url, is_active) VALUES
('ivan_petrov', 'ivan@example.com', 'hash123', 'Иван Петров', 'student', 'avatar1.jpg', 1),
('maria_s', 'maria@example.com', 'hash456', 'Мария Смирнова', 'student', 'avatar2.jpg', 1),
('alex_teacher', 'alex@school.com', 'hash789', 'Алексей Иванов', 'teacher', 'teacher1.jpg', 1),
('elena_k', 'elena@example.com', 'hash101', 'Елена Козлова', 'student', 'avatar3.jpg', 1),
('dm_teacher', 'dm@school.com', 'hash112', 'Дмитрий Соколов', 'teacher', 'teacher2.jpg', 1),
('olga_m', 'olga@example.com', 'hash131', 'Ольга Морозова', 'student', 'avatar4.jpg', 1),
('admin_site', 'admin@portal.com', 'admin_hash', 'Администратор', 'admin', 'admin.jpg', 1),
('sergey_n', 'sergey@example.com', 'hash415', 'Сергей Новиков', 'student', 'avatar5.jpg', 1),
('anna_v', 'anna@example.com', 'hash161', 'Анна Васильева', 'student', 'avatar6.jpg', 1),
('pavel_t', 'pavel@example.com', 'hash718', 'Павел Титов', 'student', 'avatar7.jpg', 1),
('teacher_irina', 'irina@school.com', 'hash919', 'Ирина Павлова', 'teacher', 'teacher3.jpg', 1),
('kristina_z', 'kristina@example.com', 'hash201', 'Кристина Зайцева', 'student', 'avatar8.jpg', 1),
('andrey_r', 'andrey@example.com', 'hash221', 'Андрей Романов', 'student', 'avatar9.jpg', 1),
('teacher_max', 'max@school.com', 'hash241', 'Максим Кузнецов', 'teacher', 'teacher4.jpg', 1),
('nina_d', 'nina@example.com', 'hash261', 'Нина Денисова', 'student', 'avatar10.jpg', 1),
('viktor_l', 'viktor@example.com', 'hash281', 'Виктор Лебедев', 'student', 'avatar11.jpg', 1),
('teacher_olga', 'olga.teacher@school.com', 'hash301', 'Ольга Федорова', 'teacher', 'teacher5.jpg', 1),
('yulia_m', 'yulia@example.com', 'hash321', 'Юлия Медведева', 'student', 'avatar12.jpg', 1),
('egor_k', 'egor@example.com', 'hash341', 'Егор Крылов', 'student', 'avatar13.jpg', 1),
('teacher_nik', 'nik@school.com', 'hash361', 'Николай Григорьев', 'teacher', 'teacher6.jpg', 1),
('tatyana_r', 'tatyana@example.com', 'hash381', 'Татьяна Русакова', 'student', 'avatar14.jpg', 1),
('mikhail_s', 'mikhail@example.com', 'hash401', 'Михаил Степанов', 'student', 'avatar15.jpg', 1);
GO

-- ======================================================
-- Заполнение таблицы Courses (20+ записей)
-- ======================================================
INSERT INTO Courses (title, slug, description, short_description, teacher_id, category, level, price, duration_hours, lessons_count, thumbnail_url, is_published) VALUES
('Python для начинающих', 'python-beginner', 'Полный курс по Python с нуля. Изучите основы программирования.', 'Освойте Python за 4 недели', 3, 'Programming', 'beginner', 0, 40, 25, 'python.jpg', 1),
('Веб-разработка на React', 'react-course', 'Создание современных веб-приложений на React', 'React с нуля до профи', 5, 'Web Development', 'intermediate', 4990, 60, 35, 'react.jpg', 1),
('Английский для IT', 'english-for-it', 'Английский язык для разработчиков и тестировщиков', 'Technical English', 11, 'Languages', 'intermediate', 2990, 30, 20, 'english.jpg', 1),
('Data Science с нуля', 'data-science-beginner', 'Введение в анализ данных и машинное обучение', 'Станьте Data Scientist', 5, 'Data Science', 'beginner', 9990, 80, 45, 'datascience.jpg', 1),
('SQL для анализа данных', 'sql-for-analytics', 'Научитесь работать с базами данных профессионально', 'SQL от простого к сложному', 14, 'Databases', 'intermediate', 1990, 25, 18, 'sql.jpg', 1),
('JavaScript: Продвинутый уровень', 'js-advanced', 'Замыкания, прототипы, асинхронность и многое другое', 'Прокачайте JS', 3, 'Programming', 'advanced', 3990, 35, 22, 'js.jpg', 1),
('Django для бэкенда', 'django-backend', 'Создание серверной части на Django', 'Full-stack на Django', 17, 'Web Development', 'intermediate', 5990, 50, 30, 'django.jpg', 1),
('Алгоритмы и структуры данных', 'algorithms', 'Подготовка к собеседованиям в топовые компании', 'Алгоритмы для успешного интервью', 5, 'Computer Science', 'advanced', 6990, 70, 40, 'algo.jpg', 1),
('HTML/CSS для начинающих', 'html-css-beginner', 'Верстка сайтов с нуля', 'Создайте свой первый сайт', 11, 'Web Development', 'beginner', 0, 20, 15, 'htmlcss.jpg', 1),
('Node.js и Express', 'nodejs-express', 'Бэкенд на JavaScript', 'JavaScript на сервере', 14, 'Web Development', 'intermediate', 4490, 45, 28, 'nodejs.jpg', 1),
('Машинное обучение', 'ml-course', 'Введение в ML с практикой на Python', 'Machine Learning базовый курс', 5, 'Data Science', 'advanced', 12990, 90, 50, 'ml.jpg', 1),
('Git и GitHub', 'git-course', 'Система контроля версий для разработчиков', 'Git для командной работы', 3, 'DevOps', 'beginner', 0, 15, 12, 'git.jpg', 1),
('UX/UI дизайн', 'uxui-design', 'Основы проектирования интерфейсов', 'Станьте дизайнером', 17, 'Design', 'beginner', 3490, 30, 20, 'uxui.jpg', 1),
('TypeScript', 'typescript-course', 'Типизированный JavaScript для больших проектов', 'TypeScript от А до Я', 3, 'Programming', 'intermediate', 2990, 25, 16, 'ts.jpg', 1),
('MongoDB', 'mongodb-course', 'NoSQL базы данных для современных приложений', 'MongoDB с примерами', 14, 'Databases', 'intermediate', 2490, 20, 14, 'mongo.jpg', 1),
('Kubernetes', 'k8s-course', 'Контейнеризация и оркестрация', 'K8s для DevOps', 5, 'DevOps', 'advanced', 7990, 55, 32, 'k8s.jpg', 1),
('Figma для дизайнеров', 'figma-course', 'Дизайн интерфейсов в Figma', 'Профессиональная работа в Figma', 11, 'Design', 'beginner', 1990, 18, 12, 'figma.jpg', 1),
('Тестирование ПО', 'qa-course', 'Ручное и автоматизированное тестирование', 'Станьте QA инженером', 17, 'QA', 'intermediate', 4490, 40, 25, 'qa.jpg', 1),
('Vue.js', 'vuejs-course', 'Фреймворк Vue.js для frontend', 'Vue с нуля', 3, 'Web Development', 'beginner', 3490, 35, 20, 'vue.jpg', 1),
('PostgreSQL', 'postgresql-course', 'Продвинутая работа с PostgreSQL', 'PostgreSQL для профи', 14, 'Databases', 'advanced', 3990, 28, 19, 'postgres.jpg', 1);
GO

-- ======================================================
-- Заполнение таблицы Comments (20+ записей)
-- ======================================================
INSERT INTO Comments (user_id, course_id, parent_comment_id, rating, content, is_approved, likes_count) VALUES
(1, 1, NULL, 5, 'Отличный курс! Всё понятно и структурировано.', 1, 12),
(2, 1, NULL, 4, 'Хороший курс, но хотелось бы больше практики.', 1, 5),
(3, 1, 1, NULL, 'Спасибо за отзыв! Рады, что вам понравилось.', 1, 8),
(4, 2, NULL, 5, 'React раскрыт отлично, спасибо автору!', 1, 15),
(1, 3, NULL, 3, 'Английский неплохой, но мало технических терминов.', 1, 2),
(6, 4, NULL, 5, 'Data Science - это сложно, но здесь объясняют доступно.', 1, 20),
(7, 5, NULL, 4, 'SQL полезен для аналитики, рекомендую.', 1, 7),
(8, 6, NULL, 4, 'Продвинутый JS - супер, но нужно базовое понимание.', 1, 9),
(9, 2, NULL, 5, 'Лучший курс по React на русском!', 1, 25),
(10, 7, NULL, 3, 'Django хорош, но устаревшие примеры.', 1, 3),
(12, 8, NULL, 5, 'Алгоритмы - мастхэв для любого разработчика.', 1, 18),
(13, 9, NULL, 5, 'HTML/CSS - идеально для новичков.', 1, 6),
(15, 10, NULL, 4, 'Node.js норм, но Express стоило бы глубже.', 1, 4),
(16, 11, NULL, 5, 'ML курс - огонь! Много практики.', 1, 30),
(18, 12, NULL, 4, 'Git нужен всем, курс короткий и ёмкий.', 1, 11),
(19, 13, NULL, 4, 'UX/UI хорош, но мало про тестирование дизайна.', 1, 5),
(20, 14, NULL, 5, 'TypeScript - любовь с первого урока.', 1, 14),
(21, 15, NULL, 3, 'MongoDB неплохо, но сравнения с SQL не хватает.', 1, 2),
(22, 16, NULL, 5, 'Kubernetes сложен, но объяснения супер.', 1, 19),
(1, 17, NULL, 5, 'Figma - легко и понятно.', 1, 8),
(2, 18, NULL, 4, 'QA курс хорош для старта карьеры.', 1, 10),
(3, 19, NULL, 5, 'Vue.js - отличная альтернатива React.', 1, 13),
(4, 20, NULL, 5, 'PostgreSQL - самый лучший курс по БД!', 1, 22);
GO