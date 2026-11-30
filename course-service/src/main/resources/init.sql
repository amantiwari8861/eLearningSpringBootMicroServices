-- course-service startup seed data for course_db.
-- Generated from catalog/learning-data.json and catalog/course-curriculum.json.
-- Schema target: columns generated from the JPA entities in this module.
-- Usage: psql -X -h localhost -p 5432 -U <user> -d course_db -f init.sql
-- Idempotent: fixed UUIDs + ON CONFLICT DO NOTHING make re-runs safe.
-- Seed totals: 50 catalogue items (38 courses, 12 blogs), 168 modules, 504 lessons.
-- Enum strings match CourseLevel, CourseStatus, CatalogItemType and LessonType constants.
-- The instructor_user_id is the dummy UUID used by auth-service/src/main/resources/init.sql.

BEGIN;

-- Lesson content is stored as text. Older databases used a PostgreSQL large-object oid.
-- The body is single-quoted because Spring's SQL script splitter does not understand dollar quotes.
DO 'BEGIN
    IF EXISTS (
        SELECT 1
          FROM information_schema.columns
         WHERE table_schema = ''public''
           AND table_name = ''lessons''
           AND column_name = ''content''
           AND data_type = ''oid''
    ) THEN
        ALTER TABLE public.lessons
            ALTER COLUMN content TYPE text
            USING CASE WHEN content IS NULL THEN NULL ELSE convert_from(lo_get(content), ''UTF8'') END;
    END IF;
END';

-- Dummy validation fixture used by older integration checks.
INSERT INTO public.categories
    (id, name, slug, description, image_url, active, created_at, updated_at, version)
VALUES
    ('76d525f7-5565-5277-a400-14417ef51116',
     'Dummy Validation Category', 'dummy-validation-category', 'Dummy category',
     'https://example.invalid/cat.png', TRUE,
     '2026-11-25T12:00:00+00:00', '2026-11-25T12:00:00+00:00', 0)
ON CONFLICT (name) DO NOTHING;

INSERT INTO public.courses
    (id, instructor_user_id, category_id, title, slug, description, level,
     price, status, thumbnail_url, created_at, updated_at, version)
SELECT
    '73c2cce6-321c-500c-b9b1-de59ff8c8cd1',
    '0f158e06-2d29-5d67-8c27-68b42ac92364',
    c.id,
    'Dummy Validation Course', 'dummy-validation-course', 'Dummy course',
    'BEGINNER', 199.98, 'PUBLISHED', 'https://example.invalid/thumb.png',
    '2026-11-25T12:00:00+00:00', '2026-11-25T12:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'dummy-validation-category'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT
    '2182d206-d1ee-5e25-b38e-e4af984ee513',
    c.id, 1, 'Dummy Module 1', 'Dummy module',
    '2026-11-25T12:00:00+00:00', '2026-11-25T12:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'dummy-validation-course'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, duration_in_seconds, free_preview,
     video_url, resource_url, created_at, updated_at, version)
SELECT
    'c7f9e2c9-1cdd-5d20-b091-955a336bc532',
    m.id, 1, 'Dummy Lesson 1', 'VIDEO', 600, TRUE,
    'https://example.invalid/video.mp4', NULL,
    '2026-11-25T12:00:00+00:00', '2026-11-25T12:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dummy-validation-course' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

-- Catalogue categories.
INSERT INTO public.categories
    (id, name, slug, description, image_url, active, created_at, updated_at, version)
VALUES ('daa305fc-278d-53d2-a7eb-2c594d19a715', 'Artificial Intelligence', 'artificial-intelligence', 'Catalogue category for Artificial Intelligence', 'https://admin.ducatindia.com/course/1780919549198Generative%20AI.png', TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0)
ON CONFLICT (name) DO NOTHING;

INSERT INTO public.categories
    (id, name, slug, description, image_url, active, created_at, updated_at, version)
VALUES ('d41f82c5-0ce9-5d47-86f6-d3d411bc9a66', 'Cloud Computing', 'cloud-computing', 'Catalogue category for Cloud Computing', 'https://admin.ducatindia.com/course/1780919522328MERN%20Stack%20(1).png', TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0)
ON CONFLICT (name) DO NOTHING;

INSERT INTO public.categories
    (id, name, slug, description, image_url, active, created_at, updated_at, version)
VALUES ('93313a95-1607-524a-a6f4-d99b01a00ce3', 'Cyber Security', 'cyber-security', 'Catalogue category for Cyber Security', 'https://admin.ducatindia.com/course/1780918837628Cyber%20Security%20%2B%20Gen%20AI.png', TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0)
ON CONFLICT (name) DO NOTHING;

INSERT INTO public.categories
    (id, name, slug, description, image_url, active, created_at, updated_at, version)
VALUES ('9f210742-8212-5fc1-afd2-0764083b9e9c', 'Data', 'data', 'Catalogue category for Data', 'https://admin.ducatindia.com/course/1780919220905Power%20BI%20image.png', TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0)
ON CONFLICT (name) DO NOTHING;

INSERT INTO public.categories
    (id, name, slug, description, image_url, active, created_at, updated_at, version)
VALUES ('cdb73b01-d71c-54f4-9366-842ff919eb5e', 'Data Analytics', 'data-analytics', 'Catalogue category for Data Analytics', 'https://admin.ducatindia.com/course/1780919220905Power%20BI%20image.png', TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0)
ON CONFLICT (name) DO NOTHING;

INSERT INTO public.categories
    (id, name, slug, description, image_url, active, created_at, updated_at, version)
VALUES ('753d1f07-87e2-542b-aae7-a22146254c66', 'Data Science', 'data-science', 'Catalogue category for Data Science', 'https://admin.ducatindia.com/course/1780919405143Data%20Science.png', TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0)
ON CONFLICT (name) DO NOTHING;

INSERT INTO public.categories
    (id, name, slug, description, image_url, active, created_at, updated_at, version)
VALUES ('1e8c6da2-b8a2-50de-ad81-ca253bfd417c', 'Design', 'design', 'Catalogue category for Design', 'https://admin.ducatindia.com/course/1780918757825AutoCAD%20(1)%20(1).png', TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0)
ON CONFLICT (name) DO NOTHING;

INSERT INTO public.categories
    (id, name, slug, description, image_url, active, created_at, updated_at, version)
VALUES ('5c80ff4a-82da-5177-9773-5dd3c8b86e8b', 'DevOps', 'devops', 'Catalogue category for DevOps', 'https://admin.ducatindia.com/course/1780919522328MERN%20Stack%20(1).png', TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0)
ON CONFLICT (name) DO NOTHING;

INSERT INTO public.categories
    (id, name, slug, description, image_url, active, created_at, updated_at, version)
VALUES ('921cb6ea-3810-5bef-b9db-af8c6a0bd4b2', 'IT Infrastructure', 'it-infrastructure', 'Catalogue category for IT Infrastructure', 'https://admin.ducatindia.com/course/1780918837628Cyber%20Security%20%2B%20Gen%20AI.png', TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0)
ON CONFLICT (name) DO NOTHING;

INSERT INTO public.categories
    (id, name, slug, description, image_url, active, created_at, updated_at, version)
VALUES ('ac2106e6-bae8-5922-86ca-db1be4e5b0f9', 'Java', 'java', 'Catalogue category for Java', 'https://admin.ducatindia.com/blog/1758877845791top%205%20java%20training%20institute%20in%20gurgaon.png', TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0)
ON CONFLICT (name) DO NOTHING;

INSERT INTO public.categories
    (id, name, slug, description, image_url, active, created_at, updated_at, version)
VALUES ('1e18b0a6-f5c7-5295-86d0-f0333a9850d9', 'Machine Learning', 'machine-learning', 'Catalogue category for Machine Learning', 'https://admin.ducatindia.com/blog/1758980495399TOP%2010%20MACHINE%20LEARNING%20INSTITUTE%20IN%20DELHI%20NCR.png', TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0)
ON CONFLICT (name) DO NOTHING;

INSERT INTO public.categories
    (id, name, slug, description, image_url, active, created_at, updated_at, version)
VALUES ('e8a695e9-4b25-5458-948b-a405c6a15452', 'Marketing', 'marketing', 'Catalogue category for Marketing', 'https://admin.ducatindia.com/course/1780918932958Advaced%20Digital%20Marketing.png', TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0)
ON CONFLICT (name) DO NOTHING;

INSERT INTO public.categories
    (id, name, slug, description, image_url, active, created_at, updated_at, version)
VALUES ('3addd188-8a49-5b02-9750-5d3e20f5cf15', 'MERN Stack', 'mern-stack', 'Catalogue category for MERN Stack', 'https://admin.ducatindia.com/blog/1758982420809TOP%2010%20MERN%20INSTITUTE%20IN%20DELHI%20NCR.png', TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0)
ON CONFLICT (name) DO NOTHING;

INSERT INTO public.categories
    (id, name, slug, description, image_url, active, created_at, updated_at, version)
VALUES ('a08227dd-51d0-5bc2-a06b-98f2d31a98a6', 'Programming', 'programming', 'Catalogue category for Programming', 'https://admin.ducatindia.com/course/1780918885135JAVA%20Fullstack.png', TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0)
ON CONFLICT (name) DO NOTHING;

INSERT INTO public.categories
    (id, name, slug, description, image_url, active, created_at, updated_at, version)
VALUES ('c47cd363-44ed-5aee-b4cb-33d1cee50b9f', 'Python', 'python', 'Catalogue category for Python', 'https://admin.ducatindia.com/blog/1758980237007Top%2010%20Python%20Trainnig%20institute%20in%20Delhi%20NCR.png', TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0)
ON CONFLICT (name) DO NOTHING;

INSERT INTO public.categories
    (id, name, slug, description, image_url, active, created_at, updated_at, version)
VALUES ('d17f8941-0b67-51d8-b015-587423d98a50', 'Software Testing', 'software-testing', 'Catalogue category for Software Testing', 'https://admin.ducatindia.com/course/1780919496360Software%20Testing%20Course.png', TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0)
ON CONFLICT (name) DO NOTHING;


-- Published catalogue items. The slug is the idempotency key.
INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '3f820e5d-5630-5447-b78e-2c1426edd0a9', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'AUTOCAD', 'autocadtraining', 'Learn 2D drafting, 3D modeling and professional AutoCAD design workflows.', 'BEGINNER', 15000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780918757825AutoCAD%20(1)%20(1).png', 'COURSE', 'CAD Design', '2.5 Months', 4.7, 1240, '/autocadtraining', FALSE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'design'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT 'f6e49d9b-cf90-50d5-b5c3-f6e0aba5c567', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'CYBER SECURITY + GEN AI', 'cyber-security-training-course-in-noida', 'Learn cybersecurity fundamentals, security practices and AI-powered security concepts.', 'ADVANCED', 45000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780918837628Cyber%20Security%20%2B%20Gen%20AI.png', 'COURSE', 'AI Security', '6 Months', 4.8, 1850, '/cyber-security-training-course-in-noida', TRUE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'cyber-security'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT 'a8a14a1a-3f87-50d6-a90c-7f9447cf5669', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'JAVA FULL STACK DEVELOPER + GEN AI', 'javafullstackdeveloper', 'Build enterprise web applications using Java, Spring Boot, frontend technologies and generative AI.', 'ADVANCED', 55000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780918885135JAVA%20Fullstack.png', 'COURSE', 'Full Stack Development', '6 Months', 4.9, 3240, '/javafullstackdeveloper', TRUE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'programming'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT 'f5c12825-eafb-5098-8467-ca1a06526f2f', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'ADVANCE DIGITAL MARKETING', 'advance-digital-marketing-course', 'Master SEO, paid advertising, analytics, social media and digital marketing strategy.', 'INTERMEDIATE', 35000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780918932958Advaced%20Digital%20Marketing.png', 'COURSE', 'Digital Marketing', '6 Months', 4.6, 2100, '/advance-digital-marketing-course', FALSE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'marketing'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '8dbf9a3b-d21c-5360-9612-8462c206867a', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'MIS + PowerBi', 'powerbitraininginnoida', 'Learn Excel MIS reporting, dashboard development, Power BI and business reporting.', 'BEGINNER', 20000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919220905Power%20BI%20image.png', 'COURSE', 'Business Intelligence', '3 Months', 4.7, 1650, '/powerbitraininginnoida', FALSE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'data-analytics'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '3da4249c-8e06-5005-b385-9dcd1baed7e0', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'DATA ANALYTICS USING PYTHON', 'dataanalyticsusingpython', 'Analyze datasets using Python, Pandas, visualization and statistical techniques.', 'INTERMEDIATE', 40000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919263220Data%20Analytics%20(1).png', 'COURSE', 'Python Analytics', '6 Months', 4.8, 2450, '/dataanalyticsusingpython', TRUE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'data-analytics'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT 'bdba1197-22af-5f4b-8753-d9a75ef810e7', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'PYTHON TRAINING COURSE', 'pythontraining', 'Learn Python programming, object-oriented concepts, functions and practical coding.', 'BEGINNER', 18000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919301584Python%20Course.png', 'COURSE', 'Python Development', '2.5 Months', 4.7, 2800, '/pythontraining', FALSE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'programming'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT 'e7fe6284-20e4-58ca-af5b-3b788940a7c2', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'UI/UX DESIGNING', 'ui-ux-design-course', 'Learn user research, wireframing, prototyping and user-centered interface design.', 'BEGINNER', 35000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919330554UIUX%20Design.png', 'COURSE', 'UI UX', '6 Months', 4.8, 1940, '/ui-ux-design-course', TRUE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'design'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '3fb030b3-63f8-5d7c-a0a6-f5294f2efedd', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'BUSINESS ANALYTICS', 'business-analytics', 'Use data-driven decision-making, business metrics, Excel and analytical techniques.', 'INTERMEDIATE', 30000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919370500Business%20Analytics.png', 'COURSE', 'Business Intelligence', '4 Months', 4.6, 1320, '/business-analytics', FALSE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'data-analytics'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '13cdf4de-6137-5c56-9301-f124fedf136e', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'DATA SCIENCE PRO', 'data-science-professional-training', 'Learn advanced data science, statistics, machine learning and predictive analytics.', 'ADVANCED', 65000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919405143Data%20Science.png', 'COURSE', 'Machine Learning', '9 Months', 4.9, 1820, '/data-science-professional-training', TRUE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'data-science'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '1276022f-a077-5955-85d6-b240bc462d57', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, '.NET (CORE .NET + ADVANCE .NET)', 'dotnetraining', 'Develop modern applications using C#, .NET Core, APIs and advanced .NET concepts.', 'INTERMEDIATE', 35000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919434615NET.png', 'COURSE', 'Dot Net Development', '4 Months', 4.7, 1460, '/dotnetraining', FALSE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'programming'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '34ca02a1-12ee-5ecd-8fc9-4ba40c49d93e', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'JAVA EXPERT', 'best-java-training-in-noida', 'Master Core Java, advanced Java, collections, multithreading and backend development.', 'ADVANCED', 40000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919461830Java%20Expert.png', 'COURSE', 'Java Development', '6 Months', 4.8, 2600, '/best-java-training-in-noida', TRUE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'programming'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT 'e892a53e-7c76-5e82-b656-7ae5875b7543', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'SOFTWARE TESTING COURSE', 'sqttraining', 'Learn manual testing, automation testing, test cases and software quality assurance.', 'BEGINNER', 28000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919496360Software%20Testing%20Course.png', 'COURSE', 'QA Automation', '4 Months', 4.8, 3100, '/sqttraining', TRUE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'software-testing'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT 'bf6ba35b-79e5-5d84-ae43-fb50d01e25da', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'MERN STACK + GEN AI', 'merntraining', 'Build full-stack applications using MongoDB, Express, React, Node.js and Gen AI.', 'ADVANCED', 50000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919522328MERN%20Stack%20(1).png', 'COURSE', 'Full Stack Development', '6 Months', 4.9, 2750, '/merntraining', TRUE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'programming'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '83b1341c-af7d-5a8e-b5ed-db5434d3278b', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'GENERATIVE AI', 'generative-ai', 'Explore generative AI, LLMs, prompt engineering and AI-powered application development.', 'INTERMEDIATE', 45000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919549198Generative%20AI.png', 'COURSE', 'Generative AI', '6 Months', 4.9, 2250, '/generative-ai', TRUE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'artificial-intelligence'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '227bbc17-6d98-5a5c-8c1a-42023da49b86', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'REACT', 'reactjstraining', 'Build dynamic user interfaces using React, hooks, components and modern JavaScript.', 'INTERMEDIATE', 25000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919580343React%20(1).png', 'COURSE', 'Frontend Development', '3 Months', 4.8, 2100, '/reactjstraining', FALSE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'programming'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '2ca27848-4777-52ce-a3ec-b89314199453', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Top 10 MERN Stack Training Institutes in Delhi NCR', 'top-ten-mern-stack-training-institutes-in-delhi-ncr', 'The MERN Stack (MongoDB, Express.js, React.js, Node.js) is one of the most powerful combinations for building modern, scalable and high-performing web applications.', 'BEGINNER', 0, 'PUBLISHED', 'https://admin.ducatindia.com/blog/1758982420809TOP%2010%20MERN%20INSTITUTE%20IN%20DELHI%20NCR.png', 'BLOG', 'Career Guide', NULL, 4.6, 5200, '/blog/top-ten-mern-stack-training-institutes-in-delhi-ncr', TRUE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'mern-stack'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT 'a8f75e91-ae43-503f-a5a9-8aaeacc62690', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Top Artificial Intelligence (AI) Training Institutes in Delhi NCR', 'top-ten-artificial-intelligence-training-institutesiin-delhi-ncr', 'Artificial Intelligence is transforming healthcare, finance, e-commerce, cybersecurity, robotics and chatbots. Explore AI training options in Delhi NCR.', 'BEGINNER', 0, 'PUBLISHED', 'https://admin.ducatindia.com/blog/1758981859986TOP%2010%20ai%20INSTITUTE%20IN%20DELHI%20NCR.png', 'BLOG', 'Career Guide', NULL, 4.6, 4800, '/blog/top-ten-artificial-intelligence-training-institutesiin-delhi-ncr', TRUE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'artificial-intelligence'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '06d26d21-bcef-57c4-a23a-299f18029861', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Top 10 Data Science Training Institutes in Delhi NCR: A Complete Guide for Students', 'top-ten-data-science-training-institutes-in-delhi-ncr', 'A guide to the top 10 Data Science institutes in Delhi NCR, covering curriculum, practical exposure, mentorship and career support.', 'BEGINNER', 0, 'PUBLISHED', 'https://admin.ducatindia.com/blog/1758980779641Top_10_Data_Science_Training_Institute_in_Delhi_NCR.png', 'BLOG', 'Career Guide', NULL, 4.7, 3900, '/blog/top-ten-data-science-training-institutes-in-delhi-ncr', FALSE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'data-science'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '3a599b28-5846-5c45-a944-f1ab7a36e140', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Top 10 Machine Learning Training Institutes in Delhi NCR', 'top-ten-machine-learning-training-institutes-in-delhi-ncr', 'Machine Learning is the backbone of Artificial Intelligence and modern business automation. Explore ML training in Delhi NCR.', 'BEGINNER', 0, 'PUBLISHED', 'https://admin.ducatindia.com/blog/1758980495399TOP%2010%20MACHINE%20LEARNING%20INSTITUTE%20IN%20DELHI%20NCR.png', 'BLOG', 'Career Guide', NULL, 4.6, 3500, '/blog/top-ten-machine-learning-training-institutes-in-delhi-ncr', FALSE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'machine-learning'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '7d2ac131-79c9-518b-80ca-d9a5a45f8219', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Top 10 Data Analytics Training Institutes in Delhi NCR: A Complete Guide for Students', 'top-ten-data-analytics-training-institutes-in-delhi-ncr', 'Compare data analytics institutes in Delhi NCR by curriculum, teaching methodology, practical exposure and student support.', 'BEGINNER', 0, 'PUBLISHED', 'https://admin.ducatindia.com/blog/1758980122894Top_10_Data_Analytics_Blog_Banner_small.png', 'BLOG', 'Career Guide', NULL, 4.7, 4100, '/blog/top-ten-data-analytics-training-institutes-in-delhi-ncr', FALSE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'data-analytics'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '746f742e-2536-5191-884a-459f2f0483cd', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Top 10 Python Training Institutes in Delhi NCR', 'top-ten-python-training-institutes-in-delhi-ncr', 'Python powers web development, automation, data science, machine learning and AI. Explore Python training options in Delhi NCR.', 'BEGINNER', 0, 'PUBLISHED', 'https://admin.ducatindia.com/blog/1758980237007Top%2010%20Python%20Trainnig%20institute%20in%20Delhi%20NCR.png', 'BLOG', 'Career Guide', NULL, 4.6, 4600, '/blog/top-ten-python-training-institutes-in-delhi-ncr', FALSE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'python'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '98aa6206-b069-5069-be39-3c67093c9cbd', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Top 5 MERN Stack Training Institutes in Gurgaon', 'top-five-mern-stack-training-institutes-in-gurgaon', 'Explore the top 5 MERN Stack training institutes in Gurgaon with expert trainers, real projects and placement support.', 'BEGINNER', 0, 'PUBLISHED', 'https://admin.ducatindia.com/blog/1758955484357top%205%20mern%20institutes%20in%20gurgaon.png', 'BLOG', 'Career Guide', NULL, 4.5, 2800, '/blog/top-five-mern-stack-training-institutes-in-gurgaon', FALSE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'mern-stack'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '97965410-6765-52a2-a9c7-76a4d073ed29', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Top 5 Artificial Intelligence (AI) Training Institutes in Gurgaon', 'top-five-ai-training-institutes-in-gurgaon', 'Discover the top 5 AI training institutes in Gurgaon offering expert trainers, real projects and placements.', 'BEGINNER', 0, 'PUBLISHED', 'https://admin.ducatindia.com/blog/1758954663179top%205%20ai%20institutes%20in%20gurgaon.png', 'BLOG', 'Career Guide', NULL, 4.6, 2700, '/blog/top-five-ai-training-institutes-in-gurgaon', FALSE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'artificial-intelligence'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT 'db5a2077-c935-5d8a-9db5-f77f082e7ff4', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Top 5 Artificial Intelligence (AI) Training Institutes in Noida', 'top-five-artificial-intelligence-ai-institute-in-noida', 'Explore AI training institutes in Noida and discover training options for artificial intelligence careers.', 'BEGINNER', 0, 'PUBLISHED', 'https://admin.ducatindia.com/blog/1758981923650Top_5_AI_training%20insitute%20in%20Noida.png', 'BLOG', 'Career Guide', NULL, 4.6, 3300, '/blog/top-five-artificial-intelligence-ai-institute-in-noida', FALSE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'artificial-intelligence'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '2f258900-e1c2-5eca-b3b5-73d65fdce8f6', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Top 5 Machine Learning Training Institutes in Gurgaon', 'top-five-machine-learning-training-institutes-in-gurgaon', 'Check out the top 5 Machine Learning institutes in Gurgaon offering expert trainers, real projects and placements.', 'BEGINNER', 0, 'PUBLISHED', 'https://admin.ducatindia.com/blog/1758884501508machine%20learning%20top%205%20institutes%20in%20gurgaon.png', 'BLOG', 'Career Guide', NULL, 4.5, 2300, '/blog/Top-five-machine-learning-training-institutes-in-gurgaon', FALSE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'machine-learning'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT 'ec1e6868-4cdd-51fd-a9c4-7e4a4487bdd2', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Top 5 Python Training Institutes In Gurgaon', 'top-five-python-training-institutes-in-gurgaon', 'Explore the best Python training in Gurgaon with expert trainers, real projects and placement support.', 'BEGINNER', 0, 'PUBLISHED', 'https://admin.ducatindia.com/blog/1758883620883top%205%20python%20training%20institutes%20in%20gurgaon.png', 'BLOG', 'Career Guide', NULL, 4.5, 2500, '/blog/top-five-python-training-institutes-in-gurgaon', FALSE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'python'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '85f5e2d9-bf7b-503e-903c-9dd2042a52ff', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Top 5 Java Training Institutes in Gurgaon', 'top-five-java-training-institutes-in-gurgaon', 'Explore the top 5 Java training institutes in Gurgaon with expert mentors, real projects and placement support.', 'BEGINNER', 0, 'PUBLISHED', 'https://admin.ducatindia.com/blog/1758877845791top%205%20java%20training%20institute%20in%20gurgaon.png', 'BLOG', 'Career Guide', NULL, 4.6, 2900, '/blog/top-five-java-training-institutes-in-gurgaon', FALSE, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'java'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT 'f0029b3b-313a-5d7a-935d-a64622ad0cf1', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Advanced Java Programming', 'advanced-java-programming', 'Deep dive into Java concurrency, JVM internals, design patterns and advanced programming.', 'ADVANCED', 28000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919461830Java%20Expert.png', 'COURSE', 'Java', '3 Months', 4.7, 950, '/courses/advanced-java-programming', FALSE, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'programming'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT 'c65f1955-9697-5eeb-af7e-b0bf89add2fa', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Spring Boot Microservices', 'spring-boot-microservices', 'Create scalable backend services using Spring Boot, REST APIs and microservice architecture.', 'ADVANCED', 38000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780918885135JAVA%20Fullstack.png', 'COURSE', 'Backend Development', '4 Months', 4.9, 1750, '/courses/spring-boot-microservices', TRUE, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'programming'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '23db2dd9-e04e-54da-81d4-71657b8c100c', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'JavaScript Masterclass', 'javascript-masterclass', 'Master modern JavaScript, ES6+, asynchronous programming and browser APIs.', 'INTERMEDIATE', 22000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919580343React%20(1).png', 'COURSE', 'Frontend Development', '3 Months', 4.7, 1600, '/courses/javascript-masterclass', FALSE, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'programming'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '246e7968-5df0-5cdc-a9ed-de802282001f', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Node.js Backend Development', 'nodejs-backend', 'Develop server-side applications using Node.js, Express, APIs and authentication.', 'INTERMEDIATE', 28000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919522328MERN%20Stack%20(1).png', 'COURSE', 'Backend Development', '3 Months', 4.7, 1350, '/courses/nodejs-backend', FALSE, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'programming'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT 'a6c4f0e5-5f2c-5668-848d-9c333d1a67af', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Angular Development', 'angular-development', 'Build scalable frontend applications using Angular, TypeScript and RxJS.', 'INTERMEDIATE', 32000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919580343React%20(1).png', 'COURSE', 'Frontend Development', '4 Months', 4.6, 1100, '/courses/angular-development', FALSE, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'programming'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '32771a8d-ad3e-55b8-ac37-800653f18d50', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'SQL & Database Management', 'sql-database', 'Learn SQL queries, joins, subqueries, schema design and database optimization.', 'BEGINNER', 16000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919220905Power%20BI%20image.png', 'COURSE', 'Database', '2 Months', 4.7, 2100, '/courses/sql-database', FALSE, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'data'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT 'b9df8ac7-d8a8-522c-bfb2-f0988ff8cd3f', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Machine Learning with Python', 'machine-learning-python', 'Implement supervised and unsupervised learning algorithms using Python libraries.', 'INTERMEDIATE', 35000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919405143Data%20Science.png', 'COURSE', 'Machine Learning', '4 Months', 4.8, 1850, '/courses/machine-learning-python', TRUE, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'data-science'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT 'f5ea095c-3d9b-5f74-8ef6-3d4993369215', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Deep Learning & Neural Networks', 'deep-learning', 'Understand neural networks, deep learning architectures and model training.', 'ADVANCED', 42000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919405143Data%20Science.png', 'COURSE', 'Deep Learning', '4 Months', 4.8, 980, '/courses/deep-learning', FALSE, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'artificial-intelligence'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT 'c85652fa-80a8-5bf1-a671-3ff1aadcb896', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Prompt Engineering', 'prompt-engineering', 'Design effective prompts, workflows and structured outputs for AI models.', 'BEGINNER', 12000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919549198Generative%20AI.png', 'COURSE', 'Generative AI', '1 Month', 4.7, 1450, '/courses/prompt-engineering', FALSE, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'artificial-intelligence'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '7f4e3786-5042-528d-bf50-e1541a16cfbe', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'AI Agent Development', 'ai-agent-development', 'Create AI agents using tools, workflows, retrieval and agent orchestration concepts.', 'ADVANCED', 35000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919549198Generative%20AI.png', 'COURSE', 'AI Agents', '3 Months', 4.9, 1250, '/courses/ai-agent-development', TRUE, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'artificial-intelligence'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT 'cdf8f608-8720-56b4-8184-8555d26a7293', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Cloud Computing with AWS', 'aws-cloud', 'Learn cloud fundamentals, AWS services, deployment and cloud architecture basics.', 'INTERMEDIATE', 30000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919522328MERN%20Stack%20(1).png', 'COURSE', 'AWS', '3 Months', 4.7, 1600, '/courses/aws-cloud', FALSE, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'cloud-computing'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT 'ada6e134-256b-54cd-b97e-4a755ec58996', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'DevOps Engineering', 'devops-engineering', 'Learn CI/CD pipelines, automation, containers and modern DevOps practices.', 'ADVANCED', 40000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919522328MERN%20Stack%20(1).png', 'COURSE', 'CI/CD', '4 Months', 4.8, 1900, '/courses/devops-engineering', TRUE, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'devops'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT 'b444d745-f724-55f2-8880-5b6fb8c43d8b', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Docker & Kubernetes', 'docker-kubernetes', 'Containerize applications and manage workloads using Docker and Kubernetes.', 'INTERMEDIATE', 25000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919522328MERN%20Stack%20(1).png', 'COURSE', 'Containerization', '2 Months', 4.8, 1200, '/courses/docker-kubernetes', FALSE, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'devops'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '47cdc0ca-d134-55c4-b630-94bcd29fb9cc', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Linux System Administration', 'linux-administration', 'Learn Linux commands, users, permissions, services, networking and administration.', 'BEGINNER', 18000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780918837628Cyber%20Security%20%2B%20Gen%20AI.png', 'COURSE', 'Linux', '2 Months', 4.6, 1750, '/courses/linux-administration', FALSE, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'it-infrastructure'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT 'f36b035c-7c36-5823-8e6d-7c16be3eb8e2', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Ethical Hacking', 'ethical-hacking', 'Learn security assessment fundamentals, vulnerability analysis and ethical testing practices.', 'ADVANCED', 38000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780918837628Cyber%20Security%20%2B%20Gen%20AI.png', 'COURSE', 'Penetration Testing', '4 Months', 4.8, 1500, '/courses/ethical-hacking', TRUE, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'cyber-security'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '4eee4b4c-15f3-5871-9ab8-abbe251c51d2', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Automation Testing with Selenium', 'selenium-automation', 'Automate browser testing using Selenium WebDriver, Java and test framework patterns.', 'INTERMEDIATE', 30000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919496360Software%20Testing%20Course.png', 'COURSE', 'UI Automation', '3 Months', 4.8, 2450, '/courses/selenium-automation', TRUE, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'software-testing'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '880d4fa5-8ee9-55a1-b262-02f1b155c31c', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'API Testing with Postman', 'api-testing-postman', 'Test REST APIs using Postman, assertions, collections, environments and automation.', 'BEGINNER', 18000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919496360Software%20Testing%20Course.png', 'COURSE', 'API Testing', '1.5 Months', 4.7, 1950, '/courses/api-testing-postman', FALSE, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'software-testing'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '4f7ac19a-3708-5ec5-8128-a681678f125a', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Playwright Automation Testing', 'playwright-automation', 'Automate modern web applications with Playwright, API testing and browser workflows.', 'INTERMEDIATE', 25000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919496360Software%20Testing%20Course.png', 'COURSE', 'Modern Automation', '2 Months', 4.9, 1650, '/courses/playwright-automation', TRUE, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'software-testing'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT 'f6e35fde-123a-55a9-b030-40c89b7a6168', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Advanced Excel', 'advanced-excel', 'Master formulas, lookup functions, pivot tables, dashboards and reporting techniques.', 'BEGINNER', 12000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919220905Power%20BI%20image.png', 'COURSE', 'Spreadsheet Analytics', '1.5 Months', 4.6, 2600, '/courses/advanced-excel', FALSE, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'data-analytics'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT 'fea03786-47fd-52f5-bc82-e4f43049a308', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Tableau Data Visualization', 'tableau', 'Create interactive dashboards, visual analytics and data storytelling using Tableau.', 'INTERMEDIATE', 22000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919220905Power%20BI%20image.png', 'COURSE', 'Data Visualization', '2 Months', 4.7, 1150, '/courses/tableau', FALSE, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'data-analytics'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT '504f7195-93f6-50c1-895f-744a99b85fe0', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Graphic Designing', 'graphic-designing', 'Learn typography, branding, layouts and digital design using industry-standard tools.', 'BEGINNER', 24000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919330554UIUX%20Design.png', 'COURSE', 'Visual Design', '3 Months', 4.6, 1750, '/courses/graphic-designing', FALSE, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'design'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.courses (id, instructor_user_id, category_id, title, slug, description, level, price, status, thumbnail_url, type, subcategory, duration, rating, students, course_url, featured, is_generated, created_at, updated_at, version)
SELECT 'f3adfa67-40f1-5583-85a8-bed23acd4688', '0f158e06-2d29-5d67-8c27-68b42ac92364', c.id, 'Python for Automation', 'python-automation', 'Automate repetitive tasks, files, reports, browser workflows and scripts using Python.', 'INTERMEDIATE', 20000, 'PUBLISHED', 'https://admin.ducatindia.com/course/1780919301584Python%20Course.png', 'COURSE', 'Automation', '2 Months', 4.7, 1400, '/courses/python-automation', FALSE, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.categories c
 WHERE c.slug = 'programming'
ON CONFLICT (slug) DO NOTHING;

-- Catalogue tags.
INSERT INTO public.course_tags (course_id, tag)
SELECT c.id, v.tag
  FROM public.courses c
  JOIN (VALUES
    ('autocadtraining', 'AutoCAD'),
    ('autocadtraining', 'CAD'),
    ('autocadtraining', 'Drafting'),
    ('autocadtraining', 'Design'),
    ('cyber-security-training-course-in-noida', 'Cyber Security'),
    ('cyber-security-training-course-in-noida', 'Gen AI'),
    ('cyber-security-training-course-in-noida', 'Ethical Hacking'),
    ('cyber-security-training-course-in-noida', 'Security'),
    ('javafullstackdeveloper', 'Java'),
    ('javafullstackdeveloper', 'Spring Boot'),
    ('javafullstackdeveloper', 'React'),
    ('javafullstackdeveloper', 'Full Stack'),
    ('javafullstackdeveloper', 'Gen AI'),
    ('advance-digital-marketing-course', 'SEO'),
    ('advance-digital-marketing-course', 'Google Ads'),
    ('advance-digital-marketing-course', 'Marketing'),
    ('advance-digital-marketing-course', 'Social Media'),
    ('powerbitraininginnoida', 'MIS'),
    ('powerbitraininginnoida', 'Excel'),
    ('powerbitraininginnoida', 'Power BI'),
    ('powerbitraininginnoida', 'Dashboard'),
    ('dataanalyticsusingpython', 'Python'),
    ('dataanalyticsusingpython', 'Pandas'),
    ('dataanalyticsusingpython', 'Data Analysis'),
    ('dataanalyticsusingpython', 'Statistics'),
    ('pythontraining', 'Python'),
    ('pythontraining', 'Programming'),
    ('pythontraining', 'OOP'),
    ('pythontraining', 'Coding'),
    ('ui-ux-design-course', 'UI'),
    ('ui-ux-design-course', 'UX'),
    ('ui-ux-design-course', 'Figma'),
    ('ui-ux-design-course', 'Wireframing'),
    ('business-analytics', 'Business Analytics'),
    ('business-analytics', 'Excel'),
    ('business-analytics', 'KPIs'),
    ('business-analytics', 'Data'),
    ('data-science-professional-training', 'Data Science'),
    ('data-science-professional-training', 'Machine Learning'),
    ('data-science-professional-training', 'Python'),
    ('data-science-professional-training', 'AI'),
    ('dotnetraining', 'C#'),
    ('dotnetraining', '.NET'),
    ('dotnetraining', 'ASP.NET'),
    ('dotnetraining', 'Web API'),
    ('best-java-training-in-noida', 'Java'),
    ('best-java-training-in-noida', 'JVM'),
    ('best-java-training-in-noida', 'Collections'),
    ('best-java-training-in-noida', 'Backend'),
    ('sqttraining', 'Testing'),
    ('sqttraining', 'QA'),
    ('sqttraining', 'Selenium'),
    ('sqttraining', 'Automation'),
    ('merntraining', 'MERN'),
    ('merntraining', 'MongoDB'),
    ('merntraining', 'React'),
    ('merntraining', 'Node.js'),
    ('merntraining', 'Gen AI'),
    ('generative-ai', 'Gen AI'),
    ('generative-ai', 'LLM'),
    ('generative-ai', 'Prompt Engineering'),
    ('generative-ai', 'AI'),
    ('reactjstraining', 'React'),
    ('reactjstraining', 'JavaScript'),
    ('reactjstraining', 'Frontend'),
    ('reactjstraining', 'Hooks'),
    ('top-ten-mern-stack-training-institutes-in-delhi-ncr', 'MERN'),
    ('top-ten-mern-stack-training-institutes-in-delhi-ncr', 'Institutes'),
    ('top-ten-mern-stack-training-institutes-in-delhi-ncr', 'Delhi NCR'),
    ('top-ten-mern-stack-training-institutes-in-delhi-ncr', 'Career'),
    ('top-ten-artificial-intelligence-training-institutesiin-delhi-ncr', 'AI'),
    ('top-ten-artificial-intelligence-training-institutesiin-delhi-ncr', 'Training'),
    ('top-ten-artificial-intelligence-training-institutesiin-delhi-ncr', 'Delhi NCR'),
    ('top-ten-artificial-intelligence-training-institutesiin-delhi-ncr', 'Career'),
    ('top-ten-data-science-training-institutes-in-delhi-ncr', 'Data Science'),
    ('top-ten-data-science-training-institutes-in-delhi-ncr', 'Institutes'),
    ('top-ten-data-science-training-institutes-in-delhi-ncr', 'Delhi NCR'),
    ('top-ten-machine-learning-training-institutes-in-delhi-ncr', 'Machine Learning'),
    ('top-ten-machine-learning-training-institutes-in-delhi-ncr', 'Institutes'),
    ('top-ten-machine-learning-training-institutes-in-delhi-ncr', 'Delhi NCR'),
    ('top-ten-data-analytics-training-institutes-in-delhi-ncr', 'Data Analytics'),
    ('top-ten-data-analytics-training-institutes-in-delhi-ncr', 'Institutes'),
    ('top-ten-data-analytics-training-institutes-in-delhi-ncr', 'Delhi NCR'),
    ('top-ten-python-training-institutes-in-delhi-ncr', 'Python'),
    ('top-ten-python-training-institutes-in-delhi-ncr', 'Institutes'),
    ('top-ten-python-training-institutes-in-delhi-ncr', 'Delhi NCR'),
    ('top-five-mern-stack-training-institutes-in-gurgaon', 'MERN'),
    ('top-five-mern-stack-training-institutes-in-gurgaon', 'Gurgaon'),
    ('top-five-mern-stack-training-institutes-in-gurgaon', 'Institutes'),
    ('top-five-ai-training-institutes-in-gurgaon', 'AI'),
    ('top-five-ai-training-institutes-in-gurgaon', 'Gurgaon'),
    ('top-five-ai-training-institutes-in-gurgaon', 'Institutes'),
    ('top-five-artificial-intelligence-ai-institute-in-noida', 'AI'),
    ('top-five-artificial-intelligence-ai-institute-in-noida', 'Noida'),
    ('top-five-artificial-intelligence-ai-institute-in-noida', 'Institutes'),
    ('top-five-machine-learning-training-institutes-in-gurgaon', 'Machine Learning'),
    ('top-five-machine-learning-training-institutes-in-gurgaon', 'Gurgaon'),
    ('top-five-machine-learning-training-institutes-in-gurgaon', 'Institutes'),
    ('top-five-python-training-institutes-in-gurgaon', 'Python'),
    ('top-five-python-training-institutes-in-gurgaon', 'Gurgaon'),
    ('top-five-python-training-institutes-in-gurgaon', 'Institutes'),
    ('top-five-java-training-institutes-in-gurgaon', 'Java'),
    ('top-five-java-training-institutes-in-gurgaon', 'Gurgaon'),
    ('top-five-java-training-institutes-in-gurgaon', 'Institutes'),
    ('advanced-java-programming', 'Java'),
    ('advanced-java-programming', 'Advanced'),
    ('advanced-java-programming', 'JVM'),
    ('advanced-java-programming', 'Design Patterns'),
    ('spring-boot-microservices', 'Spring Boot'),
    ('spring-boot-microservices', 'Java'),
    ('spring-boot-microservices', 'Microservices'),
    ('spring-boot-microservices', 'REST API'),
    ('javascript-masterclass', 'JavaScript'),
    ('javascript-masterclass', 'ES6'),
    ('javascript-masterclass', 'Async'),
    ('javascript-masterclass', 'Web Development'),
    ('nodejs-backend', 'Node.js'),
    ('nodejs-backend', 'Express'),
    ('nodejs-backend', 'Backend'),
    ('nodejs-backend', 'API'),
    ('angular-development', 'Angular'),
    ('angular-development', 'TypeScript'),
    ('angular-development', 'Frontend'),
    ('angular-development', 'RxJS'),
    ('sql-database', 'SQL'),
    ('sql-database', 'MySQL'),
    ('sql-database', 'Database'),
    ('sql-database', 'Queries'),
    ('machine-learning-python', 'Machine Learning'),
    ('machine-learning-python', 'Python'),
    ('machine-learning-python', 'Scikit Learn'),
    ('machine-learning-python', 'AI'),
    ('deep-learning', 'Deep Learning'),
    ('deep-learning', 'Neural Networks'),
    ('deep-learning', 'AI'),
    ('deep-learning', 'TensorFlow'),
    ('prompt-engineering', 'Prompt Engineering'),
    ('prompt-engineering', 'LLM'),
    ('prompt-engineering', 'Gen AI'),
    ('prompt-engineering', 'AI Tools'),
    ('ai-agent-development', 'AI Agents'),
    ('ai-agent-development', 'LLM'),
    ('ai-agent-development', 'Automation'),
    ('ai-agent-development', 'Agentic AI'),
    ('aws-cloud', 'AWS'),
    ('aws-cloud', 'Cloud'),
    ('aws-cloud', 'Deployment'),
    ('aws-cloud', 'Architecture'),
    ('devops-engineering', 'DevOps'),
    ('devops-engineering', 'CI/CD'),
    ('devops-engineering', 'Docker'),
    ('devops-engineering', 'Jenkins'),
    ('docker-kubernetes', 'Docker'),
    ('docker-kubernetes', 'Kubernetes'),
    ('docker-kubernetes', 'Containers'),
    ('docker-kubernetes', 'DevOps'),
    ('linux-administration', 'Linux'),
    ('linux-administration', 'Ubuntu'),
    ('linux-administration', 'System Admin'),
    ('linux-administration', 'Shell'),
    ('ethical-hacking', 'Ethical Hacking'),
    ('ethical-hacking', 'Security'),
    ('ethical-hacking', 'Pentesting'),
    ('ethical-hacking', 'Networks'),
    ('selenium-automation', 'Selenium'),
    ('selenium-automation', 'Java'),
    ('selenium-automation', 'Automation'),
    ('selenium-automation', 'WebDriver'),
    ('api-testing-postman', 'API Testing'),
    ('api-testing-postman', 'Postman'),
    ('api-testing-postman', 'REST'),
    ('api-testing-postman', 'QA'),
    ('playwright-automation', 'Playwright'),
    ('playwright-automation', 'JavaScript'),
    ('playwright-automation', 'API Testing'),
    ('playwright-automation', 'Automation'),
    ('advanced-excel', 'Excel'),
    ('advanced-excel', 'Pivot Tables'),
    ('advanced-excel', 'Reporting'),
    ('advanced-excel', 'Dashboard'),
    ('tableau', 'Tableau'),
    ('tableau', 'Visualization'),
    ('tableau', 'Analytics'),
    ('tableau', 'Dashboard'),
    ('graphic-designing', 'Graphic Design'),
    ('graphic-designing', 'Photoshop'),
    ('graphic-designing', 'Illustrator'),
    ('graphic-designing', 'Branding'),
    ('python-automation', 'Python'),
    ('python-automation', 'Automation'),
    ('python-automation', 'Scripting'),
    ('python-automation', 'Productivity')
  ) AS v(slug, tag) ON v.slug = c.slug
ON CONFLICT (course_id, tag) DO NOTHING;

-- Course curricula based on the teaching notes. Positions are the idempotency keys.
-- autocadtraining: AUTOCAD
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '741c909f-2749-58b6-8e1c-db0c31a7e9e8', c.id, 1, 'AutoCAD workspace and drafting setup', 'Build the foundations of AutoCAD workspace and drafting setup with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'autocadtraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'dfd814fe-ffac-5cd3-8356-0e1699435633', m.id, 1, 'Navigating the ribbon and command line', 'VIDEO', 'Watch the guided walkthrough for Navigating the ribbon and command line. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'autocadtraining' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '0d38c58d-8903-5d44-900c-158d9f942a13', m.id, 2, 'Units, coordinates and drawing precision', 'VIDEO', 'Watch the guided walkthrough for Units, coordinates and drawing precision. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'autocadtraining' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'e0492dce-d6a5-5478-9515-19b9bec1c5fa', m.id, 3, 'Layers, linetypes and reusable templates', 'QUIZ', 'Check your understanding of Layers, linetypes and reusable templates with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'autocadtraining' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '406b9f56-ea3a-5dd9-b19d-4f59694c5809', c.id, 2, '2D drafting and editing', 'Apply 2D drafting and editing to realistic examples from the AUTOCAD course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'autocadtraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a6430966-8ef1-584b-868f-ebd09165c408', m.id, 1, 'Lines, polylines, circles and arcs', 'VIDEO', 'Watch the guided walkthrough for Lines, polylines, circles and arcs. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'autocadtraining' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '9e5cfe8a-b381-58d3-bd32-e1e921fcc046', m.id, 2, 'Trim, extend, offset and mirror', 'QUIZ', 'Check your understanding of Trim, extend, offset and mirror with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'autocadtraining' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'c9be386f-636e-56ef-9190-48bc758c2e58', m.id, 3, 'Object snaps, tracking and grips', 'ASSIGNMENT', 'Complete a hands-on task for Object snaps, tracking and grips. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'autocadtraining' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '7433d600-be72-501d-957d-2ac3f8af262a', c.id, 3, 'Annotations, blocks and layouts', 'Practise Annotations, blocks and layouts with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'autocadtraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'b317536e-0a17-5756-a796-99bfaf92a723', m.id, 1, 'Text styles and dimensions', 'QUIZ', 'Check your understanding of Text styles and dimensions with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'autocadtraining' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '7b1685e2-5a3f-5027-9fe8-2c2c26194e4c', m.id, 2, 'Blocks, attributes and standard symbols', 'ASSIGNMENT', 'Complete a hands-on task for Blocks, attributes and standard symbols. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'autocadtraining' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'e5d2bedc-90a9-54b4-b280-36df1326e9a7', m.id, 3, 'Model space, paper space and plotting', 'ARTICLE', 'Study the notes and examples for Model space, paper space and plotting, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'autocadtraining' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'b40eaa8e-4682-5edf-b1f5-05f5d023c101', c.id, 4, '3D modelling and project delivery', 'Bring 3D modelling and project delivery together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'autocadtraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '21b5348d-c014-52b2-88dd-ee0eacab2737', m.id, 1, '3D workspace and solid primitives', 'ASSIGNMENT', 'Complete a hands-on task for 3D workspace and solid primitives. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'autocadtraining' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '549df078-448a-5a8b-bcbc-82d235e3d60d', m.id, 2, 'Extrude, revolve and boolean operations', 'ARTICLE', 'Study the notes and examples for Extrude, revolve and boolean operations, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'autocadtraining' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd97d00d1-04fb-54b5-871f-a6839dbd8da8', m.id, 3, 'Drawing review, export and standards', 'LIVE_SESSION', 'Join the guided session on Drawing review, export and standards. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'autocadtraining' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

-- cyber-security-training-course-in-noida: CYBER SECURITY + GEN AI
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '3958d448-9fee-551f-a978-730224466f2c', c.id, 1, 'Security foundations', 'Build the foundations of Security foundations with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'cyber-security-training-course-in-noida'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '6df85da7-aab7-5493-a3b3-515e4c0dcb1f', m.id, 1, 'Confidentiality, integrity and availability', 'VIDEO', 'Watch the guided walkthrough for Confidentiality, integrity and availability. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'cyber-security-training-course-in-noida' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd99f29f0-ad86-557b-81f5-14d250a47f2f', m.id, 2, 'Threat actors and the attack surface', 'VIDEO', 'Watch the guided walkthrough for Threat actors and the attack surface. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'cyber-security-training-course-in-noida' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'f6a9e1a2-f2ee-5168-b947-08ce2366160d', m.id, 3, 'Risk registers and security awareness', 'QUIZ', 'Check your understanding of Risk registers and security awareness with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'cyber-security-training-course-in-noida' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'bb778874-6a21-50f0-b7d7-5fead846098b', c.id, 2, 'Network and web security', 'Apply Network and web security to realistic examples from the CYBER SECURITY + GEN AI course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'cyber-security-training-course-in-noida'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '61f674ed-4e0b-5bb4-820b-1fbf444d3a74', m.id, 1, 'TCP/IP, DNS and packet flow', 'VIDEO', 'Watch the guided walkthrough for TCP/IP, DNS and packet flow. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'cyber-security-training-course-in-noida' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'cc7de7bc-237c-5c17-85e0-a70f1b1d87f1', m.id, 2, 'HTTP, TLS and browser threats', 'QUIZ', 'Check your understanding of HTTP, TLS and browser threats with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'cyber-security-training-course-in-noida' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '25a7067a-fbc9-5029-8500-a13b7eb1f1cd', m.id, 3, 'Firewalls, segmentation and intrusion detection', 'ASSIGNMENT', 'Complete a hands-on task for Firewalls, segmentation and intrusion detection. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'cyber-security-training-course-in-noida' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '7567308e-d94b-5dd1-a5e8-1134d068a684', c.id, 3, 'Identity and access control', 'Practise Identity and access control with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'cyber-security-training-course-in-noida'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd6be1f89-81bd-5bf1-bac9-087176b9fd9f', m.id, 1, 'Authentication and multi-factor controls', 'QUIZ', 'Check your understanding of Authentication and multi-factor controls with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'cyber-security-training-course-in-noida' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a83fbf14-0e06-549b-b6ad-0b0bf5e5963e', m.id, 2, 'RBAC and least privilege', 'ASSIGNMENT', 'Complete a hands-on task for RBAC and least privilege. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'cyber-security-training-course-in-noida' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '7c2607a6-c8c1-5c45-afcd-1421d4c4600d', m.id, 3, 'Password storage, secrets and key handling', 'ARTICLE', 'Study the notes and examples for Password storage, secrets and key handling, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'cyber-security-training-course-in-noida' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '68f57fb1-d93d-5a04-97d4-e8fe55ba3e4a', c.id, 4, 'Secure development and operations', 'Bring Secure development and operations together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'cyber-security-training-course-in-noida'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '9bfa2c96-e4c2-516f-a069-ee1b148dbaf2', m.id, 1, 'OWASP Top 10 in application design', 'ASSIGNMENT', 'Complete a hands-on task for OWASP Top 10 in application design. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'cyber-security-training-course-in-noida' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'b7fb2cb2-931d-55af-856a-4e0ea1aea7e8', m.id, 2, 'Secure code review and security testing', 'ARTICLE', 'Study the notes and examples for Secure code review and security testing, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'cyber-security-training-course-in-noida' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '9f4cb48d-e1ac-5e83-a4d1-0fd760474d22', m.id, 3, 'Logging, monitoring and incident response', 'VIDEO', 'Watch the guided walkthrough for Logging, monitoring and incident response. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'cyber-security-training-course-in-noida' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '67c2c025-b06d-5657-af91-c8bd36f950c2', c.id, 5, 'AI-assisted security', 'Build the foundations of AI-assisted security with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'cyber-security-training-course-in-noida'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '0827bf8c-3489-56b6-ad3f-6d15316abbb9', m.id, 1, 'Threat modelling with generative AI', 'ARTICLE', 'Study the notes and examples for Threat modelling with generative AI, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'cyber-security-training-course-in-noida' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'baa623bb-efff-5ab6-b5e6-bb89cca92851', m.id, 2, 'Prompt injection and data leakage', 'VIDEO', 'Watch the guided walkthrough for Prompt injection and data leakage. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'cyber-security-training-course-in-noida' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '24156d6a-c61f-590c-a927-078ffa961974', m.id, 3, 'Guardrails, evaluation and human review', 'LIVE_SESSION', 'Join the guided session on Guardrails, evaluation and human review. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'cyber-security-training-course-in-noida' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

-- javafullstackdeveloper: JAVA FULL STACK DEVELOPER + GEN AI
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '61626284-8c35-5e3d-bb46-ad554845a2de', c.id, 1, 'Core Java and problem solving', 'Build the foundations of Core Java and problem solving with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'javafullstackdeveloper'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'aa8fa718-98eb-5922-a91f-df12f5520af2', m.id, 1, 'Syntax, types and control flow', 'VIDEO', 'Watch the guided walkthrough for Syntax, types and control flow. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javafullstackdeveloper' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '80d29446-4dda-5976-abcc-995ee8898c74', m.id, 2, 'Objects, collections and exceptions', 'VIDEO', 'Watch the guided walkthrough for Objects, collections and exceptions. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javafullstackdeveloper' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'f02d74fd-bb42-5f93-8110-6c87fd0058e5', m.id, 3, 'Logic building, streams and DSA basics', 'QUIZ', 'Check your understanding of Logic building, streams and DSA basics with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javafullstackdeveloper' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '2f3b2439-0cd5-59df-9b63-c3e10a9d78f3', c.id, 2, 'Web foundations', 'Apply Web foundations to realistic examples from the JAVA FULL STACK DEVELOPER + GEN AI course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'javafullstackdeveloper'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '88681550-412b-5e6a-bd2b-25152ac92ca9', m.id, 1, 'HTTP requests, responses and status codes', 'VIDEO', 'Watch the guided walkthrough for HTTP requests, responses and status codes. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javafullstackdeveloper' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a8686598-5327-5f0a-b992-90983eda12f4', m.id, 2, 'HTML forms and browser storage', 'QUIZ', 'Check your understanding of HTML forms and browser storage with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javafullstackdeveloper' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '13c4a2b5-3e7e-5cf5-b5f3-d671a4fe3714', m.id, 3, 'REST contracts and API documentation', 'ASSIGNMENT', 'Complete a hands-on task for REST contracts and API documentation. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javafullstackdeveloper' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '3184c418-f411-5bfe-b4b7-535655ba1601', c.id, 3, 'Spring Boot backend', 'Practise Spring Boot backend with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'javafullstackdeveloper'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '8bab6c31-2da4-5e74-b093-dbfeb875225a', m.id, 1, 'Dependency injection and beans', 'QUIZ', 'Check your understanding of Dependency injection and beans with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javafullstackdeveloper' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'aceb52a7-78b6-506c-843b-dca06265be96', m.id, 2, 'JPA, transactions and validation', 'ASSIGNMENT', 'Complete a hands-on task for JPA, transactions and validation. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javafullstackdeveloper' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '3f8c5696-4d7a-5653-9919-bdb5b6328d0a', m.id, 3, 'JWT security and role-based access', 'ARTICLE', 'Study the notes and examples for JWT security and role-based access, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javafullstackdeveloper' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '4d664e6a-2772-51b5-970c-ddb3f6fba3c8', c.id, 4, 'React frontend', 'Bring React frontend together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'javafullstackdeveloper'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '42c9a2ba-9b5b-51c9-9537-9bec44989082', m.id, 1, 'Components, props and composition', 'ASSIGNMENT', 'Complete a hands-on task for Components, props and composition. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javafullstackdeveloper' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd7c7fbec-19d7-5642-a265-931fac75d201', m.id, 2, 'Hooks, effects and form state', 'ARTICLE', 'Study the notes and examples for Hooks, effects and form state, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javafullstackdeveloper' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '693f8b99-a195-5e60-ae5b-c569639ad4e6', m.id, 3, 'Routing, fetching and error states', 'VIDEO', 'Watch the guided walkthrough for Routing, fetching and error states. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javafullstackdeveloper' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '45679fce-c2d0-5802-9621-71b6cdc2d657', c.id, 5, 'Databases and Gen AI integration', 'Build the foundations of Databases and Gen AI integration with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'javafullstackdeveloper'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '25e56f18-2ca4-56b4-8a16-bf116a747659', m.id, 1, 'MySQL and MongoDB data modelling', 'ARTICLE', 'Study the notes and examples for MySQL and MongoDB data modelling, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javafullstackdeveloper' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'af2d3224-e055-5bf4-b117-00ed2939fa21', m.id, 2, 'Serving LLM features safely', 'VIDEO', 'Watch the guided walkthrough for Serving LLM features safely. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javafullstackdeveloper' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'bf1edd47-7c12-5c51-ba40-40bd583de6bb', m.id, 3, 'Deployment, logs and basic observability', 'LIVE_SESSION', 'Join the guided session on Deployment, logs and basic observability. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javafullstackdeveloper' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

-- advance-digital-marketing-course: ADVANCE DIGITAL MARKETING
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'e8bc261c-cba9-504d-a2c8-d8be97697c4a', c.id, 1, 'Marketing strategy and research', 'Build the foundations of Marketing strategy and research with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'advance-digital-marketing-course'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a677987c-68cc-5f93-b908-871179c97037', m.id, 1, 'Segmentation and customer personas', 'VIDEO', 'Watch the guided walkthrough for Segmentation and customer personas. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advance-digital-marketing-course' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a5c35324-4516-5a23-8c49-eec0a7658008', m.id, 2, 'Funnel stages and buyer journeys', 'VIDEO', 'Watch the guided walkthrough for Funnel stages and buyer journeys. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advance-digital-marketing-course' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '317831d5-268d-5ecc-b199-b8a10abc668d', m.id, 3, 'Competitor and keyword research', 'QUIZ', 'Check your understanding of Competitor and keyword research with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advance-digital-marketing-course' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '86c30554-75d5-5098-8acb-3c20a82400b8', c.id, 2, 'SEO and content', 'Apply SEO and content to realistic examples from the ADVANCE DIGITAL MARKETING course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'advance-digital-marketing-course'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'ae7b3a6f-ad33-5468-83b2-223e69676463', m.id, 1, 'On-page and technical SEO', 'VIDEO', 'Watch the guided walkthrough for On-page and technical SEO. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advance-digital-marketing-course' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '9aa880c1-2d04-5f2d-8fb9-5808d2feb39e', m.id, 2, 'Content calendars and copywriting', 'QUIZ', 'Check your understanding of Content calendars and copywriting with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advance-digital-marketing-course' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '35247022-6e6e-5ad4-9bfc-9fbe4ff2ce31', m.id, 3, 'Local SEO and link building', 'ASSIGNMENT', 'Complete a hands-on task for Local SEO and link building. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advance-digital-marketing-course' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '8d905a6d-6512-5cec-977a-6c87785a169d', c.id, 3, 'Paid media and social', 'Practise Paid media and social with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'advance-digital-marketing-course'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd0baf4c5-d898-53ca-b5d2-2f67bed9e574', m.id, 1, 'Search advertising and bidding', 'QUIZ', 'Check your understanding of Search advertising and bidding with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advance-digital-marketing-course' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '57f864d5-fcef-53cd-b4e1-4eff1e893bf9', m.id, 2, 'Social campaigns and creative testing', 'ASSIGNMENT', 'Complete a hands-on task for Social campaigns and creative testing. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advance-digital-marketing-course' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '1ce4d207-b26f-5693-bd4a-313d478a8d47', m.id, 3, 'Retargeting and budget control', 'ARTICLE', 'Study the notes and examples for Retargeting and budget control, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advance-digital-marketing-course' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'ffc5aef7-4997-52c7-b9b4-2466ced42b7f', c.id, 4, 'Analytics and optimisation', 'Bring Analytics and optimisation together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'advance-digital-marketing-course'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'b68c0f54-f667-5813-a395-c6cddf4cfb1d', m.id, 1, 'Analytics events and conversions', 'ASSIGNMENT', 'Complete a hands-on task for Analytics events and conversions. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advance-digital-marketing-course' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '67945f86-74db-5d05-8836-e190be28a45f', m.id, 2, 'Dashboards and attribution models', 'ARTICLE', 'Study the notes and examples for Dashboards and attribution models, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advance-digital-marketing-course' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '3bf33b8f-fd43-5a42-920d-c8816b196092', m.id, 3, 'A/B testing and performance reports', 'LIVE_SESSION', 'Join the guided session on A/B testing and performance reports. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advance-digital-marketing-course' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

-- powerbitraininginnoida: MIS + PowerBi
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'c747f519-ccaa-5194-800b-19e8aead9f30', c.id, 1, 'MIS reporting foundations', 'Build the foundations of MIS reporting foundations with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'powerbitraininginnoida'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '3790c287-8afb-506a-bf2e-248a5fbb8f3d', m.id, 1, 'MIS reporting workflows', 'VIDEO', 'Watch the guided walkthrough for MIS reporting workflows. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'powerbitraininginnoida' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a432b39d-cc25-5bad-8167-c44ece4a3ac9', m.id, 2, 'KPI selection and data grain', 'VIDEO', 'Watch the guided walkthrough for KPI selection and data grain. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'powerbitraininginnoida' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '37859a9d-b0e8-5563-a3e3-7e60be8438a7', m.id, 3, 'Source-to-report documentation', 'QUIZ', 'Check your understanding of Source-to-report documentation with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'powerbitraininginnoida' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'f410220a-4c7d-541d-af84-13bab372b980', c.id, 2, 'Excel MIS reporting', 'Apply Excel MIS reporting to realistic examples from the MIS + PowerBi course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'powerbitraininginnoida'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '9fc6a047-1b30-5ff7-b6d4-a737c775dd57', m.id, 1, 'Cleaning data with formulas', 'VIDEO', 'Watch the guided walkthrough for Cleaning data with formulas. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'powerbitraininginnoida' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'b8f9f0b6-de06-5f08-85af-e633c3c11f6e', m.id, 2, 'Pivot tables and lookup functions', 'QUIZ', 'Check your understanding of Pivot tables and lookup functions with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'powerbitraininginnoida' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '93c63aa4-c383-587a-80c5-53e15bb9a04c', m.id, 3, 'Reusable MIS report templates', 'ASSIGNMENT', 'Complete a hands-on task for Reusable MIS report templates. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'powerbitraininginnoida' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '18472bde-0296-5321-99e0-19de0f531be3', c.id, 3, 'Power BI data preparation', 'Practise Power BI data preparation with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'powerbitraininginnoida'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '3d4a2af4-9dc2-5423-b2f2-3e7381ce510d', m.id, 1, 'Importing and profiling source data', 'QUIZ', 'Check your understanding of Importing and profiling source data with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'powerbitraininginnoida' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'b1108ee3-11e4-52b8-b56c-443166eb0754', m.id, 2, 'Power Query transformations', 'ASSIGNMENT', 'Complete a hands-on task for Power Query transformations. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'powerbitraininginnoida' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'fe71e37b-398a-515d-b355-13653ec3a356', m.id, 3, 'Star schemas and relationships', 'ARTICLE', 'Study the notes and examples for Star schemas and relationships, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'powerbitraininginnoida' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'a76143bc-407b-5b04-b35a-085498cdca42', c.id, 4, 'Dashboards and delivery', 'Bring Dashboards and delivery together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'powerbitraininginnoida'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'f2069623-cb8f-5ffe-80fe-d203e33c4ef2', m.id, 1, 'Writing core DAX measures', 'ASSIGNMENT', 'Complete a hands-on task for Writing core DAX measures. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'powerbitraininginnoida' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '84285f5f-b134-5622-8e6a-f90632128131', m.id, 2, 'Interactive visuals and drill-through', 'ARTICLE', 'Study the notes and examples for Interactive visuals and drill-through, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'powerbitraininginnoida' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '39bfd8d0-94b8-586a-9094-c1b1aae2fbf7', m.id, 3, 'Refresh schedules, access and governance', 'LIVE_SESSION', 'Join the guided session on Refresh schedules, access and governance. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'powerbitraininginnoida' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

-- dataanalyticsusingpython: DATA ANALYTICS USING PYTHON
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '4f7cce5a-94e9-57a3-bbb4-e42f8cfe75fb', c.id, 1, 'Python for analysis', 'Build the foundations of Python for analysis with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'dataanalyticsusingpython'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'f0aa1f0c-ce92-5dac-a109-8a7203963f3f', m.id, 1, 'Python setup and notebook workflow', 'VIDEO', 'Watch the guided walkthrough for Python setup and notebook workflow. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dataanalyticsusingpython' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '16a03569-2a2c-53fb-8933-c6667f8075f8', m.id, 2, 'Data types, operators and control flow', 'VIDEO', 'Watch the guided walkthrough for Data types, operators and control flow. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dataanalyticsusingpython' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'b53e2019-6714-5fe8-8903-47ff55a89877', m.id, 3, 'Functions and reusable analysis scripts', 'QUIZ', 'Check your understanding of Functions and reusable analysis scripts with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dataanalyticsusingpython' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'b5f03fc1-5201-500b-a703-f8e62cde9dc1', c.id, 2, 'Pandas and data cleaning', 'Apply Pandas and data cleaning to realistic examples from the DATA ANALYTICS USING PYTHON course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'dataanalyticsusingpython'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '31f943b3-7064-5a3a-bfa4-e3ba249b0183', m.id, 1, 'Series and DataFrames', 'VIDEO', 'Watch the guided walkthrough for Series and DataFrames. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dataanalyticsusingpython' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'ee43271e-c7be-5179-a50e-b60c96c32506', m.id, 2, 'Filtering, grouping and joins', 'QUIZ', 'Check your understanding of Filtering, grouping and joins with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dataanalyticsusingpython' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '5c394e25-8b00-51b4-9a3b-6ca6040f688e', m.id, 3, 'Missing values, outliers and validation', 'ASSIGNMENT', 'Complete a hands-on task for Missing values, outliers and validation. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dataanalyticsusingpython' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '9d1df6be-7214-581e-9842-e868aacc0400', c.id, 3, 'SQL and data preparation', 'Practise SQL and data preparation with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'dataanalyticsusingpython'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '3836b194-95f4-5d43-988f-d2bba26e0c19', m.id, 1, 'Writing relational queries', 'QUIZ', 'Check your understanding of Writing relational queries with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dataanalyticsusingpython' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '81705545-9cd9-57cf-ae4f-0688b717c673', m.id, 2, 'Aggregations, joins and CTEs', 'ASSIGNMENT', 'Complete a hands-on task for Aggregations, joins and CTEs. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dataanalyticsusingpython' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'fe51010f-4c63-5f9d-af45-5dcf2ba6e561', m.id, 3, 'Exporting analysis-ready datasets', 'ARTICLE', 'Study the notes and examples for Exporting analysis-ready datasets, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dataanalyticsusingpython' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'ca273793-1809-57d9-b1c8-847ccac558b4', c.id, 4, 'Visualisation and statistics', 'Bring Visualisation and statistics together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'dataanalyticsusingpython'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'cbe4e33d-bd2b-5e46-865a-2ed504424f47', m.id, 1, 'Matplotlib and Seaborn charts', 'ASSIGNMENT', 'Complete a hands-on task for Matplotlib and Seaborn charts. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dataanalyticsusingpython' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '3e2d9ba9-236e-5ea5-ae0b-397b283c8100', m.id, 2, 'Descriptive statistics', 'ARTICLE', 'Study the notes and examples for Descriptive statistics, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dataanalyticsusingpython' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '957fd372-7d70-5f4a-9e96-052d89141b1a', m.id, 3, 'Correlation and hypothesis testing', 'VIDEO', 'Watch the guided walkthrough for Correlation and hypothesis testing. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dataanalyticsusingpython' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '7167ca34-cdf9-564a-88a4-5a1db6343404', c.id, 5, 'Communicating insights', 'Build the foundations of Communicating insights with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'dataanalyticsusingpython'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'ea90c6d7-4942-5f13-92ed-c37e019fa1e1', m.id, 1, 'Exploratory analysis workflow', 'ARTICLE', 'Study the notes and examples for Exploratory analysis workflow, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dataanalyticsusingpython' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '2d6d8329-84c7-59da-bdbe-e6b473964788', m.id, 2, 'Dashboards and data storytelling', 'VIDEO', 'Watch the guided walkthrough for Dashboards and data storytelling. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dataanalyticsusingpython' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a0831439-9ab7-5c9b-aa5a-5e541ca214fb', m.id, 3, 'Reproducible analytics capstone', 'LIVE_SESSION', 'Join the guided session on Reproducible analytics capstone. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dataanalyticsusingpython' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

-- pythontraining: PYTHON TRAINING COURSE
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '7eba9730-7daa-516c-831a-aa2915a86868', c.id, 1, 'Python foundations', 'Build the foundations of Python foundations with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'pythontraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '95e9b683-c7ba-57f4-8ab5-d8754f014c8f', m.id, 1, 'Installing Python and choosing an editor', 'VIDEO', 'Watch the guided walkthrough for Installing Python and choosing an editor. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'pythontraining' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '005938ad-c9ba-50ed-b9b0-b76a19361969', m.id, 2, 'Variables, data types and user input', 'VIDEO', 'Watch the guided walkthrough for Variables, data types and user input. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'pythontraining' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '5a69cfe2-747d-5b1d-8251-76cb236a86b4', m.id, 3, 'Operators and expressions', 'QUIZ', 'Check your understanding of Operators and expressions with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'pythontraining' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '1e9e6c0e-95ef-534b-bbf0-3a361c7d02c9', c.id, 2, 'Control flow and functions', 'Apply Control flow and functions to realistic examples from the PYTHON TRAINING COURSE course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'pythontraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '87a7ee89-c519-5131-9051-2e5feab0a07d', m.id, 1, 'Conditionals and loops', 'VIDEO', 'Watch the guided walkthrough for Conditionals and loops. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'pythontraining' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '225f99e7-5ba9-5507-bf09-12d0be71632a', m.id, 2, 'Functions, scope and docstrings', 'QUIZ', 'Check your understanding of Functions, scope and docstrings with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'pythontraining' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '46b23f2e-049c-5eee-bc15-80064dbd260a', m.id, 3, 'Recursion and problem-solving patterns', 'ASSIGNMENT', 'Complete a hands-on task for Recursion and problem-solving patterns. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'pythontraining' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '41985915-5db3-5122-8e3c-a038c1e2342f', c.id, 3, 'Data structures and files', 'Practise Data structures and files with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'pythontraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '63b04732-0df9-5e76-858d-9a6533a18756', m.id, 1, 'Lists, tuples, sets and dictionaries', 'QUIZ', 'Check your understanding of Lists, tuples, sets and dictionaries with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'pythontraining' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '36356521-6924-5eee-8225-3746fcf63c8c', m.id, 2, 'File handling and exceptions', 'ASSIGNMENT', 'Complete a hands-on task for File handling and exceptions. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'pythontraining' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '075f77c8-3f3a-5173-9d41-1d3f8200520c', m.id, 3, 'Comprehensions and modules', 'ARTICLE', 'Study the notes and examples for Comprehensions and modules, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'pythontraining' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '643e2f67-3ae3-5d8e-82d0-31edf9709786', c.id, 4, 'Object-oriented Python', 'Bring Object-oriented Python together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'pythontraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '47cd5d3d-d65b-572f-a784-9f73af9b9ecc', m.id, 1, 'Classes, objects and constructors', 'ASSIGNMENT', 'Complete a hands-on task for Classes, objects and constructors. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'pythontraining' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '51e9510c-4715-5384-bd3e-0809ae4a6fc8', m.id, 2, 'Inheritance and composition', 'ARTICLE', 'Study the notes and examples for Inheritance and composition, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'pythontraining' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '932182a3-dded-578c-bd4b-6f14d2016317', m.id, 3, 'Packages and error handling', 'VIDEO', 'Watch the guided walkthrough for Packages and error handling. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'pythontraining' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '02effddc-222c-5237-8385-89fbacf7ec66', c.id, 5, 'Practical Python projects', 'Build the foundations of Practical Python projects with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'pythontraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '35fca2d5-9d23-5f5c-a4bb-70436c7665bf', m.id, 1, 'CSV reporting workflow', 'ARTICLE', 'Study the notes and examples for CSV reporting workflow, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'pythontraining' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'be3c20c4-3eb4-5f3c-9428-51a6b6165b8c', m.id, 2, 'API client and JSON handling', 'VIDEO', 'Watch the guided walkthrough for API client and JSON handling. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'pythontraining' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '9ef61a7a-942e-598c-8ff5-d2d1e5f91c5a', m.id, 3, 'Testing and debugging a small application', 'LIVE_SESSION', 'Join the guided session on Testing and debugging a small application. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'pythontraining' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

-- ui-ux-design-course: UI/UX DESIGNING
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '00b2850f-9039-5195-becb-91445aae17c5', c.id, 1, 'UX research and discovery', 'Build the foundations of UX research and discovery with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'ui-ux-design-course'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'f9c22cbd-4387-5e7d-8cba-a5e0ff8a7cdd', m.id, 1, 'Planning user interviews', 'VIDEO', 'Watch the guided walkthrough for Planning user interviews. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ui-ux-design-course' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'eef398e3-7bb8-5cb8-997b-111ad3b61e7b', m.id, 2, 'Personas and journey maps', 'VIDEO', 'Watch the guided walkthrough for Personas and journey maps. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ui-ux-design-course' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'b903bc96-45ad-5f75-949b-1cd3787bdb7a', m.id, 3, 'Problem framing and requirements', 'QUIZ', 'Check your understanding of Problem framing and requirements with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ui-ux-design-course' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '5195745d-ebd7-5ee3-acf6-27dedb43cd1e', c.id, 2, 'Information architecture and wireframes', 'Apply Information architecture and wireframes to realistic examples from the UI/UX DESIGNING course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'ui-ux-design-course'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '0d31be0d-e04c-5923-a163-d2fc5d376ae5', m.id, 1, 'Sitemaps and navigation models', 'VIDEO', 'Watch the guided walkthrough for Sitemaps and navigation models. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ui-ux-design-course' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '0b73284c-cfa7-541e-9429-12691b6eb501', m.id, 2, 'Low-fidelity wireframes', 'QUIZ', 'Check your understanding of Low-fidelity wireframes with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ui-ux-design-course' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '2caac5df-8a86-5153-8e09-8f9193a9db80', m.id, 3, 'Content hierarchy and scanning', 'ASSIGNMENT', 'Complete a hands-on task for Content hierarchy and scanning. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ui-ux-design-course' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '0103ac44-9522-52f3-bf10-1e3536bc89c7', c.id, 3, 'Visual design and prototyping', 'Practise Visual design and prototyping with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'ui-ux-design-course'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'c987fea0-0a22-5484-8195-3af45e4f8e01', m.id, 1, 'Typography and colour systems', 'QUIZ', 'Check your understanding of Typography and colour systems with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ui-ux-design-course' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '0cfc3d7b-d260-5b56-ace3-df7c1a1a5075', m.id, 2, 'Components, spacing and consistency', 'ASSIGNMENT', 'Complete a hands-on task for Components, spacing and consistency. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ui-ux-design-course' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '3793eba5-171f-56e2-8794-eb149f012678', m.id, 3, 'Interactive prototypes in Figma', 'ARTICLE', 'Study the notes and examples for Interactive prototypes in Figma, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ui-ux-design-course' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'e28d8612-3e74-51bc-a7c2-bff6dba522e2', c.id, 4, 'Usability testing and handoff', 'Bring Usability testing and handoff together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'ui-ux-design-course'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '881b3963-facb-5821-82cc-36c2b10c8420', m.id, 1, 'Moderated usability tests', 'ASSIGNMENT', 'Complete a hands-on task for Moderated usability tests. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ui-ux-design-course' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'b93fb3d9-b5f6-57b4-9926-4c3fd227878b', m.id, 2, 'Accessibility checks', 'ARTICLE', 'Study the notes and examples for Accessibility checks, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ui-ux-design-course' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'ae3171b7-758b-5acc-9bc5-168c0115ab55', m.id, 3, 'Design tokens and developer handoff', 'LIVE_SESSION', 'Join the guided session on Design tokens and developer handoff. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ui-ux-design-course' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

-- business-analytics: BUSINESS ANALYTICS
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'e79cf7fa-a856-5268-82cd-b241eb3efa0c', c.id, 1, 'Business problems and metrics', 'Build the foundations of Business problems and metrics with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'business-analytics'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '857d0c35-0ba3-55a8-9f70-121bd42bf6f9', m.id, 1, 'Turning questions into analysis', 'VIDEO', 'Watch the guided walkthrough for Turning questions into analysis. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'business-analytics' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '9f63cee6-79cb-5d7f-a076-ff8204f542d7', m.id, 2, 'KPI trees and performance drivers', 'VIDEO', 'Watch the guided walkthrough for KPI trees and performance drivers. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'business-analytics' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '63d88b5f-d01d-50bc-a313-04c43581daae', m.id, 3, 'Data availability, quality and bias', 'QUIZ', 'Check your understanding of Data availability, quality and bias with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'business-analytics' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '51490239-a3ed-5c6f-aa54-7a5f6eb3b6de', c.id, 2, 'Excel and SQL analysis', 'Apply Excel and SQL analysis to realistic examples from the BUSINESS ANALYTICS course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'business-analytics'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '766fe1db-d144-5a37-8e43-d6b9de432ba0', m.id, 1, 'Advanced spreadsheet formulas', 'VIDEO', 'Watch the guided walkthrough for Advanced spreadsheet formulas. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'business-analytics' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '9f715de6-6cdf-5ff1-aa00-9a9e75d88dc4', m.id, 2, 'Querying business data with SQL', 'QUIZ', 'Check your understanding of Querying business data with SQL with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'business-analytics' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '90a995ef-04f4-5a2f-98ef-b9cb79aaee0f', m.id, 3, 'Combining multiple data sources', 'ASSIGNMENT', 'Complete a hands-on task for Combining multiple data sources. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'business-analytics' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '7d089d67-d458-5ae9-97bc-122a439b264c', c.id, 3, 'Statistical reasoning', 'Practise Statistical reasoning with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'business-analytics'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '181f8fa9-0d8b-5d5a-92b9-5b1178644c5e', m.id, 1, 'Sampling and distributions', 'QUIZ', 'Check your understanding of Sampling and distributions with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'business-analytics' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd018fa9f-84a1-5c32-beb3-0458aa54c01e', m.id, 2, 'Confidence and significance', 'ASSIGNMENT', 'Complete a hands-on task for Confidence and significance. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'business-analytics' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd0d905ff-87ba-52d9-8037-cd3d0dfad065', m.id, 3, 'Forecasting and scenario basics', 'ARTICLE', 'Study the notes and examples for Forecasting and scenario basics, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'business-analytics' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '8860357d-92c3-5fc2-bcb6-96f7ebd561db', c.id, 4, 'Decision support and storytelling', 'Bring Decision support and storytelling together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'business-analytics'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '8e37de61-850f-5e5a-b9d8-72e3838c786b', m.id, 1, 'Scenario and sensitivity analysis', 'ASSIGNMENT', 'Complete a hands-on task for Scenario and sensitivity analysis. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'business-analytics' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '0cecce58-aff6-5134-b79b-7b0d434fc75f', m.id, 2, 'Dashboards for stakeholders', 'ARTICLE', 'Study the notes and examples for Dashboards for stakeholders, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'business-analytics' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a038c805-679d-50f3-ab82-ddf69754940a', m.id, 3, 'Recommendations and limitations', 'LIVE_SESSION', 'Join the guided session on Recommendations and limitations. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'business-analytics' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

-- data-science-professional-training: DATA SCIENCE PRO
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '6437abfb-c1f2-5d5b-8133-9d9d84400ce9', c.id, 1, 'Python and analytical foundations', 'Build the foundations of Python and analytical foundations with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'data-science-professional-training'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '679d58d6-1c2c-5b0e-8f42-c2e1c5167074', m.id, 1, 'Numerical Python and arrays', 'VIDEO', 'Watch the guided walkthrough for Numerical Python and arrays. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'data-science-professional-training' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'f56d0e69-5f42-5299-a24d-f3d7412840b3', m.id, 2, 'DataFrames and data cleaning', 'VIDEO', 'Watch the guided walkthrough for DataFrames and data cleaning. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'data-science-professional-training' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '1f8457b7-5366-5a8d-ad6c-a66444c1070b', m.id, 3, 'Reproducible notebooks', 'QUIZ', 'Check your understanding of Reproducible notebooks with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'data-science-professional-training' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '2938e146-4a57-5076-a41d-8541541fc9aa', c.id, 2, 'Statistics and experimentation', 'Apply Statistics and experimentation to realistic examples from the DATA SCIENCE PRO course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'data-science-professional-training'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '26bd8189-d577-59c4-a794-eb8150f3ee55', m.id, 1, 'Probability foundations', 'VIDEO', 'Watch the guided walkthrough for Probability foundations. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'data-science-professional-training' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '35c8696b-2fe1-51cd-8820-c86580360ca0', m.id, 2, 'Distributions and sampling', 'QUIZ', 'Check your understanding of Distributions and sampling with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'data-science-professional-training' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '80ef10e6-e28e-5b63-943a-b014627449fa', m.id, 3, 'Designing and reading A/B tests', 'ASSIGNMENT', 'Complete a hands-on task for Designing and reading A/B tests. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'data-science-professional-training' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '5e9ea2e1-058b-5921-9c09-fec40ebb8b5b', c.id, 3, 'Machine learning workflows', 'Practise Machine learning workflows with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'data-science-professional-training'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '8366ea2d-29cf-569d-bc2f-828f6a352ca8', m.id, 1, 'Train-test splits and leakage', 'QUIZ', 'Check your understanding of Train-test splits and leakage with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'data-science-professional-training' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'cc0f87b9-6989-5b3b-ad6a-691b5d055e80', m.id, 2, 'Feature engineering', 'ASSIGNMENT', 'Complete a hands-on task for Feature engineering. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'data-science-professional-training' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'b35f24f4-b5c8-5c5c-a5d4-bdd02d932fe7', m.id, 3, 'Model evaluation and selection', 'ARTICLE', 'Study the notes and examples for Model evaluation and selection, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'data-science-professional-training' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'e24aa244-42f9-5a31-9141-a4319e93bf96', c.id, 4, 'Advanced modelling', 'Bring Advanced modelling together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'data-science-professional-training'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'de1af104-3d22-5ec2-851d-90e1398cd35f', m.id, 1, 'Ensemble methods', 'ASSIGNMENT', 'Complete a hands-on task for Ensemble methods. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'data-science-professional-training' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'ca1ae4ae-29de-5974-b3ef-0242b83091cf', m.id, 2, 'Unsupervised learning', 'ARTICLE', 'Study the notes and examples for Unsupervised learning, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'data-science-professional-training' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '4fbf8e7e-cd8e-5b5f-8f41-40f2b898e914', m.id, 3, 'Time-series forecasting basics', 'VIDEO', 'Watch the guided walkthrough for Time-series forecasting basics. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'data-science-professional-training' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'ea340afd-4269-5079-8e7a-48f359ed3b2e', c.id, 5, 'Delivery and ethics', 'Build the foundations of Delivery and ethics with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'data-science-professional-training'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '4c53d926-201c-5844-97e2-0baa378ba1e5', m.id, 1, 'Packaging and serving a model', 'ARTICLE', 'Study the notes and examples for Packaging and serving a model, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'data-science-professional-training' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '4443cccf-4c5c-5825-be92-bb87c71c97f1', m.id, 2, 'Monitoring drift and performance', 'VIDEO', 'Watch the guided walkthrough for Monitoring drift and performance. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'data-science-professional-training' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '06c605bf-240e-5c72-a37d-2e95152e8adf', m.id, 3, 'Bias, privacy and model documentation', 'LIVE_SESSION', 'Join the guided session on Bias, privacy and model documentation. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'data-science-professional-training' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

-- dotnetraining: .NET (CORE .NET + ADVANCE .NET)
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'ab547b96-30db-5c41-9ba3-81691b023589', c.id, 1, 'C# and .NET foundations', 'Build the foundations of C# and .NET foundations with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'dotnetraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '2c8c71b0-e48c-5f33-ac35-5a2a0b14c5c5', m.id, 1, 'C# syntax and data types', 'VIDEO', 'Watch the guided walkthrough for C# syntax and data types. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dotnetraining' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '2ee26a78-3997-5d2a-b942-b95402728b01', m.id, 2, 'Object-oriented C#', 'VIDEO', 'Watch the guided walkthrough for Object-oriented C#. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dotnetraining' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd68ce85d-28ca-5dca-9c40-71fa3c564967', m.id, 3, 'Collections and LINQ', 'QUIZ', 'Check your understanding of Collections and LINQ with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dotnetraining' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '074adcb1-e6cc-581c-a6f6-deaf327de044', c.id, 2, 'ASP.NET Core APIs', 'Apply ASP.NET Core APIs to realistic examples from the .NET (CORE .NET + ADVANCE .NET) course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'dotnetraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '0aefc383-c75f-5c27-ae0e-7275327cabc9', m.id, 1, 'Minimal and MVC API styles', 'VIDEO', 'Watch the guided walkthrough for Minimal and MVC API styles. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dotnetraining' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'b1ece1ea-fc40-5085-ae8c-77a5ddc5885a', m.id, 2, 'Dependency injection', 'QUIZ', 'Check your understanding of Dependency injection with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dotnetraining' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '3b88e101-0e56-53aa-9984-c94d3746899e', m.id, 3, 'Configuration and middleware', 'ASSIGNMENT', 'Complete a hands-on task for Configuration and middleware. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dotnetraining' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '9c490c57-ac62-5fe0-9e22-aa8858174561', c.id, 3, 'Data access with Entity Framework', 'Practise Data access with Entity Framework with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'dotnetraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '092f87da-b0e6-5860-b0c3-dc089ca922eb', m.id, 1, 'DbContext and entity models', 'QUIZ', 'Check your understanding of DbContext and entity models with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dotnetraining' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '84bc0113-22ef-562c-88fd-4966b503e876', m.id, 2, 'Migrations and querying', 'ASSIGNMENT', 'Complete a hands-on task for Migrations and querying. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dotnetraining' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'cfc580d4-108a-5f86-bf1c-8a1600b1cf2b', m.id, 3, 'Transactions and performance', 'ARTICLE', 'Study the notes and examples for Transactions and performance, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dotnetraining' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '6cbd4677-f3e5-5093-9885-e5b8693713f8', c.id, 4, 'Advanced application patterns', 'Bring Advanced application patterns together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'dotnetraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'dfe3e64b-6ff4-5936-b1e2-a20bf1747c8d', m.id, 1, 'Authentication and JWT', 'ASSIGNMENT', 'Complete a hands-on task for Authentication and JWT. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dotnetraining' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '0407f8d3-04b4-528d-952d-42dd15ec6a27', m.id, 2, 'Background services', 'ARTICLE', 'Study the notes and examples for Background services, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dotnetraining' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a2d4c0b0-7f0e-530d-9ab8-37459ee72c12', m.id, 3, 'Testing and deployment', 'LIVE_SESSION', 'Join the guided session on Testing and deployment. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'dotnetraining' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

-- best-java-training-in-noida: JAVA EXPERT
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'c015607f-3214-5819-bf86-6a8d59c3961c', c.id, 1, 'Language depth and the JVM', 'Build the foundations of Language depth and the JVM with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'best-java-training-in-noida'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'adda13ce-77ef-5820-b2b9-d6aec41a762e', m.id, 1, 'Type system and memory model', 'VIDEO', 'Watch the guided walkthrough for Type system and memory model. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'best-java-training-in-noida' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'cbce9e5b-b40c-5b99-9451-5c1a73f3c1e3', m.id, 2, 'Class loading and JVM internals', 'VIDEO', 'Watch the guided walkthrough for Class loading and JVM internals. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'best-java-training-in-noida' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '98479070-73b5-57d1-9790-5f4c4b9eca5c', m.id, 3, 'Generics, enums and annotations', 'QUIZ', 'Check your understanding of Generics, enums and annotations with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'best-java-training-in-noida' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'fed298c6-0c97-575a-a075-827fb5f8a4b8', c.id, 2, 'Data structures and algorithms', 'Apply Data structures and algorithms to realistic examples from the JAVA EXPERT course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'best-java-training-in-noida'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd486319b-a0ff-5cb4-9eea-52173c3c51b4', m.id, 1, 'Arrays, strings and recursion', 'VIDEO', 'Watch the guided walkthrough for Arrays, strings and recursion. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'best-java-training-in-noida' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'ab476169-8820-5d40-a209-4867a918efb8', m.id, 2, 'Trees, graphs and hashing', 'QUIZ', 'Check your understanding of Trees, graphs and hashing with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'best-java-training-in-noida' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a4c945a3-843e-5bec-9e23-70a4f355e5fc', m.id, 3, 'Sorting, searching and complexity', 'ASSIGNMENT', 'Complete a hands-on task for Sorting, searching and complexity. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'best-java-training-in-noida' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '38bc1bba-80aa-5aed-aac8-219a1ad19ba7', c.id, 3, 'Concurrency and collections', 'Practise Concurrency and collections with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'best-java-training-in-noida'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'f3d49d31-18ad-5c77-81a5-91e7f0dcf7f8', m.id, 1, 'Thread lifecycle and executors', 'QUIZ', 'Check your understanding of Thread lifecycle and executors with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'best-java-training-in-noida' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '5729a449-c034-5c94-90c2-ed6b33d1377f', m.id, 2, 'Locks, visibility and race conditions', 'ASSIGNMENT', 'Complete a hands-on task for Locks, visibility and race conditions. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'best-java-training-in-noida' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '0340e45b-6809-5e76-a1e8-c12bc7f337ab', m.id, 3, 'Concurrent collections', 'ARTICLE', 'Study the notes and examples for Concurrent collections, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'best-java-training-in-noida' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '7da9f90e-0e0c-5b7d-9f8b-4356cff9baa7', c.id, 4, 'Advanced Java web stack', 'Bring Advanced Java web stack together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'best-java-training-in-noida'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a6c175f8-d590-5518-877e-37dfcd49ebd1', m.id, 1, 'Servlets, filters and JSP', 'ASSIGNMENT', 'Complete a hands-on task for Servlets, filters and JSP. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'best-java-training-in-noida' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'cd859654-5ee5-5036-9b78-ddf6e343af06', m.id, 2, 'Hibernate mapping and caching', 'ARTICLE', 'Study the notes and examples for Hibernate mapping and caching, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'best-java-training-in-noida' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'fb59e4d1-0106-54ee-94bb-e08208a88406', m.id, 3, 'Spring Boot REST and security', 'VIDEO', 'Watch the guided walkthrough for Spring Boot REST and security. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'best-java-training-in-noida' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '8776adb5-e506-56d7-8786-ed8addb5d88a', c.id, 5, 'Architecture and capstone', 'Build the foundations of Architecture and capstone with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'best-java-training-in-noida'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '0c9ad870-7600-57f9-be71-feafe4e1ab90', m.id, 1, 'Design patterns in Java', 'ARTICLE', 'Study the notes and examples for Design patterns in Java, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'best-java-training-in-noida' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '3065cf8d-8d34-5a09-9228-3b3d90727255', m.id, 2, 'JDBC, DAO and transactions', 'VIDEO', 'Watch the guided walkthrough for JDBC, DAO and transactions. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'best-java-training-in-noida' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '53942f33-993b-56c0-8323-2365d8942825', m.id, 3, 'Swing ERP or backend API project', 'LIVE_SESSION', 'Join the guided session on Swing ERP or backend API project. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'best-java-training-in-noida' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

-- sqttraining: SOFTWARE TESTING COURSE
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'c60a676b-fbb3-5ca8-a141-0d73214aa209', c.id, 1, 'Testing foundations', 'Build the foundations of Testing foundations with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'sqttraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '8af1e1c4-1da4-5e52-a0f5-ee06199a7694', m.id, 1, 'SDLC and STLC', 'VIDEO', 'Watch the guided walkthrough for SDLC and STLC. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sqttraining' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '98135f1f-e7cc-531c-8dc3-8fa4fbae50a0', m.id, 2, 'Test levels and test types', 'VIDEO', 'Watch the guided walkthrough for Test levels and test types. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sqttraining' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd57ce3a9-0876-509b-b9ca-cc0799499e15', m.id, 3, 'Defect lifecycle and severity', 'QUIZ', 'Check your understanding of Defect lifecycle and severity with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sqttraining' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '35f9387e-ff55-50d8-9eef-8de7ebc86605', c.id, 2, 'Test design and documentation', 'Apply Test design and documentation to realistic examples from the SOFTWARE TESTING COURSE course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'sqttraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '9e1286ad-6d40-5e88-8750-d85092890101', m.id, 1, 'Requirement analysis', 'VIDEO', 'Watch the guided walkthrough for Requirement analysis. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sqttraining' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a89ab227-5ac3-54c4-8e62-b93fd801a2c7', m.id, 2, 'Boundary and equivalence techniques', 'QUIZ', 'Check your understanding of Boundary and equivalence techniques with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sqttraining' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '4fa95abf-0a7e-5f5d-ba48-7dcc1970e78a', m.id, 3, 'Test cases and traceability', 'ASSIGNMENT', 'Complete a hands-on task for Test cases and traceability. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sqttraining' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '1bc58a4b-0db3-51cb-b590-d53ed2842fa2', c.id, 3, 'API and database testing', 'Practise API and database testing with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'sqttraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a20f83ea-561d-53eb-8e0c-e93e8ac24d7a', m.id, 1, 'REST contracts with Postman', 'QUIZ', 'Check your understanding of REST contracts with Postman with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sqttraining' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a858e506-5c48-59a9-a5a1-c6940bed21f0', m.id, 2, 'Status codes and response schemas', 'ASSIGNMENT', 'Complete a hands-on task for Status codes and response schemas. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sqttraining' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd1b2d1aa-755e-5425-876c-47e61ea22ffe', m.id, 3, 'Validating data with SQL', 'ARTICLE', 'Study the notes and examples for Validating data with SQL, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sqttraining' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '961f25b9-3025-5810-9e24-770762f49ef3', c.id, 4, 'Automation fundamentals', 'Bring Automation fundamentals together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'sqttraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'ffdc06ee-0ac6-5b76-8d8c-c07e98fe10f0', m.id, 1, 'Selenium locator strategies', 'ASSIGNMENT', 'Complete a hands-on task for Selenium locator strategies. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sqttraining' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '60ded007-e248-5931-b132-6b91b7937e85', m.id, 2, 'Waits and Page Object Model', 'ARTICLE', 'Study the notes and examples for Waits and Page Object Model, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sqttraining' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '78ca243a-0a2c-52e9-8d5f-8f9f033a7390', m.id, 3, 'JUnit, TestNG and data-driven tests', 'VIDEO', 'Watch the guided walkthrough for JUnit, TestNG and data-driven tests. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sqttraining' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'da7965a7-c113-575a-b6aa-a895025e8e6d', c.id, 5, 'Quality engineering', 'Build the foundations of Quality engineering with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'sqttraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '3991e458-652b-5994-872f-6c60c5383205', m.id, 1, 'Tests in CI pipelines', 'ARTICLE', 'Study the notes and examples for Tests in CI pipelines, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sqttraining' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '3299f834-ed68-5811-8ea3-148540fa1ac4', m.id, 2, 'Reporting and quality metrics', 'VIDEO', 'Watch the guided walkthrough for Reporting and quality metrics. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sqttraining' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'c6d6da7f-84a6-5e5e-9945-4f56b55219dc', m.id, 3, 'Regression strategy and risk', 'LIVE_SESSION', 'Join the guided session on Regression strategy and risk. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sqttraining' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

-- merntraining: MERN STACK + GEN AI
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'f563d858-2a43-5c1f-9536-db0f9cdfc83c', c.id, 1, 'JavaScript and Node foundations', 'Build the foundations of JavaScript and Node foundations with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'merntraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '5836bbb2-931e-58fb-8dd4-ce5ab102bc06', m.id, 1, 'ES modules and asynchronous code', 'VIDEO', 'Watch the guided walkthrough for ES modules and asynchronous code. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'merntraining' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '0d0381b8-3793-58a9-a386-8756822601bb', m.id, 2, 'npm, scripts and tooling', 'VIDEO', 'Watch the guided walkthrough for npm, scripts and tooling. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'merntraining' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'aa4970c8-a236-5a7c-aa1b-82da9173e823', m.id, 3, 'Event loop, streams and errors', 'QUIZ', 'Check your understanding of Event loop, streams and errors with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'merntraining' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '9eb7b1aa-6219-5591-a0ec-ffc961465336', c.id, 2, 'MongoDB and Express', 'Apply MongoDB and Express to realistic examples from the MERN STACK + GEN AI course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'merntraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'e09a6d83-1a81-5025-b89c-da4146b9a591', m.id, 1, 'Documents and Mongoose schemas', 'VIDEO', 'Watch the guided walkthrough for Documents and Mongoose schemas. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'merntraining' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '9c9fad80-c262-5e4b-9d2b-d4620de9ef1f', m.id, 2, 'Routers, middleware and validation', 'QUIZ', 'Check your understanding of Routers, middleware and validation with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'merntraining' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd3f1b6e6-36ec-539d-9fcf-6fe7f061c59d', m.id, 3, 'API error handling', 'ASSIGNMENT', 'Complete a hands-on task for API error handling. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'merntraining' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '230284ec-1c3e-5a0d-87e9-7fd974327b01', c.id, 3, 'React client', 'Practise React client with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'merntraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd2a26c49-0949-550f-a0ac-4b3bed0039bf', m.id, 1, 'Components, props and hooks', 'QUIZ', 'Check your understanding of Components, props and hooks with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'merntraining' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '57cb9938-d6bf-580f-aa5a-2977eb59bc03', m.id, 2, 'Forms and routing', 'ASSIGNMENT', 'Complete a hands-on task for Forms and routing. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'merntraining' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '90d15855-5e86-5774-bf5e-968a4df5fa95', m.id, 3, 'Fetching and caching server data', 'ARTICLE', 'Study the notes and examples for Fetching and caching server data, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'merntraining' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '8fc2cb0a-3109-5a1e-a15c-e4ec7cad4c51', c.id, 4, 'Full-stack integration', 'Bring Full-stack integration together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'merntraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'e54afc76-a003-510e-8e4b-63ad05abfec6', m.id, 1, 'REST contracts and CORS', 'ASSIGNMENT', 'Complete a hands-on task for REST contracts and CORS. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'merntraining' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '8b236365-196d-50c9-8801-8d6dbdc11c9e', m.id, 2, 'JWT authentication with cookies', 'ARTICLE', 'Study the notes and examples for JWT authentication with cookies, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'merntraining' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'b9db42dc-1e92-5130-8138-b13170a4163b', m.id, 3, 'Deployment and environment config', 'VIDEO', 'Watch the guided walkthrough for Deployment and environment config. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'merntraining' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '1eec7f5a-d1e3-51ab-832c-59bc02794fe0', c.id, 5, 'Gen AI features', 'Build the foundations of Gen AI features with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'merntraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '09489196-199b-5935-bdab-a45d82d0fe43', m.id, 1, 'Prompt and model client setup', 'ARTICLE', 'Study the notes and examples for Prompt and model client setup, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'merntraining' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'f022eb20-4563-59fc-8a28-2c08b9d41f7e', m.id, 2, 'Retrieval over application data', 'VIDEO', 'Watch the guided walkthrough for Retrieval over application data. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'merntraining' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '14861b17-d8a1-5dd9-a970-2777d9e1d058', m.id, 3, 'Evaluation, safety and cost controls', 'LIVE_SESSION', 'Join the guided session on Evaluation, safety and cost controls. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'merntraining' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

-- generative-ai: GENERATIVE AI
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'f14959eb-17df-553a-9980-4b5fd0cdfab3', c.id, 1, 'LLM foundations', 'Build the foundations of LLM foundations with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'generative-ai'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '61177bd5-2e19-5fb5-a14b-3f44ad9de2e9', m.id, 1, 'Model families and capabilities', 'VIDEO', 'Watch the guided walkthrough for Model families and capabilities. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'generative-ai' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'c52c127b-cc8d-535b-a04d-75ebdf84d091', m.id, 2, 'Tokens, context windows and embeddings', 'VIDEO', 'Watch the guided walkthrough for Tokens, context windows and embeddings. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'generative-ai' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '1c5245f0-82ee-5e28-8e2f-3f525c40d87c', m.id, 3, 'Choosing a model for a task', 'QUIZ', 'Check your understanding of Choosing a model for a task with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'generative-ai' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'db2bbe28-539c-5ea6-8512-9e87ee8cd6a4', c.id, 2, 'Prompting and structured output', 'Apply Prompting and structured output to realistic examples from the GENERATIVE AI course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'generative-ai'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '11a38661-ccee-5bc8-a1b4-1ec575dece99', m.id, 1, 'Reusable prompt patterns', 'VIDEO', 'Watch the guided walkthrough for Reusable prompt patterns. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'generative-ai' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '0682c772-147c-59a4-98fc-40cd3a7c573a', m.id, 2, 'Few-shot examples and constraints', 'QUIZ', 'Check your understanding of Few-shot examples and constraints with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'generative-ai' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'bc6dde8e-9437-535a-a5e4-70e39dfbe78e', m.id, 3, 'JSON schemas and output validation', 'ASSIGNMENT', 'Complete a hands-on task for JSON schemas and output validation. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'generative-ai' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '2c283c45-3775-5067-9d24-6e01feb540fa', c.id, 3, 'Building AI applications', 'Practise Building AI applications with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'generative-ai'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '3c06adf0-33ed-52d9-a768-afa95285f187', m.id, 1, 'Chat clients and conversation memory', 'QUIZ', 'Check your understanding of Chat clients and conversation memory with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'generative-ai' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '9d853f1a-8ccb-55ad-99f8-5fc5ce4e8680', m.id, 2, 'Tool calling and external functions', 'ASSIGNMENT', 'Complete a hands-on task for Tool calling and external functions. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'generative-ai' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '1abf45f9-5fba-5ce7-a461-8a71e3d70478', m.id, 3, 'RAG with vector stores', 'ARTICLE', 'Study the notes and examples for RAG with vector stores, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'generative-ai' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'edf2a884-e517-5d63-9510-290207d53c20', c.id, 4, 'Evaluation and responsible use', 'Bring Evaluation and responsible use together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'generative-ai'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'ec06f259-5aab-5ee4-ba91-32321431b045', m.id, 1, 'Testing hallucination and quality', 'ASSIGNMENT', 'Complete a hands-on task for Testing hallucination and quality. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'generative-ai' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a5b7cda1-6716-5993-96e2-d9db7459cc55', m.id, 2, 'Safety, privacy and guardrails', 'ARTICLE', 'Study the notes and examples for Safety, privacy and guardrails, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'generative-ai' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '9788ef93-f4db-5c2a-ad89-c2ea45266932', m.id, 3, 'Cost, latency and production monitoring', 'LIVE_SESSION', 'Join the guided session on Cost, latency and production monitoring. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'generative-ai' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

-- reactjstraining: REACT
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '3bcaedea-8ece-54ab-bb22-142b2ae9a312', c.id, 1, 'JavaScript for React', 'Build the foundations of JavaScript for React with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'reactjstraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '998f8c8f-98ac-5e3b-af78-1c8f27c0769f', m.id, 1, 'ES6+ essentials', 'VIDEO', 'Watch the guided walkthrough for ES6+ essentials. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'reactjstraining' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '035bddf8-6249-5221-8dcd-4d4bf58de1b6', m.id, 2, 'Modules and asynchronous JavaScript', 'VIDEO', 'Watch the guided walkthrough for Modules and asynchronous JavaScript. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'reactjstraining' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '2e4e2f08-649c-5361-a585-3adbf52015ea', m.id, 3, 'DOM basics and browser events', 'QUIZ', 'Check your understanding of DOM basics and browser events with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'reactjstraining' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'da8fcfc5-a469-55a3-976e-f235df153c8b', c.id, 2, 'Components and JSX', 'Apply Components and JSX to realistic examples from the REACT course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'reactjstraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '8358e981-381a-583e-b1d1-682e0974b3ac', m.id, 1, 'JSX syntax and rules', 'VIDEO', 'Watch the guided walkthrough for JSX syntax and rules. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'reactjstraining' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'da4bc3d5-4753-54d5-95b0-e84410e95621', m.id, 2, 'Props and composition', 'QUIZ', 'Check your understanding of Props and composition with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'reactjstraining' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '5f56a527-ae4f-5caf-8d3a-838d3510302f', m.id, 3, 'Conditional and list rendering', 'ASSIGNMENT', 'Complete a hands-on task for Conditional and list rendering. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'reactjstraining' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'a6c289c3-8f53-5083-9b34-98b68ee117b1', c.id, 3, 'State and effects', 'Practise State and effects with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'reactjstraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '201cc5d9-85f0-5edb-b3e5-c52535e91dcb', m.id, 1, 'useState and event handling', 'QUIZ', 'Check your understanding of useState and event handling with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'reactjstraining' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '1848c27e-4d7a-5912-8386-652bdf6e169a', m.id, 2, 'useEffect and cleanup', 'ASSIGNMENT', 'Complete a hands-on task for useEffect and cleanup. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'reactjstraining' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd9fdc390-57e2-5497-ad84-8767c9022393', m.id, 3, 'Context and reducers', 'ARTICLE', 'Study the notes and examples for Context and reducers, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'reactjstraining' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '5978a908-d12c-57ab-9590-5898b807ab73', c.id, 4, 'Data and routing', 'Bring Data and routing together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'reactjstraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'e19c16a8-a02d-5682-b1e2-48510f0d5f94', m.id, 1, 'Fetching, loading and cancellation', 'ASSIGNMENT', 'Complete a hands-on task for Fetching, loading and cancellation. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'reactjstraining' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd01ad502-7a7c-5726-9477-10d124e031d1', m.id, 2, 'Client-side routing', 'ARTICLE', 'Study the notes and examples for Client-side routing, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'reactjstraining' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'c86465b9-3b73-571e-8056-2f303534af9f', m.id, 3, 'Forms and validation', 'VIDEO', 'Watch the guided walkthrough for Forms and validation. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'reactjstraining' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '04aa2255-211a-5e2e-862d-05c3e60eea8a', c.id, 5, 'Quality and deployment', 'Build the foundations of Quality and deployment with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'reactjstraining'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '75e1a198-b469-511c-a9ce-eb0e0376b195', m.id, 1, 'Testing components', 'ARTICLE', 'Study the notes and examples for Testing components, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'reactjstraining' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd7510c51-c004-59de-b3a7-0d705da21bab', m.id, 2, 'Performance optimisation', 'VIDEO', 'Watch the guided walkthrough for Performance optimisation. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'reactjstraining' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '57683872-8f0d-557c-a4b7-18d3ec9ceebe', m.id, 3, 'Production build and deployment', 'LIVE_SESSION', 'Join the guided session on Production build and deployment. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'reactjstraining' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

-- advanced-java-programming: Advanced Java Programming
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '67606cab-e292-5ebe-a8d8-e96385b7d0bd', c.id, 1, 'Web application foundations', 'Build the foundations of Web application foundations with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'advanced-java-programming'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'dac291f3-76ea-53cd-a72b-077173a47572', m.id, 1, 'HTTP and servlet lifecycle', 'VIDEO', 'Watch the guided walkthrough for HTTP and servlet lifecycle. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-java-programming' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '56699807-1802-55c7-a108-101244c398ca', m.id, 2, 'Request and response objects', 'VIDEO', 'Watch the guided walkthrough for Request and response objects. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-java-programming' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd69bac71-b19d-52fe-8728-266170bce524', m.id, 3, 'Sessions, cookies and application scope', 'QUIZ', 'Check your understanding of Sessions, cookies and application scope with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-java-programming' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '72673088-618f-5c0f-b044-67e269cab887', c.id, 2, 'JSP and MVC', 'Apply JSP and MVC to realistic examples from the Advanced Java Programming course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'advanced-java-programming'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'de347b61-f8ab-50c8-b1a8-d2a757cdabc7', m.id, 1, 'JSP directives, scriptlets and lifecycle', 'VIDEO', 'Watch the guided walkthrough for JSP directives, scriptlets and lifecycle. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-java-programming' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '2b069484-312e-5645-b3c3-c834cfc90ee4', m.id, 2, 'Expression Language and JSTL', 'QUIZ', 'Check your understanding of Expression Language and JSTL with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-java-programming' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '831422ee-5cbf-5315-be1c-fbd0eebc4f66', m.id, 3, 'JavaBeans and MVC architecture', 'ASSIGNMENT', 'Complete a hands-on task for JavaBeans and MVC architecture. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-java-programming' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '333a0281-eb06-51f8-965e-b6192dd708a9', c.id, 3, 'Filters, listeners and deployment', 'Practise Filters, listeners and deployment with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'advanced-java-programming'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '5c976360-ae97-5dc6-b537-8734250e2c66', m.id, 1, 'Filter chains', 'QUIZ', 'Check your understanding of Filter chains with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-java-programming' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd8482094-1f9a-50ed-8dea-68bb3125f479', m.id, 2, 'Listeners and application events', 'ASSIGNMENT', 'Complete a hands-on task for Listeners and application events. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-java-programming' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '1da93cac-743b-5be1-a228-00775689b71b', m.id, 3, 'web.xml versus annotations', 'ARTICLE', 'Study the notes and examples for web.xml versus annotations, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-java-programming' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '3cd83c59-045a-5390-8b5c-5216fb198014', c.id, 4, 'CRUD web application', 'Bring CRUD web application together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'advanced-java-programming'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd361134e-8727-5677-ac9b-034a72b75efb', m.id, 1, 'Model, DAO and connection factory', 'ASSIGNMENT', 'Complete a hands-on task for Model, DAO and connection factory. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-java-programming' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '109d537e-8131-57de-9557-331f364f1f06', m.id, 2, 'Building the CRUD screens', 'ARTICLE', 'Study the notes and examples for Building the CRUD screens, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-java-programming' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '8fd4f94c-ab9b-5565-8f12-81fe2d49cbfa', m.id, 3, 'Deployment and testing', 'VIDEO', 'Watch the guided walkthrough for Deployment and testing. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-java-programming' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'd9497ff5-347c-51d9-aab3-e8c3b96cc1e0', c.id, 5, 'AI-enhanced Java backend', 'Build the foundations of AI-enhanced Java backend with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'advanced-java-programming'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '57eb7aff-ed70-505b-a250-af58a04d0fb3', m.id, 1, 'Chat models and prompts', 'ARTICLE', 'Study the notes and examples for Chat models and prompts, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-java-programming' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '290dcf05-cf61-5e21-a2fb-7207bda221ef', m.id, 2, 'Tools, memory and streaming', 'VIDEO', 'Watch the guided walkthrough for Tools, memory and streaming. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-java-programming' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'f2b2ac4e-0b06-532d-a9d5-7521c9b0b169', m.id, 3, 'RAG and review insights', 'LIVE_SESSION', 'Join the guided session on RAG and review insights. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-java-programming' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

-- spring-boot-microservices: Spring Boot Microservices
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '24f5b514-53f5-5747-9a35-2e24fed0bdec', c.id, 1, 'Spring Boot essentials', 'Build the foundations of Spring Boot essentials with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'spring-boot-microservices'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'b6293c0a-baab-52fc-9211-280faf32bc6e', m.id, 1, 'Starters and auto-configuration', 'VIDEO', 'Watch the guided walkthrough for Starters and auto-configuration. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'spring-boot-microservices' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '64c10693-e01e-55da-ba36-3a2389b6d06e', m.id, 2, 'External config and profiles', 'VIDEO', 'Watch the guided walkthrough for External config and profiles. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'spring-boot-microservices' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'be2f2c7c-34af-5668-96ad-db9ace06f681', m.id, 3, 'Actuator and packaging', 'QUIZ', 'Check your understanding of Actuator and packaging with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'spring-boot-microservices' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'cfa36ace-37cd-51b6-9010-295f40d48a0b', c.id, 2, 'MVC and REST', 'Apply MVC and REST to realistic examples from the Spring Boot Microservices course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'spring-boot-microservices'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '1c1f740a-18d6-57f5-8b7f-ba6391007e43', m.id, 1, 'DispatcherServlet and controllers', 'VIDEO', 'Watch the guided walkthrough for DispatcherServlet and controllers. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'spring-boot-microservices' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '7e7bfb2f-006d-563f-8681-f87c9eefa44d', m.id, 2, 'DTOs and validation', 'QUIZ', 'Check your understanding of DTOs and validation with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'spring-boot-microservices' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '4934fded-7ba7-58c6-b5d7-1c5ae4b97a16', m.id, 3, 'Error contracts and status codes', 'ASSIGNMENT', 'Complete a hands-on task for Error contracts and status codes. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'spring-boot-microservices' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '2eb964b8-73f5-5cfe-b12b-c7dd7d736e90', c.id, 3, 'Data and transactions', 'Practise Data and transactions with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'spring-boot-microservices'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '9d45b3ed-15b4-50ea-897e-59f72a154729', m.id, 1, 'JDBC and Spring Data JPA', 'QUIZ', 'Check your understanding of JDBC and Spring Data JPA with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'spring-boot-microservices' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '8941a4ad-1369-5398-97f5-d910111be492', m.id, 2, 'Entities, repositories and mappings', 'ASSIGNMENT', 'Complete a hands-on task for Entities, repositories and mappings. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'spring-boot-microservices' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'cf9334ea-f709-585a-b869-aac55acc3fd7', m.id, 3, 'Transactions, isolation and locking', 'ARTICLE', 'Study the notes and examples for Transactions, isolation and locking, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'spring-boot-microservices' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '674cdbea-4a2a-569c-9196-de77b3bc7376', c.id, 4, 'Microservices patterns', 'Bring Microservices patterns together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'spring-boot-microservices'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd6766a4f-b157-582f-aa44-2e19c049eeee', m.id, 1, 'Bounded contexts and service decomposition', 'ASSIGNMENT', 'Complete a hands-on task for Bounded contexts and service decomposition. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'spring-boot-microservices' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'c8e8b175-6e36-5233-a28b-6a6dbb55ee5b', m.id, 2, 'Discovery and gateway routing', 'ARTICLE', 'Study the notes and examples for Discovery and gateway routing, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'spring-boot-microservices' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '28dfd24f-639d-5d62-8f1b-9b7c1da50cc6', m.id, 3, 'Resilience and configuration management', 'VIDEO', 'Watch the guided walkthrough for Resilience and configuration management. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'spring-boot-microservices' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'ceb8fdc4-2a6a-5561-807e-4e022046f9c2', c.id, 5, 'Security, testing and delivery', 'Build the foundations of Security, testing and delivery with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'spring-boot-microservices'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a861915d-2864-5e13-acb6-fb1e9f784db8', m.id, 1, 'JWT validation and RBAC', 'ARTICLE', 'Study the notes and examples for JWT validation and RBAC, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'spring-boot-microservices' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '7157b8f9-2915-589a-a2fc-3295a2b9f6fc', m.id, 2, 'Integration tests and test slices', 'VIDEO', 'Watch the guided walkthrough for Integration tests and test slices. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'spring-boot-microservices' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '760a2cac-6776-5538-94fb-8b045077765e', m.id, 3, 'Containers and observability', 'LIVE_SESSION', 'Join the guided session on Containers and observability. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'spring-boot-microservices' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

-- javascript-masterclass: JavaScript Masterclass
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '4d10ff7b-139e-5074-b963-b5364f00ddbb', c.id, 1, 'Language fundamentals', 'Build the foundations of Language fundamentals with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'javascript-masterclass'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '6e7d1559-6589-5ee4-ac6a-f6cc08772086', m.id, 1, 'Variables, types and conversions', 'VIDEO', 'Watch the guided walkthrough for Variables, types and conversions. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javascript-masterclass' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '7e5a05a4-e161-565f-a4cd-e67c4332cc19', m.id, 2, 'Operators and control flow', 'VIDEO', 'Watch the guided walkthrough for Operators and control flow. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javascript-masterclass' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '22438ef2-1197-53a5-a061-f89f29b53b24', m.id, 3, 'Functions, scope and closures', 'QUIZ', 'Check your understanding of Functions, scope and closures with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javascript-masterclass' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'f8838577-17c2-5b32-ba5d-2783eda654d1', c.id, 2, 'Objects, arrays and modern syntax', 'Apply Objects, arrays and modern syntax to realistic examples from the JavaScript Masterclass course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'javascript-masterclass'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'bbf52b10-e8ea-54ff-9c89-a7809e79723a', m.id, 1, 'Array methods and iteration', 'VIDEO', 'Watch the guided walkthrough for Array methods and iteration. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javascript-masterclass' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '0c171630-6a00-524c-873e-9fd2cfb31f50', m.id, 2, 'Destructuring, spread and rest', 'QUIZ', 'Check your understanding of Destructuring, spread and rest with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javascript-masterclass' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '3b92490c-bc1f-520c-bd52-790e6bee10f5', m.id, 3, 'ES modules and classes', 'ASSIGNMENT', 'Complete a hands-on task for ES modules and classes. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javascript-masterclass' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'd8e096e5-de18-572a-a0ea-90670455d37a', c.id, 3, 'Asynchronous JavaScript', 'Practise Asynchronous JavaScript with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'javascript-masterclass'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd200af7e-ef85-5aa4-a472-d0a230de1685', m.id, 1, 'Promises and chaining', 'QUIZ', 'Check your understanding of Promises and chaining with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javascript-masterclass' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '926d7bfd-c768-5b4c-a098-12366ca2a702', m.id, 2, 'async and await', 'ASSIGNMENT', 'Complete a hands-on task for async and await. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javascript-masterclass' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'dff69211-5883-5318-9a90-b3b27f32296d', m.id, 3, 'Fetch, errors and cancellation', 'ARTICLE', 'Study the notes and examples for Fetch, errors and cancellation, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javascript-masterclass' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '7b90c534-a9e0-5f7b-9abd-e06c4203c806', c.id, 4, 'Browser APIs and projects', 'Bring Browser APIs and projects together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'javascript-masterclass'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'fa6610dc-b14d-5df4-a1be-e723d8fc9679', m.id, 1, 'DOM selection and events', 'ASSIGNMENT', 'Complete a hands-on task for DOM selection and events. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javascript-masterclass' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '72a92ad4-aac4-5800-90aa-d022a1eadc51', m.id, 2, 'Forms and browser storage', 'ARTICLE', 'Study the notes and examples for Forms and browser storage, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javascript-masterclass' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '74affd80-ec6b-5f5e-9d7f-a07ea84b8620', m.id, 3, 'REST CRUD capstone', 'LIVE_SESSION', 'Join the guided session on REST CRUD capstone. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'javascript-masterclass' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

-- nodejs-backend: Node.js Backend Development
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '37109a70-8dea-5b1c-b965-ba53ebc934ec', c.id, 1, 'Runtime foundations', 'Build the foundations of Runtime foundations with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'nodejs-backend'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a70de2f7-0038-5337-b201-0dfa43d73ea6', m.id, 1, 'V8, libuv and the event loop', 'VIDEO', 'Watch the guided walkthrough for V8, libuv and the event loop. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'nodejs-backend' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'e352f6ca-ff9b-5200-9f21-984f11e10226', m.id, 2, 'CommonJS, ES modules and npm', 'VIDEO', 'Watch the guided walkthrough for CommonJS, ES modules and npm. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'nodejs-backend' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '72d2e194-575e-5984-8e2b-ca1a3253303c', m.id, 3, 'TypeScript with Node.js', 'QUIZ', 'Check your understanding of TypeScript with Node.js with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'nodejs-backend' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '18bbc39b-a39e-5b39-96c9-964880248e83', c.id, 2, 'Core APIs and asynchronous work', 'Apply Core APIs and asynchronous work to realistic examples from the Node.js Backend Development course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'nodejs-backend'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'db41fa00-3808-53fa-b612-62e28a891c8c', m.id, 1, 'File system and paths', 'VIDEO', 'Watch the guided walkthrough for File system and paths. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'nodejs-backend' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '51f650c3-d34a-548d-be39-8bff45d7201a', m.id, 2, 'Buffers, streams and crypto', 'QUIZ', 'Check your understanding of Buffers, streams and crypto with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'nodejs-backend' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'f0867f6d-3422-5ba5-8c1d-bda9536a90d8', m.id, 3, 'Events and error handling', 'ASSIGNMENT', 'Complete a hands-on task for Events and error handling. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'nodejs-backend' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '93507565-4567-5973-804f-06474ef74980', c.id, 3, 'Express services', 'Practise Express services with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'nodejs-backend'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '1332aad7-36fc-5b1b-99ce-d912884f3ebe', m.id, 1, 'Middleware and routing', 'QUIZ', 'Check your understanding of Middleware and routing with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'nodejs-backend' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '5be96629-61d6-5fef-8dcd-abf83f8eeb5f', m.id, 2, 'Controllers and service layers', 'ASSIGNMENT', 'Complete a hands-on task for Controllers and service layers. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'nodejs-backend' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '930b387f-ef74-5e1b-9e93-682a8c6ad249', m.id, 3, 'Validation and API contracts', 'ARTICLE', 'Study the notes and examples for Validation and API contracts, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'nodejs-backend' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '3a410555-117a-5e39-aa48-dd6627139eff', c.id, 4, 'Data and security', 'Bring Data and security together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'nodejs-backend'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'fb349b0a-20f8-5ba1-8a2f-afcd853c9610', m.id, 1, 'MongoDB and Mongoose', 'ASSIGNMENT', 'Complete a hands-on task for MongoDB and Mongoose. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'nodejs-backend' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'f2cc0da7-c4cd-5f96-96aa-20e08ff94aa3', m.id, 2, 'JWT authentication and RBAC', 'ARTICLE', 'Study the notes and examples for JWT authentication and RBAC, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'nodejs-backend' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'ef3fdbc4-3e11-5fb8-ad16-9d767342bf7b', m.id, 3, 'Uploads and external integrations', 'VIDEO', 'Watch the guided walkthrough for Uploads and external integrations. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'nodejs-backend' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'f28ba59d-9b71-5cce-9543-3aacf3a2c010', c.id, 5, 'Production readiness', 'Build the foundations of Production readiness with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'nodejs-backend'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '1913fb51-d3a3-5e0c-b85f-23bc91aa3407', m.id, 1, 'Testing and logging', 'ARTICLE', 'Study the notes and examples for Testing and logging, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'nodejs-backend' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '25f189f2-43a2-5406-adae-60fb9400a342', m.id, 2, 'Configuration and secrets', 'VIDEO', 'Watch the guided walkthrough for Configuration and secrets. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'nodejs-backend' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '2cbcb7d2-e59b-52c6-84d7-5c057edbc97e', m.id, 3, 'Deployment and performance', 'LIVE_SESSION', 'Join the guided session on Deployment and performance. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'nodejs-backend' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

-- angular-development: Angular Development
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '9c2997c3-e716-5992-aabb-f086e4953d9d', c.id, 1, 'TypeScript and Angular basics', 'Build the foundations of TypeScript and Angular basics with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'angular-development'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'bf88a9f5-465a-5116-bd8d-992f1ea1ae50', m.id, 1, 'Tooling and project structure', 'VIDEO', 'Watch the guided walkthrough for Tooling and project structure. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'angular-development' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd94f45e0-bd20-5978-ada0-b80af1c2c163', m.id, 2, 'Components and templates', 'VIDEO', 'Watch the guided walkthrough for Components and templates. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'angular-development' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '65467267-ff05-5a86-b9d4-0c988228b951', m.id, 3, 'Binding, directives and pipes', 'QUIZ', 'Check your understanding of Binding, directives and pipes with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'angular-development' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '643c98e5-bdf7-5508-b449-f3c7a29bb57b', c.id, 2, 'Forms and state', 'Apply Forms and state to realistic examples from the Angular Development course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'angular-development'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'c7b73456-f8f1-5160-92a3-ed429ea3f78d', m.id, 1, 'Template-driven forms', 'VIDEO', 'Watch the guided walkthrough for Template-driven forms. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'angular-development' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '10b04ba1-e9d3-553b-b16c-cb9670694f3f', m.id, 2, 'Reactive forms and validators', 'QUIZ', 'Check your understanding of Reactive forms and validators with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'angular-development' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '16e44eaa-b7d2-5a97-a2a2-a7ae5dfd4b0a', m.id, 3, 'Services and dependency injection', 'ASSIGNMENT', 'Complete a hands-on task for Services and dependency injection. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'angular-development' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'e9af36e1-0cd8-5105-b04a-9ef1b21764bc', c.id, 3, 'RxJS and HTTP', 'Practise RxJS and HTTP with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'angular-development'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '0ff6f4ef-65d5-5c64-ac43-59c7822dad70', m.id, 1, 'Observables and common operators', 'QUIZ', 'Check your understanding of Observables and common operators with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'angular-development' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '4f75ce5e-0060-5799-a19c-b3db2cd2e9e7', m.id, 2, 'HttpClient and interceptors', 'ASSIGNMENT', 'Complete a hands-on task for HttpClient and interceptors. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'angular-development' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '6cda087a-8535-5585-8212-fddd1672c44f', m.id, 3, 'Error handling and caching', 'ARTICLE', 'Study the notes and examples for Error handling and caching, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'angular-development' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '7705fc91-40d0-5bb7-9687-e168952ca81d', c.id, 4, 'Routing and delivery', 'Bring Routing and delivery together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'angular-development'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a6c0feec-10b7-5d37-97be-82c7a19e781f', m.id, 1, 'Router configuration and guards', 'ASSIGNMENT', 'Complete a hands-on task for Router configuration and guards. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'angular-development' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '157c9142-528b-5f99-a2c4-7c1f56a66988', m.id, 2, 'Lazy-loaded feature modules', 'ARTICLE', 'Study the notes and examples for Lazy-loaded feature modules, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'angular-development' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '8e9cd6e0-0933-5377-ba76-9970910d342a', m.id, 3, 'Build, tests and deployment', 'LIVE_SESSION', 'Join the guided session on Build, tests and deployment. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'angular-development' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

-- sql-database: SQL & Database Management
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '55c88889-f040-5072-849d-78ee2ff0b37e', c.id, 1, 'Relational foundations', 'Build the foundations of Relational foundations with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'sql-database'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd324dee5-9a74-50c8-a7b8-75a8c3e0dcf5', m.id, 1, 'Tables, rows and keys', 'VIDEO', 'Watch the guided walkthrough for Tables, rows and keys. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sql-database' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '372278e0-34b3-5ce9-b56c-c0de5d63a00e', m.id, 2, 'Data types and constraints', 'VIDEO', 'Watch the guided walkthrough for Data types and constraints. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sql-database' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'cd5807c0-979c-5233-881d-b61c9cc48cfe', m.id, 3, 'Normalisation to BCNF', 'QUIZ', 'Check your understanding of Normalisation to BCNF with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sql-database' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'c323fcc1-21c9-5623-9692-7f584933aa46', c.id, 2, 'DDL and DML', 'Apply DDL and DML to realistic examples from the SQL & Database Management course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'sql-database'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'f48ce586-bf47-5033-aa26-7a5f1b4b7b61', m.id, 1, 'CREATE, ALTER and DROP', 'VIDEO', 'Watch the guided walkthrough for CREATE, ALTER and DROP. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sql-database' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a67ee91e-13b5-53d6-8167-82b64e121b3c', m.id, 2, 'INSERT, UPDATE and DELETE', 'QUIZ', 'Check your understanding of INSERT, UPDATE and DELETE with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sql-database' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '8727a03f-adad-5cb3-81c5-588248c120d9', m.id, 3, 'Safe changes and transactions', 'ASSIGNMENT', 'Complete a hands-on task for Safe changes and transactions. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sql-database' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'fd7dc964-8b5c-5c4a-ad6a-0df48afda522', c.id, 3, 'SELECT and joins', 'Practise SELECT and joins with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'sql-database'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '64cc2fe7-dd89-5f1b-8d9b-246aabaea6a2', m.id, 1, 'Projection, filtering and sorting', 'QUIZ', 'Check your understanding of Projection, filtering and sorting with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sql-database' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '80841929-edbb-5b39-9db9-364d3f3c9e85', m.id, 2, 'Inner and outer joins', 'ASSIGNMENT', 'Complete a hands-on task for Inner and outer joins. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sql-database' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'aef5c239-2589-5dc8-b80e-5435ef48df83', m.id, 3, 'Set operations and subqueries', 'ARTICLE', 'Study the notes and examples for Set operations and subqueries, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sql-database' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '67c293b0-57ea-5d9f-83a4-41c62a355021', c.id, 4, 'Advanced querying', 'Bring Advanced querying together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'sql-database'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd6619636-76c3-54d1-bf83-0e4e2db664a1', m.id, 1, 'CTEs and window functions', 'ASSIGNMENT', 'Complete a hands-on task for CTEs and window functions. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sql-database' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '921f5f2e-128e-51cf-b1fd-928279a7043c', m.id, 2, 'Aggregation and grouping', 'ARTICLE', 'Study the notes and examples for Aggregation and grouping, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sql-database' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'ac5997e8-2ebe-513c-9dd4-ba13db29def8', m.id, 3, 'Indexes and query plans', 'VIDEO', 'Watch the guided walkthrough for Indexes and query plans. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sql-database' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'ac720fbd-4672-5aa3-a0fc-5d86f18fb02c', c.id, 5, 'Application database work', 'Build the foundations of Application database work with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'sql-database'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '86373246-6bbe-5107-b8e1-0f91519424e1', m.id, 1, 'ACID and locking', 'ARTICLE', 'Study the notes and examples for ACID and locking, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sql-database' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '90b3656e-2eb9-552a-ac18-7cf68706f474', m.id, 2, 'Views, routines and backups', 'VIDEO', 'Watch the guided walkthrough for Views, routines and backups. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sql-database' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '2f7c0632-c38d-5214-ba97-21191fabbd58', m.id, 3, 'Using SQL from applications', 'LIVE_SESSION', 'Join the guided session on Using SQL from applications. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'sql-database' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

-- machine-learning-python: Machine Learning with Python
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '02610f0a-2f5c-5bca-af2d-b48457c842ae', c.id, 1, 'Python and the numerical stack', 'Build the foundations of Python and the numerical stack with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'machine-learning-python'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '3b09623e-1b4b-59a1-bc66-c9c2fcc60a43', m.id, 1, 'NumPy arrays and vectorised work', 'VIDEO', 'Watch the guided walkthrough for NumPy arrays and vectorised work. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'machine-learning-python' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '711a8668-b382-581c-a446-fb333ca9746d', m.id, 2, 'Pandas feature preparation', 'VIDEO', 'Watch the guided walkthrough for Pandas feature preparation. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'machine-learning-python' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '76b02038-edc3-5c57-bf5c-484161836af4', m.id, 3, 'Plotting model inputs and outputs', 'QUIZ', 'Check your understanding of Plotting model inputs and outputs with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'machine-learning-python' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '3284c15f-f496-5c99-aabe-34397ed2dd8a', c.id, 2, 'Supervised learning', 'Apply Supervised learning to realistic examples from the Machine Learning with Python course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'machine-learning-python'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '194958fb-a4e8-593e-baad-93151d8ae1ef', m.id, 1, 'Linear and logistic regression', 'VIDEO', 'Watch the guided walkthrough for Linear and logistic regression. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'machine-learning-python' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '81c1efba-d3e8-5a56-b473-dca24d10e90f', m.id, 2, 'Decision trees and random forests', 'QUIZ', 'Check your understanding of Decision trees and random forests with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'machine-learning-python' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '345e7588-0560-5a1d-92a2-29a91255fe20', m.id, 3, 'Metrics and validation', 'ASSIGNMENT', 'Complete a hands-on task for Metrics and validation. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'machine-learning-python' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'f5735ace-8384-590c-b6ec-1680bb80e9f2', c.id, 3, 'Unsupervised learning', 'Practise Unsupervised learning with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'machine-learning-python'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '90d28ea3-f9a5-5cfd-88bf-f0dd17279bb9', m.id, 1, 'Clustering methods', 'QUIZ', 'Check your understanding of Clustering methods with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'machine-learning-python' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '0d0c846e-d90a-54ac-9c23-4870a28f9eba', m.id, 2, 'Dimensionality reduction', 'ASSIGNMENT', 'Complete a hands-on task for Dimensionality reduction. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'machine-learning-python' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '59060dcd-b535-5c6b-a8d6-c8eff69c1cf5', m.id, 3, 'Model selection without labels', 'ARTICLE', 'Study the notes and examples for Model selection without labels, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'machine-learning-python' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '24c2bd62-04c7-5e98-aa9c-cc576a56b8e4', c.id, 4, 'Production workflow', 'Bring Production workflow together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'machine-learning-python'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'c831f18b-766e-5c55-a468-d46fb37bc228', m.id, 1, 'Scikit-learn pipelines', 'ASSIGNMENT', 'Complete a hands-on task for Scikit-learn pipelines. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'machine-learning-python' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'e1f9d000-de0b-50b0-8b95-8c58baaa14b1', m.id, 2, 'Cross-validation and tuning', 'ARTICLE', 'Study the notes and examples for Cross-validation and tuning, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'machine-learning-python' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'bbbbe988-8cc6-5176-b6bf-b2469e5372ab', m.id, 3, 'Exporting and monitoring models', 'LIVE_SESSION', 'Join the guided session on Exporting and monitoring models. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'machine-learning-python' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

-- deep-learning: Deep Learning & Neural Networks
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '6411f9b0-f8c1-519f-aa77-ea68097b69c6', c.id, 1, 'Neural network foundations', 'Build the foundations of Neural network foundations with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'deep-learning'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '10783905-e65b-5912-9cd9-fcb994153a6d', m.id, 1, 'Perceptrons and activation functions', 'VIDEO', 'Watch the guided walkthrough for Perceptrons and activation functions. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'deep-learning' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '78eab903-25eb-5a9b-ad7e-2bdb520dd931', m.id, 2, 'Forward and backward propagation', 'VIDEO', 'Watch the guided walkthrough for Forward and backward propagation. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'deep-learning' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'b6ab7151-c13a-5df1-82d2-6d232b700133', m.id, 3, 'Loss functions and optimisers', 'QUIZ', 'Check your understanding of Loss functions and optimisers with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'deep-learning' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '63771a7d-df3b-580b-b2b8-37a49a4058f4', c.id, 2, 'Training deep models', 'Apply Training deep models to realistic examples from the Deep Learning & Neural Networks course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'deep-learning'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '69acc589-ecc2-530b-b8f7-4e02afe779d3', m.id, 1, 'Dataset preparation and augmentation', 'VIDEO', 'Watch the guided walkthrough for Dataset preparation and augmentation. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'deep-learning' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'bb4b839a-1c7b-5b4a-987f-134419d36d38', m.id, 2, 'Regularisation and dropout', 'QUIZ', 'Check your understanding of Regularisation and dropout with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'deep-learning' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'cca6aeda-d970-58ba-93ee-7dde53c09279', m.id, 3, 'Learning rates and schedules', 'ASSIGNMENT', 'Complete a hands-on task for Learning rates and schedules. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'deep-learning' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'f9512c03-806d-5e24-9f86-4de958a1a198', c.id, 3, 'Modern architectures', 'Practise Modern architectures with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'deep-learning'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '3b722b82-d4e6-5850-a4c7-0e906efe5128', m.id, 1, 'Convolutional networks for vision', 'QUIZ', 'Check your understanding of Convolutional networks for vision with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'deep-learning' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '3a7e2039-24c0-525c-9787-b6f93bcbace9', m.id, 2, 'Recurrent networks for sequences', 'ASSIGNMENT', 'Complete a hands-on task for Recurrent networks for sequences. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'deep-learning' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '4b80cb72-3ade-513d-959f-048c9c45f14b', m.id, 3, 'Transformers and attention', 'ARTICLE', 'Study the notes and examples for Transformers and attention, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'deep-learning' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '9b94ac4c-0b56-5209-ae21-78cfad7bd89a', c.id, 4, 'Practical delivery', 'Bring Practical delivery together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'deep-learning'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd709bb69-fd54-5255-95ee-e4c6a1578ac1', m.id, 1, 'TensorFlow or PyTorch basics', 'ASSIGNMENT', 'Complete a hands-on task for TensorFlow or PyTorch basics. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'deep-learning' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '6e5ebfe1-78bd-5d48-8143-9dfe59f3924b', m.id, 2, 'Transfer learning', 'ARTICLE', 'Study the notes and examples for Transfer learning, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'deep-learning' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '63bd5855-5f6a-5132-a161-992b4421b7ad', m.id, 3, 'Evaluation and deployment', 'LIVE_SESSION', 'Join the guided session on Evaluation and deployment. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'deep-learning' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

-- prompt-engineering: Prompt Engineering
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '45278a78-f9b3-588c-8476-758cf287ead0', c.id, 1, 'Prompt fundamentals', 'Build the foundations of Prompt fundamentals with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'prompt-engineering'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '66d46736-7f61-5190-ad0d-320500cf84cf', m.id, 1, 'Roles, instructions and constraints', 'VIDEO', 'Watch the guided walkthrough for Roles, instructions and constraints. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'prompt-engineering' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'eafe6815-bac3-5f54-ac1d-8a63b02f45af', m.id, 2, 'Context windows and token budget', 'VIDEO', 'Watch the guided walkthrough for Context windows and token budget. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'prompt-engineering' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '3eccb7ce-6395-5716-a9cc-33efb4620dec', m.id, 3, 'Iterating on a prompt', 'QUIZ', 'Check your understanding of Iterating on a prompt with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'prompt-engineering' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'c0c5ed2f-82ef-598c-8f90-87fcdbf26ded', c.id, 2, 'Advanced prompt patterns', 'Apply Advanced prompt patterns to realistic examples from the Prompt Engineering course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'prompt-engineering'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'dc888822-9d63-5c6a-91a1-a7f986cf1bd9', m.id, 1, 'Few-shot examples', 'VIDEO', 'Watch the guided walkthrough for Few-shot examples. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'prompt-engineering' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'cca5d4c9-a090-50db-a273-332ae8a9fd90', m.id, 2, 'Decomposition and reasoning steps', 'QUIZ', 'Check your understanding of Decomposition and reasoning steps with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'prompt-engineering' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '860c9dbe-dd52-5918-b34b-b682af2f09b8', m.id, 3, 'Structured and validated outputs', 'ASSIGNMENT', 'Complete a hands-on task for Structured and validated outputs. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'prompt-engineering' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '6149a1aa-49bc-555f-804a-61ca4a461e30', c.id, 3, 'Workflow patterns', 'Practise Workflow patterns with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'prompt-engineering'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '3d4d1edf-9fd1-5e3a-849a-13b51478147d', m.id, 1, 'Retrieval-augmented prompts', 'QUIZ', 'Check your understanding of Retrieval-augmented prompts with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'prompt-engineering' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '4f3a19a1-861f-5976-93ab-ade5e57027dd', m.id, 2, 'Tool use and function calling', 'ASSIGNMENT', 'Complete a hands-on task for Tool use and function calling. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'prompt-engineering' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'c5a7b1a7-8d65-53c3-98b2-dcea53c1614c', m.id, 3, 'Multi-step agent prompts', 'ARTICLE', 'Study the notes and examples for Multi-step agent prompts, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'prompt-engineering' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '03f17ab4-eb2f-5f4f-a3b0-552211fc23e3', c.id, 4, 'Evaluation and safety', 'Bring Evaluation and safety together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'prompt-engineering'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'e4766d64-c74e-5f29-84b4-42120e035ca0', m.id, 1, 'Testing prompt quality', 'ASSIGNMENT', 'Complete a hands-on task for Testing prompt quality. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'prompt-engineering' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '71e21cb9-de56-5d35-9ba6-7ca9dc838b2f', m.id, 2, 'Handling ambiguity and hallucination', 'ARTICLE', 'Study the notes and examples for Handling ambiguity and hallucination, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'prompt-engineering' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '421d8cba-1bf7-5270-89ce-344d227d0152', m.id, 3, 'Privacy, guardrails and refusal behaviour', 'LIVE_SESSION', 'Join the guided session on Privacy, guardrails and refusal behaviour. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'prompt-engineering' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

-- ai-agent-development: AI Agent Development
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'd7c90b72-ea99-5c14-8f2e-6a452aa926ab', c.id, 1, 'Agent foundations', 'Build the foundations of Agent foundations with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'ai-agent-development'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'ff4003fc-e36a-51ea-aeb2-cc3a18d322e1', m.id, 1, 'What makes an application an agent', 'VIDEO', 'Watch the guided walkthrough for What makes an application an agent. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ai-agent-development' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd05ecb4e-76a2-5082-8c1a-8d01f1a7a43d', m.id, 2, 'Models, tools and memory', 'VIDEO', 'Watch the guided walkthrough for Models, tools and memory. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ai-agent-development' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '14cd514d-da52-5816-8415-4467d80d24ee', m.id, 3, 'Task decomposition and planning', 'QUIZ', 'Check your understanding of Task decomposition and planning with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ai-agent-development' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'f54bce16-4ac6-5dc5-b302-126faf903c75', c.id, 2, 'Tool use and orchestration', 'Apply Tool use and orchestration to realistic examples from the AI Agent Development course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'ai-agent-development'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'b7357cf0-338d-5511-82e1-47b308e2c4de', m.id, 1, 'Function calling contracts', 'VIDEO', 'Watch the guided walkthrough for Function calling contracts. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ai-agent-development' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'e4395525-172a-5ea7-b6fa-cb2458a33533', m.id, 2, 'Planning loops and control flow', 'QUIZ', 'Check your understanding of Planning loops and control flow with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ai-agent-development' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '21b6bd8c-15be-5f60-b21e-9616aa978de4', m.id, 3, 'Error recovery and stopping rules', 'ASSIGNMENT', 'Complete a hands-on task for Error recovery and stopping rules. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ai-agent-development' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '3d4e5ea8-6ac0-5262-b938-543b3d4c6e76', c.id, 3, 'Retrieval and memory', 'Practise Retrieval and memory with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'ai-agent-development'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'f09775c3-8010-5f7e-bb8d-2363c6afac04', m.id, 1, 'Vector search and source selection', 'QUIZ', 'Check your understanding of Vector search and source selection with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ai-agent-development' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '312f0e6b-6503-5244-8a09-33dfa1e77a4a', m.id, 2, 'Conversation and task memory', 'ASSIGNMENT', 'Complete a hands-on task for Conversation and task memory. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ai-agent-development' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '4ba448e1-225a-56fb-ac1b-cb6a3cb2f999', m.id, 3, 'Source attribution and freshness', 'ARTICLE', 'Study the notes and examples for Source attribution and freshness, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ai-agent-development' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '10aeac35-8634-5865-b5b6-b4eedc9982c1', c.id, 4, 'Building and evaluating agents', 'Bring Building and evaluating agents together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'ai-agent-development'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a1d36f5f-d810-5052-a720-6015a8fd1831', m.id, 1, 'Agent framework setup', 'ASSIGNMENT', 'Complete a hands-on task for Agent framework setup. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ai-agent-development' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'fce202cf-0640-5b93-aadd-d0367d30a15f', m.id, 2, 'Safety guardrails', 'ARTICLE', 'Study the notes and examples for Safety guardrails, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ai-agent-development' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '3e47229a-ab0a-53a9-b5a7-c9e7d07ce405', m.id, 3, 'Testing, cost and monitoring', 'LIVE_SESSION', 'Join the guided session on Testing, cost and monitoring. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ai-agent-development' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

-- aws-cloud: Cloud Computing with AWS
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'a6ab0fb3-e9fa-55b8-873d-bf4f3b00cab0', c.id, 1, 'Cloud foundations', 'Build the foundations of Cloud foundations with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'aws-cloud'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '76d53c4c-52a5-58fb-b3a3-ad02a9c7d7cc', m.id, 1, 'Shared responsibility model', 'VIDEO', 'Watch the guided walkthrough for Shared responsibility model. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'aws-cloud' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '27d44fdc-ac0e-500f-be27-1aac5f26e933', m.id, 2, 'Regions and availability zones', 'VIDEO', 'Watch the guided walkthrough for Regions and availability zones. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'aws-cloud' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '339072b9-485c-5dd0-ae92-48b771053c59', m.id, 3, 'Pricing and cost awareness', 'QUIZ', 'Check your understanding of Pricing and cost awareness with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'aws-cloud' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '5c9d1e2b-6d02-511b-a9b3-830d18bcabd9', c.id, 2, 'Core AWS services', 'Apply Core AWS services to realistic examples from the Cloud Computing with AWS course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'aws-cloud'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '5b11d712-9965-5649-8845-788f87af2e87', m.id, 1, 'IAM users, roles and policies', 'VIDEO', 'Watch the guided walkthrough for IAM users, roles and policies. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'aws-cloud' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '648ae316-d7f1-549b-965d-bc20d37b5d5b', m.id, 2, 'S3 storage and object access', 'QUIZ', 'Check your understanding of S3 storage and object access with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'aws-cloud' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '55f8582b-89d3-5036-a31a-28068e7e7b29', m.id, 3, 'EC2 and virtual networking', 'ASSIGNMENT', 'Complete a hands-on task for EC2 and virtual networking. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'aws-cloud' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'be3b2d7b-b1b5-5594-a401-a5aa0a063b47', c.id, 3, 'Application deployment', 'Practise Application deployment with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'aws-cloud'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '048d0d60-a69b-5699-a24a-37bb7f055cf6', m.id, 1, 'Managed runtime options', 'QUIZ', 'Check your understanding of Managed runtime options with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'aws-cloud' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '8bfeda59-caaf-5301-bc4c-d572a836981c', m.id, 2, 'RDS and managed data', 'ASSIGNMENT', 'Complete a hands-on task for RDS and managed data. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'aws-cloud' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '52090fcc-0a3a-5baa-9e39-6bc3d2a139fd', m.id, 3, 'Load balancing and scaling', 'ARTICLE', 'Study the notes and examples for Load balancing and scaling, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'aws-cloud' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '26ce1e8a-88c5-57f3-89e1-33869af97504', c.id, 4, 'Operations and security', 'Bring Operations and security together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'aws-cloud'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'ca700942-157a-5dc7-a5e6-e01fef359158', m.id, 1, 'VPC design and security groups', 'ASSIGNMENT', 'Complete a hands-on task for VPC design and security groups. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'aws-cloud' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '96555ddb-405e-56f2-af60-146647bd368b', m.id, 2, 'CloudWatch metrics and alarms', 'ARTICLE', 'Study the notes and examples for CloudWatch metrics and alarms, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'aws-cloud' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'cfb9851a-7e1f-5fba-9a04-60c5130989dc', m.id, 3, 'Backup, recovery and cost controls', 'LIVE_SESSION', 'Join the guided session on Backup, recovery and cost controls. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'aws-cloud' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

-- devops-engineering: DevOps Engineering
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '00a9973b-c3b1-5369-a716-d6d974b654e7', c.id, 1, 'DevOps foundations', 'Build the foundations of DevOps foundations with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'devops-engineering'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '8812a842-cb4e-5dbc-b468-105caf61d717', m.id, 1, 'Culture and delivery flow', 'VIDEO', 'Watch the guided walkthrough for Culture and delivery flow. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'devops-engineering' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'e9eb617a-44f6-5d89-81ea-c0602a4cafae', m.id, 2, 'Version control workflows', 'VIDEO', 'Watch the guided walkthrough for Version control workflows. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'devops-engineering' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'e09421b2-a17a-5c2d-b479-0056bab135e9', m.id, 3, 'Build and test automation', 'QUIZ', 'Check your understanding of Build and test automation with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'devops-engineering' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'cef26650-0400-57e0-a231-042ee6af6a49', c.id, 2, 'CI/CD pipelines', 'Apply CI/CD pipelines to realistic examples from the DevOps Engineering course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'devops-engineering'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a5844097-6e41-5fcd-a3ad-84c4c2e04a11', m.id, 1, 'Pipeline stages and artefacts', 'VIDEO', 'Watch the guided walkthrough for Pipeline stages and artefacts. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'devops-engineering' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '5bcd0db4-b176-5155-bd60-ae4d30d4d1ac', m.id, 2, 'Quality gates', 'QUIZ', 'Check your understanding of Quality gates with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'devops-engineering' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '0112f48c-183b-52cc-8115-a7b4bb8f4d2d', m.id, 3, 'Deployment strategies and rollbacks', 'ASSIGNMENT', 'Complete a hands-on task for Deployment strategies and rollbacks. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'devops-engineering' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'e5ecf236-5cda-5e4b-bd6e-3afd11c219ca', c.id, 3, 'Containers and orchestration', 'Practise Containers and orchestration with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'devops-engineering'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '720b90df-ac3e-5bfa-8085-1075a9b720bc', m.id, 1, 'Docker images and registries', 'QUIZ', 'Check your understanding of Docker images and registries with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'devops-engineering' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'fea7fdad-d612-56a9-96ba-d63bbcfe2989', m.id, 2, 'Compose for local environments', 'ASSIGNMENT', 'Complete a hands-on task for Compose for local environments. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'devops-engineering' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '6c8d1f0a-224f-58e4-9c49-7c27b2488321', m.id, 3, 'Kubernetes deployments and services', 'ARTICLE', 'Study the notes and examples for Kubernetes deployments and services, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'devops-engineering' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'd1816126-ee39-57d0-8b54-30ff9edd6348', c.id, 4, 'Operations', 'Bring Operations together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'devops-engineering'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '331b7ee8-8bf0-5ddb-9194-50c7a73585c9', m.id, 1, 'Infrastructure as code', 'ASSIGNMENT', 'Complete a hands-on task for Infrastructure as code. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'devops-engineering' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'bd941079-aea7-5cee-bdab-242d91d35688', m.id, 2, 'Monitoring and logging', 'ARTICLE', 'Study the notes and examples for Monitoring and logging, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'devops-engineering' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a108dbad-3e71-571f-b4c4-6957b5d5d577', m.id, 3, 'Incident response and reliability', 'LIVE_SESSION', 'Join the guided session on Incident response and reliability. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'devops-engineering' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

-- docker-kubernetes: Docker & Kubernetes
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '0841c9a1-bf34-5f0d-b2b2-6b5027bf1453', c.id, 1, 'Container foundations', 'Build the foundations of Container foundations with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'docker-kubernetes'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'fe7c6b76-2704-54b5-8e95-a3d488612023', m.id, 1, 'Images, layers and registries', 'VIDEO', 'Watch the guided walkthrough for Images, layers and registries. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'docker-kubernetes' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '0cc233c6-f9c7-5ae3-ae13-77827cebca2c', m.id, 2, 'Writing a Dockerfile', 'VIDEO', 'Watch the guided walkthrough for Writing a Dockerfile. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'docker-kubernetes' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '8dd92f39-9bd4-5fca-b1c3-697297c67589', m.id, 3, 'Building and tagging images', 'QUIZ', 'Check your understanding of Building and tagging images with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'docker-kubernetes' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '2988ed03-606e-571b-bce2-38dab158cad9', c.id, 2, 'Running containers', 'Apply Running containers to realistic examples from the Docker & Kubernetes course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'docker-kubernetes'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a40ae975-2023-5417-a2be-d270d88faaae', m.id, 1, 'Container lifecycle commands', 'VIDEO', 'Watch the guided walkthrough for Container lifecycle commands. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'docker-kubernetes' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '6d70d20a-448f-537b-be8a-06ad68e9da6a', m.id, 2, 'Volumes and networking', 'QUIZ', 'Check your understanding of Volumes and networking with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'docker-kubernetes' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '0d34b4b2-2865-5ecf-a5f8-b7102e2d0e88', m.id, 3, 'Environment and configuration', 'ASSIGNMENT', 'Complete a hands-on task for Environment and configuration. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'docker-kubernetes' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'af2cd105-400c-50af-ac93-6bc12eafc9d9', c.id, 3, 'Multi-container applications', 'Practise Multi-container applications with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'docker-kubernetes'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '015f19b5-7699-5078-960f-70a2ad586bde', m.id, 1, 'Compose services', 'QUIZ', 'Check your understanding of Compose services with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'docker-kubernetes' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '7eb49cfb-037f-5a28-870c-5c37ecc7b47f', m.id, 2, 'Health checks and dependencies', 'ASSIGNMENT', 'Complete a hands-on task for Health checks and dependencies. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'docker-kubernetes' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '5e67cf87-2d70-5b26-969c-bd4ead20e04f', m.id, 3, 'Inspecting logs and debugging', 'ARTICLE', 'Study the notes and examples for Inspecting logs and debugging, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'docker-kubernetes' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '11e11270-a989-5668-9168-274b4ace1a5c', c.id, 4, 'Kubernetes essentials', 'Bring Kubernetes essentials together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'docker-kubernetes'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '98e0b76e-fa5a-5169-a359-bdfa1fd6bedf', m.id, 1, 'Pods, replicas and deployments', 'ASSIGNMENT', 'Complete a hands-on task for Pods, replicas and deployments. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'docker-kubernetes' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '06a90fdc-ea14-536f-b052-6b4f60d25d5b', m.id, 2, 'Services and ingress', 'ARTICLE', 'Study the notes and examples for Services and ingress, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'docker-kubernetes' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '39cc6237-dc10-54d2-a45f-9bfa0f1f6f8f', m.id, 3, 'Scaling and rolling updates', 'LIVE_SESSION', 'Join the guided session on Scaling and rolling updates. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'docker-kubernetes' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

-- linux-administration: Linux System Administration
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '645a90ad-d86d-5bf5-97ac-7bed234cd8aa', c.id, 1, 'Shell foundations', 'Build the foundations of Shell foundations with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'linux-administration'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '2d184f1d-623d-55c5-95ae-cf5077d39274', m.id, 1, 'Navigation and file operations', 'VIDEO', 'Watch the guided walkthrough for Navigation and file operations. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'linux-administration' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '74437dc1-ef12-5f27-ae63-0ff657d1474d', m.id, 2, 'Text processing pipelines', 'VIDEO', 'Watch the guided walkthrough for Text processing pipelines. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'linux-administration' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '9039e5a0-b579-5add-a8ac-f206267f05f7', m.id, 3, 'Permissions and ownership', 'QUIZ', 'Check your understanding of Permissions and ownership with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'linux-administration' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'e6c41ae5-e72c-5857-8d9c-55e513269791', c.id, 2, 'Users and processes', 'Apply Users and processes to realistic examples from the Linux System Administration course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'linux-administration'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a7de959d-e0bd-5005-8307-ce5e116f3dd7', m.id, 1, 'Users, groups and sudo', 'VIDEO', 'Watch the guided walkthrough for Users, groups and sudo. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'linux-administration' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '9b039f2c-a70b-5f50-b01b-c86dc7f41a97', m.id, 2, 'Process inspection and control', 'QUIZ', 'Check your understanding of Process inspection and control with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'linux-administration' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'c2da9bca-ebc2-5f61-b879-51916a811ce7', m.id, 3, 'Systemd services and logs', 'ASSIGNMENT', 'Complete a hands-on task for Systemd services and logs. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'linux-administration' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '6ad14529-2212-590f-b718-d1a8fe1e911c', c.id, 3, 'Networking and storage', 'Practise Networking and storage with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'linux-administration'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'f63dd5a6-ef14-5909-87d6-8a84139be63b', m.id, 1, 'Interfaces, routes and DNS', 'QUIZ', 'Check your understanding of Interfaces, routes and DNS with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'linux-administration' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '94b8e30a-bbc1-54ed-b3ce-7954e7bde9e1', m.id, 2, 'Firewalls and open ports', 'ASSIGNMENT', 'Complete a hands-on task for Firewalls and open ports. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'linux-administration' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '370155de-7637-5a8e-958c-2a0e1069c09f', m.id, 3, 'Disks, partitions and mounts', 'ARTICLE', 'Study the notes and examples for Disks, partitions and mounts, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'linux-administration' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '201e0088-7297-5d7e-88cb-903805cd59c0', c.id, 4, 'Automation and hardening', 'Bring Automation and hardening together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'linux-administration'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '84fee8f5-0971-5cfc-9b90-e49c1208c520', m.id, 1, 'Shell scripts', 'ASSIGNMENT', 'Complete a hands-on task for Shell scripts. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'linux-administration' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a95ca6ff-92d1-596f-a612-5ba6a907b022', m.id, 2, 'Cron jobs', 'ARTICLE', 'Study the notes and examples for Cron jobs, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'linux-administration' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '503e1ab3-36bf-5437-a0c3-0e0fa9584fc9', m.id, 3, 'Updates, backups and audit logs', 'LIVE_SESSION', 'Join the guided session on Updates, backups and audit logs. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'linux-administration' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

-- ethical-hacking: Ethical Hacking
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '1dc5172a-2b2c-542b-9d6f-1da27dfaef66', c.id, 1, 'Security and legal foundations', 'Build the foundations of Security and legal foundations with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'ethical-hacking'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '14498ed4-b0b3-5c13-8351-18ef59cbc24b', m.id, 1, 'Scope, authorisation and rules', 'VIDEO', 'Watch the guided walkthrough for Scope, authorisation and rules. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ethical-hacking' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'eecb8636-cf34-5104-8660-d8e1c72acbd7', m.id, 2, 'Threat modelling', 'VIDEO', 'Watch the guided walkthrough for Threat modelling. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ethical-hacking' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '8d55d0c0-6d8c-59f4-9163-182454f637be', m.id, 3, 'Building an isolated lab', 'QUIZ', 'Check your understanding of Building an isolated lab with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ethical-hacking' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '7aed163e-86e1-5f3d-ae80-4437b2936061', c.id, 2, 'Reconnaissance and scanning', 'Apply Reconnaissance and scanning to realistic examples from the Ethical Hacking course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'ethical-hacking'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'f9aa1c63-4c0c-5a93-9c72-ee385a7069ae', m.id, 1, 'Passive information gathering', 'VIDEO', 'Watch the guided walkthrough for Passive information gathering. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ethical-hacking' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd44d4aba-1c86-5583-81a5-28685f563db4', m.id, 2, 'Port and service scanning', 'QUIZ', 'Check your understanding of Port and service scanning with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ethical-hacking' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '094fb83f-7677-53c8-942d-9cec8263cd01', m.id, 3, 'Service enumeration', 'ASSIGNMENT', 'Complete a hands-on task for Service enumeration. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ethical-hacking' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '830cf57a-4c5a-5f55-9d4b-28ca62102a81', c.id, 3, 'Web and network vulnerabilities', 'Practise Web and network vulnerabilities with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'ethical-hacking'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'ef8775d3-2aea-504b-9998-45db13b2f6b7', m.id, 1, 'HTTP design flaws', 'QUIZ', 'Check your understanding of HTTP design flaws with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ethical-hacking' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '95c9b5f8-8b7c-5e2f-ab2f-0980d9f9df94', m.id, 2, 'Injection and cross-site scripting', 'ASSIGNMENT', 'Complete a hands-on task for Injection and cross-site scripting. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ethical-hacking' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a7bcb2bc-d977-51bc-92ac-498b84817fe4', m.id, 3, 'Misconfigurations and default credentials', 'ARTICLE', 'Study the notes and examples for Misconfigurations and default credentials, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ethical-hacking' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'be62e925-b0b9-51cf-aa28-a02007958186', c.id, 4, 'Exploitation fundamentals', 'Bring Exploitation fundamentals together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'ethical-hacking'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'b124096a-3996-5245-853a-d0c86f88602a', m.id, 1, 'Safe proof-of-concept use', 'ASSIGNMENT', 'Complete a hands-on task for Safe proof-of-concept use. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ethical-hacking' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'db490a46-02b4-5e4d-a5d4-5ba14142442e', m.id, 2, 'Credential attacks', 'ARTICLE', 'Study the notes and examples for Credential attacks, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ethical-hacking' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'acdc70db-177b-50d2-81e8-43807cd271a5', m.id, 3, 'Persistence concepts and detection', 'VIDEO', 'Watch the guided walkthrough for Persistence concepts and detection. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ethical-hacking' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'b85250c8-82dd-505f-a4e6-53621b36f553', c.id, 5, 'Reporting and remediation', 'Build the foundations of Reporting and remediation with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'ethical-hacking'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'f470b1f4-34bb-511d-8c70-3c56739a9b71', m.id, 1, 'Collecting and protecting evidence', 'ARTICLE', 'Study the notes and examples for Collecting and protecting evidence, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ethical-hacking' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '09c9ad62-3832-5597-8da6-fc64a904b5a6', m.id, 2, 'Risk ratings and executive summaries', 'VIDEO', 'Watch the guided walkthrough for Risk ratings and executive summaries. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ethical-hacking' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '59b4c84f-1ec5-5e4b-8f6c-a4b32f409187', m.id, 3, 'Remediation plans and retesting', 'LIVE_SESSION', 'Join the guided session on Remediation plans and retesting. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'ethical-hacking' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

-- selenium-automation: Automation Testing with Selenium
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'f9e1091e-a8c0-51a3-bdd6-98fd209b10c9', c.id, 1, 'Automation foundations', 'Build the foundations of Automation foundations with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'selenium-automation'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '9a6d6ba8-801f-5ac5-a70d-395f1aa3cf1f', m.id, 1, 'Choosing what to automate', 'VIDEO', 'Watch the guided walkthrough for Choosing what to automate. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'selenium-automation' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '94befef8-e07e-5434-a378-adc54275422f', m.id, 2, 'Selenium tool stack and setup', 'VIDEO', 'Watch the guided walkthrough for Selenium tool stack and setup. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'selenium-automation' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '2e8a99ae-e6ff-58a3-b519-fd6946d7d362', m.id, 3, 'First browser test and assertions', 'QUIZ', 'Check your understanding of First browser test and assertions with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'selenium-automation' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '2de8118b-911e-5d57-b303-80e9965fa3e1', c.id, 2, 'Locators and interactions', 'Apply Locators and interactions to realistic examples from the Automation Testing with Selenium course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'selenium-automation'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a14903b5-c923-5fd8-a87d-4a0fbab0e15a', m.id, 1, 'ID, CSS and XPath locators', 'VIDEO', 'Watch the guided walkthrough for ID, CSS and XPath locators. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'selenium-automation' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '4bf7e272-b1bd-5f85-b990-b62b53031609', m.id, 2, 'Forms, dropdowns and uploads', 'QUIZ', 'Check your understanding of Forms, dropdowns and uploads with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'selenium-automation' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '8ae20c93-5156-57e5-97e3-dbe724a0685d', m.id, 3, 'Alerts, frames and browser windows', 'ASSIGNMENT', 'Complete a hands-on task for Alerts, frames and browser windows. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'selenium-automation' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '46e9602a-2788-5825-97cc-f79f8e5c7205', c.id, 3, 'Waits and reliability', 'Practise Waits and reliability with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'selenium-automation'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '1ae1775a-e1f4-599d-a96e-f60c8cb1ff23', m.id, 1, 'Implicit and explicit waits', 'QUIZ', 'Check your understanding of Implicit and explicit waits with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'selenium-automation' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '66ad40db-79b2-5758-b11f-36cf3bf1ca7d', m.id, 2, 'Diagnosing flaky tests', 'ASSIGNMENT', 'Complete a hands-on task for Diagnosing flaky tests. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'selenium-automation' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '6b6994c0-a8a7-5680-a352-d1771d855130', m.id, 3, 'Screenshots, logs and failure evidence', 'ARTICLE', 'Study the notes and examples for Screenshots, logs and failure evidence, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'selenium-automation' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '27d83ded-f1ed-510a-94d9-7a9ab0bf9adf', c.id, 4, 'Framework design', 'Bring Framework design together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'selenium-automation'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '69bbe4d3-76e1-5f28-a7e7-e07495fde16c', m.id, 1, 'Page Object Model', 'ASSIGNMENT', 'Complete a hands-on task for Page Object Model. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'selenium-automation' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '56eea7b5-70b1-5f0f-b092-ca7ec5bf8dc1', m.id, 2, 'TestNG and JUnit integration', 'ARTICLE', 'Study the notes and examples for TestNG and JUnit integration, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'selenium-automation' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'b6333ff0-6c54-5961-98dd-db35f63345ba', m.id, 3, 'Data-driven tests', 'VIDEO', 'Watch the guided walkthrough for Data-driven tests. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'selenium-automation' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '3bc9fcfc-f37c-5e41-87b1-349fb7a1cdb6', c.id, 5, 'Execution and reporting', 'Build the foundations of Execution and reporting with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'selenium-automation'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '31e1a013-cb10-5fba-9af6-14f9bdd3ea65', m.id, 1, 'Cross-browser and headless runs', 'ARTICLE', 'Study the notes and examples for Cross-browser and headless runs, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'selenium-automation' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'e86ae575-685e-509f-ad26-a02648eba92d', m.id, 2, 'Grid, containers and parallel execution', 'VIDEO', 'Watch the guided walkthrough for Grid, containers and parallel execution. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'selenium-automation' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '6ccad169-5acf-5429-8bb1-6410a0a90ba4', m.id, 3, 'CI integration and reports', 'LIVE_SESSION', 'Join the guided session on CI integration and reports. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'selenium-automation' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

-- api-testing-postman: API Testing with Postman
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '6b435085-f867-5fb3-b4a5-7aba20d132c9', c.id, 1, 'API foundations', 'Build the foundations of API foundations with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'api-testing-postman'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '658b32a9-97f7-571c-81ce-459047a90cd4', m.id, 1, 'REST resources and methods', 'VIDEO', 'Watch the guided walkthrough for REST resources and methods. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'api-testing-postman' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '38e80ca9-8668-592c-9c4e-e410fb5bda0a', m.id, 2, 'Status code semantics', 'VIDEO', 'Watch the guided walkthrough for Status code semantics. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'api-testing-postman' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'f8c94358-02c7-5a7f-a4c7-1ec151494757', m.id, 3, 'Request and response anatomy', 'QUIZ', 'Check your understanding of Request and response anatomy with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'api-testing-postman' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '575bfae7-6fe4-53a7-ad9b-77ff07dbf4a2', c.id, 2, 'Postman essentials', 'Apply Postman essentials to realistic examples from the API Testing with Postman course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'api-testing-postman'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '7aecf0cb-dd7c-5572-8c99-0da057e27f42', m.id, 1, 'Collections and requests', 'VIDEO', 'Watch the guided walkthrough for Collections and requests. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'api-testing-postman' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'add5b753-b337-5c4e-8af9-f49269a8227e', m.id, 2, 'Variables and environments', 'QUIZ', 'Check your understanding of Variables and environments with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'api-testing-postman' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'b10c3230-1abe-5dc2-bbbc-7a76f842777e', m.id, 3, 'Authorization options', 'ASSIGNMENT', 'Complete a hands-on task for Authorization options. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'api-testing-postman' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '275495a5-d35c-5f1c-a87b-444e60ab23ef', c.id, 3, 'Assertions and automation', 'Practise Assertions and automation with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'api-testing-postman'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '66d62bdc-b10d-515a-bf18-c90469536433', m.id, 1, 'Writing test scripts', 'QUIZ', 'Check your understanding of Writing test scripts with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'api-testing-postman' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '0a2abad2-70e8-54fc-ab65-338670f7f538', m.id, 2, 'Chaining requests with extracted values', 'ASSIGNMENT', 'Complete a hands-on task for Chaining requests with extracted values. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'api-testing-postman' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '0aa24337-7a57-58cd-bc56-4cb00200b7a6', m.id, 3, 'Data files and monitors', 'ARTICLE', 'Study the notes and examples for Data files and monitors, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'api-testing-postman' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'd014f371-75c6-5973-ad2d-9f01672f08c0', c.id, 4, 'Contract and CI', 'Bring Contract and CI together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'api-testing-postman'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '9ed4ac06-85ca-55b0-a187-8dabeea6b311', m.id, 1, 'Schema validation', 'ASSIGNMENT', 'Complete a hands-on task for Schema validation. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'api-testing-postman' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '02083c43-8b15-54b4-98e9-f57803c4ce51', m.id, 2, 'Mocks and API documentation', 'ARTICLE', 'Study the notes and examples for Mocks and API documentation, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'api-testing-postman' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '8f9486e6-ef1d-5e87-af41-8c61accd6942', m.id, 3, 'Running Newman in a pipeline', 'LIVE_SESSION', 'Join the guided session on Running Newman in a pipeline. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'api-testing-postman' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

-- playwright-automation: Playwright Automation Testing
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'f4a0272b-342a-583d-82d4-f7ae4e8f0407', c.id, 1, 'Playwright foundations', 'Build the foundations of Playwright foundations with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'playwright-automation'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '6c09ac38-a54a-5ee8-9f98-d698a5d229f3', m.id, 1, 'Installation and browsers', 'VIDEO', 'Watch the guided walkthrough for Installation and browsers. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'playwright-automation' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'c7382eea-3605-56dd-a3d9-8dd8981868ff', m.id, 2, 'Project structure and configuration', 'VIDEO', 'Watch the guided walkthrough for Project structure and configuration. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'playwright-automation' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '7585c8b9-4e24-5e6c-8616-96b195b5c91d', m.id, 3, 'First test with the runner', 'QUIZ', 'Check your understanding of First test with the runner with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'playwright-automation' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'ffad48f9-9e84-527f-a1c1-d798f708cf73', c.id, 2, 'Locators and assertions', 'Apply Locators and assertions to realistic examples from the Playwright Automation Testing course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'playwright-automation'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'b48b418b-b434-566a-85e7-91f6f9f1a6c0', m.id, 1, 'Locator strategies', 'VIDEO', 'Watch the guided walkthrough for Locator strategies. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'playwright-automation' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '4fe76126-8752-54a5-91be-8d1e200f7a6b', m.id, 2, 'Strict mode', 'QUIZ', 'Check your understanding of Strict mode with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'playwright-automation' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'c7203d13-eeda-5edf-88bb-21da46bbc519', m.id, 3, 'Web-first expectations', 'ASSIGNMENT', 'Complete a hands-on task for Web-first expectations. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'playwright-automation' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'eaa6f0c7-b257-5712-b91e-d37b59765b76', c.id, 3, 'Interactions and waits', 'Practise Interactions and waits with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'playwright-automation'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '68433d72-19e1-53c1-b9ce-5d828a619cd7', m.id, 1, 'Forms, keyboard and mouse', 'QUIZ', 'Check your understanding of Forms, keyboard and mouse with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'playwright-automation' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'e2e57535-b54f-5d21-a206-f826a09b85a9', m.id, 2, 'Dialogs, frames and popups', 'ASSIGNMENT', 'Complete a hands-on task for Dialogs, frames and popups. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'playwright-automation' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '0d6986e9-3d41-5f39-8bdc-090d77f87d03', m.id, 3, 'Auto-waiting and timing control', 'ARTICLE', 'Study the notes and examples for Auto-waiting and timing control, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'playwright-automation' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '6df5b8db-8de0-54b4-8b72-0c2f30719e53', c.id, 4, 'API and data testing', 'Bring API and data testing together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'playwright-automation'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '8a40c5dd-74a0-5139-b7c6-310658d8aee6', m.id, 1, 'Request context and API tests', 'ASSIGNMENT', 'Complete a hands-on task for Request context and API tests. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'playwright-automation' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'b65d68dd-9cb1-5976-b855-5ed4ba9d3eac', m.id, 2, 'Network interception and mocking', 'ARTICLE', 'Study the notes and examples for Network interception and mocking, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'playwright-automation' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '6802fa70-e65b-5624-9c6b-635c08e45f34', m.id, 3, 'API-backed test setup', 'VIDEO', 'Watch the guided walkthrough for API-backed test setup. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'playwright-automation' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '292c908f-a838-526a-b9fc-2fe75c6fdf32', c.id, 5, 'Framework and CI', 'Build the foundations of Framework and CI with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'playwright-automation'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '72e179ed-23c3-5f4d-9b0e-6e42e2c3dce9', m.id, 1, 'Page objects and fixtures', 'ARTICLE', 'Study the notes and examples for Page objects and fixtures, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'playwright-automation' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'cea8fbaa-ec81-5ca8-973f-6dc91f97c864', m.id, 2, 'Projects, workers and devices', 'VIDEO', 'Watch the guided walkthrough for Projects, workers and devices. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'playwright-automation' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '9187adce-fd70-54a0-a136-66b31eb5afa7', m.id, 3, 'Traces, reports and CI', 'LIVE_SESSION', 'Join the guided session on Traces, reports and CI. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'playwright-automation' AND m.position = 5
ON CONFLICT (module_id, position) DO NOTHING;

-- advanced-excel: Advanced Excel
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '47781b51-0e94-511d-b513-0e9400f00205', c.id, 1, 'Formulas and functions', 'Build the foundations of Formulas and functions with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'advanced-excel'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '4452412f-6a35-55ec-9a9c-279fb0440eba', m.id, 1, 'Logical and text formulas', 'VIDEO', 'Watch the guided walkthrough for Logical and text formulas. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-excel' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '29dbdd70-4e75-5546-b2de-06da0d87d4ee', m.id, 2, 'Lookup functions', 'VIDEO', 'Watch the guided walkthrough for Lookup functions. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-excel' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a5540f49-91bc-5bac-8010-6917abd6619d', m.id, 3, 'Dynamic arrays and spill behaviour', 'QUIZ', 'Check your understanding of Dynamic arrays and spill behaviour with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-excel' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '257570c8-5139-57c4-a181-fcfe6adb15b1', c.id, 2, 'Data preparation', 'Apply Data preparation to realistic examples from the Advanced Excel course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'advanced-excel'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '904cdf60-6428-536a-95fc-e542836008a2', m.id, 1, 'Cleaning and validating data', 'VIDEO', 'Watch the guided walkthrough for Cleaning and validating data. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-excel' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '2045b2c8-8dc4-5f5e-bc64-8c0b27bf862a', m.id, 2, 'Power Query basics', 'QUIZ', 'Check your understanding of Power Query basics with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-excel' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'b0597365-50e3-5a3b-b348-e04e5e2426a7', m.id, 3, 'Combining tables safely', 'ASSIGNMENT', 'Complete a hands-on task for Combining tables safely. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-excel' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'a910e95c-b21f-5c34-9474-d59e2a50d3ce', c.id, 3, 'Pivot tables and analysis', 'Practise Pivot tables and analysis with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'advanced-excel'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'f722a3ac-a3b1-59ff-a60c-fc64631932d2', m.id, 1, 'Creating pivot tables', 'QUIZ', 'Check your understanding of Creating pivot tables with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-excel' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'f1750fb6-0030-5907-8a0a-0c2b4cbb1147', m.id, 2, 'Calculated fields and measures', 'ASSIGNMENT', 'Complete a hands-on task for Calculated fields and measures. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-excel' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '09c2e431-e33e-5ca6-bab2-50387be7fe8d', m.id, 3, 'Slicers and timelines', 'ARTICLE', 'Study the notes and examples for Slicers and timelines, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-excel' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '1b182bd3-ff08-50e5-8370-7a2d7e844e57', c.id, 4, 'Dashboards and reporting', 'Bring Dashboards and reporting together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'advanced-excel'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '198838e6-091d-5a4e-87b9-64b60c7e66fe', m.id, 1, 'Choosing the right chart', 'ASSIGNMENT', 'Complete a hands-on task for Choosing the right chart. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-excel' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '5aeb9f03-4d24-5488-91dd-618c326a2c48', m.id, 2, 'Interactive dashboard layout', 'ARTICLE', 'Study the notes and examples for Interactive dashboard layout, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-excel' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'b99c35be-a897-5fe8-adf1-c00e246735e7', m.id, 3, 'Formatting and light automation', 'LIVE_SESSION', 'Join the guided session on Formatting and light automation. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'advanced-excel' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

-- tableau: Tableau Data Visualization
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '25f5f8d7-b15f-56fe-a602-5df09aa007c2', c.id, 1, 'Tableau foundations', 'Build the foundations of Tableau foundations with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'tableau'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '38cd28d3-0f96-53e6-ad00-430a992b3801', m.id, 1, 'Connecting to data sources', 'VIDEO', 'Watch the guided walkthrough for Connecting to data sources. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'tableau' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'e14d2da0-e031-5026-b0f4-7215dde118ed', m.id, 2, 'Dimensions and measures', 'VIDEO', 'Watch the guided walkthrough for Dimensions and measures. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'tableau' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'b09af6da-1d5b-5217-bee5-63bac1e3bf84', m.id, 3, 'Worksheets and visual encoding', 'QUIZ', 'Check your understanding of Worksheets and visual encoding with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'tableau' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '49f7d29f-e498-565d-894d-b6d2942500bc', c.id, 2, 'Visual analytics', 'Apply Visual analytics to realistic examples from the Tableau Data Visualization course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'tableau'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'ee099870-547e-5aba-b0f5-188200519231', m.id, 1, 'Charts and mark properties', 'VIDEO', 'Watch the guided walkthrough for Charts and mark properties. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'tableau' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'c5e2aca2-f75b-5780-9bc7-622147dc43f5', m.id, 2, 'Maps and hierarchies', 'QUIZ', 'Check your understanding of Maps and hierarchies with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'tableau' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '8afd60e8-fd03-59d6-84a8-45bd9988ad93', m.id, 3, 'Filters and parameters', 'ASSIGNMENT', 'Complete a hands-on task for Filters and parameters. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'tableau' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '5f4f76b4-710f-571d-98fe-27ea53b48dbf', c.id, 3, 'Dashboards and stories', 'Practise Dashboards and stories with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'tableau'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '9d87c068-ff75-5517-b2d0-8d7255906a81', m.id, 1, 'Dashboard layout', 'QUIZ', 'Check your understanding of Dashboard layout with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'tableau' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'f0629945-4dc9-598d-9dbc-df9cdc8dfa20', m.id, 2, 'Actions and drill-through', 'ASSIGNMENT', 'Complete a hands-on task for Actions and drill-through. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'tableau' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'f4332ce0-5315-5800-aedf-d976d5073ddb', m.id, 3, 'Data storytelling', 'ARTICLE', 'Study the notes and examples for Data storytelling, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'tableau' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'aa3e9cfe-1400-56d2-b819-60dd12e2682c', c.id, 4, 'Publishing and governance', 'Bring Publishing and governance together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'tableau'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '5f450896-44d1-5dd3-a3d7-6a3540512af8', m.id, 1, 'Extracts and scheduled refresh', 'ASSIGNMENT', 'Complete a hands-on task for Extracts and scheduled refresh. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'tableau' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '9432451f-5fb5-56bd-90ff-33b2a7200b70', m.id, 2, 'Permissions and certified data', 'ARTICLE', 'Study the notes and examples for Permissions and certified data, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'tableau' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'a0ab2ae7-0351-532d-a0ab-9ab37d36f326', m.id, 3, 'Performance and documentation', 'LIVE_SESSION', 'Join the guided session on Performance and documentation. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'tableau' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

-- graphic-designing: Graphic Designing
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '77187e9f-7002-5419-b53b-10078124dff3', c.id, 1, 'Design foundations', 'Build the foundations of Design foundations with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'graphic-designing'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'fac429dd-a978-5ab5-a107-230d33140b31', m.id, 1, 'Elements and principles of design', 'VIDEO', 'Watch the guided walkthrough for Elements and principles of design. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'graphic-designing' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '52f98dc0-81aa-50a8-ba8a-12328ee585d8', m.id, 2, 'Colour theory', 'VIDEO', 'Watch the guided walkthrough for Colour theory. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'graphic-designing' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '5c52d78d-79e0-5986-8592-54bc47768d27', m.id, 3, 'Typography and readability', 'QUIZ', 'Check your understanding of Typography and readability with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'graphic-designing' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'ccbaa597-acb5-545d-b8ad-a0d190baedbc', c.id, 2, 'Layout and composition', 'Apply Layout and composition to realistic examples from the Graphic Designing course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'graphic-designing'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '7a963bbc-72eb-524c-b942-82c8c3d33ec0', m.id, 1, 'Grids and alignment', 'VIDEO', 'Watch the guided walkthrough for Grids and alignment. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'graphic-designing' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd10c0ca1-f428-512c-a4fa-383c2f64e6ef', m.id, 2, 'Hierarchy and spacing', 'QUIZ', 'Check your understanding of Hierarchy and spacing with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'graphic-designing' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'e35fe4c1-7a18-56f5-8b64-e6c205913e9d', m.id, 3, 'Selecting and preparing images', 'ASSIGNMENT', 'Complete a hands-on task for Selecting and preparing images. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'graphic-designing' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '4813686b-9019-5cf4-9d8a-f360549f0e0c', c.id, 3, 'Branding and production', 'Practise Branding and production with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'graphic-designing'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '10c4bf94-4d0c-55c3-b6f1-7ab0361bbd5d', m.id, 1, 'Logos and visual identity', 'QUIZ', 'Check your understanding of Logos and visual identity with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'graphic-designing' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '4682125c-cf09-5e76-82a3-945ec6525062', m.id, 2, 'Print and digital specifications', 'ASSIGNMENT', 'Complete a hands-on task for Print and digital specifications. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'graphic-designing' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'c32acb9b-1627-5159-a595-6f234cd81a61', m.id, 3, 'Exporting final assets', 'ARTICLE', 'Study the notes and examples for Exporting final assets, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'graphic-designing' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '7fd06cf8-85a9-5925-bf81-49c9145ab530', c.id, 4, 'Portfolio project', 'Bring Portfolio project together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'graphic-designing'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '8170af3b-0dda-503c-8ea7-f2e43b0c43dd', m.id, 1, 'Brief and concept development', 'ASSIGNMENT', 'Complete a hands-on task for Brief and concept development. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'graphic-designing' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'bc9b5a03-be8d-5848-a682-0499d8acba50', m.id, 2, 'Iteration and feedback', 'ARTICLE', 'Study the notes and examples for Iteration and feedback, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'graphic-designing' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '788c525a-5062-59aa-a42f-de1d73db4930', m.id, 3, 'Presenting finished work', 'LIVE_SESSION', 'Join the guided session on Presenting finished work. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'graphic-designing' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

-- python-automation: Python for Automation
INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'b226e1cf-f0ed-53c9-bcb0-cbb613879f24', c.id, 1, 'Automation foundations', 'Build the foundations of Automation foundations with guided demonstrations and short practice tasks.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'python-automation'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd74ebb8a-43fa-5424-a188-012dfc33a37f', m.id, 1, 'Choosing repetitive tasks', 'VIDEO', 'Watch the guided walkthrough for Choosing repetitive tasks. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 480, TRUE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'python-automation' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'c19cf2aa-92a3-5c01-8d68-6c2c75c6d287', m.id, 2, 'Environment and script structure', 'VIDEO', 'Watch the guided walkthrough for Environment and script structure. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'python-automation' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '3e93f586-4899-5f92-85c5-040d826604c4', m.id, 3, 'Command-line arguments', 'QUIZ', 'Check your understanding of Command-line arguments with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'python-automation' AND m.position = 1
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '82914693-3e56-5337-a4cf-37a9d743e19a', c.id, 2, 'Files and reports', 'Apply Files and reports to realistic examples from the Python for Automation course.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'python-automation'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '496196b1-077b-5d6c-96f2-f4d77aaf3dad', m.id, 1, 'Reading CSV and Excel files', 'VIDEO', 'Watch the guided walkthrough for Reading CSV and Excel files. Follow each step in your own workspace and compare your result with the example at the end.', NULL, NULL, 600, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'python-automation' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'dad29ce4-c074-55ec-b40d-76e5e4195ae4', m.id, 2, 'Generating summary reports', 'QUIZ', 'Check your understanding of Generating summary reports with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'python-automation' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'f4b65acf-2f0d-5283-b83e-ad4c67a713a6', m.id, 3, 'Scheduling recurring jobs', 'ASSIGNMENT', 'Complete a hands-on task for Scheduling recurring jobs. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'python-automation' AND m.position = 2
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT 'e3002897-e793-583a-93df-1430c80b5fad', c.id, 3, 'Browser and API automation', 'Practise Browser and API automation with exercises, checks for understanding and troubleshooting.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'python-automation'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'd05c345e-d926-53e2-be14-c3dfeae51ee4', m.id, 1, 'HTTP clients and JSON', 'QUIZ', 'Check your understanding of HTTP clients and JSON with a short knowledge check covering concepts and practical scenarios.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'python-automation' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'e7408186-4bf2-5906-9035-56497ad79fcb', m.id, 2, 'Selenium browser basics', 'ASSIGNMENT', 'Complete a hands-on task for Selenium browser basics. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'python-automation' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT '5232653d-2750-584a-982f-d226e9c8e75f', m.id, 3, 'Playwright workflow basics', 'ARTICLE', 'Study the notes and examples for Playwright workflow basics, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'python-automation' AND m.position = 3
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.course_modules
    (id, course_id, position, title, description, created_at, updated_at, version)
SELECT '743b1656-566d-5182-84a2-756141597970', c.id, 4, 'Reliability and packaging', 'Bring Reliability and packaging together in a small project and review common mistakes.', '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.courses c
 WHERE c.slug = 'python-automation'
ON CONFLICT (course_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'bd256d2c-f6f0-59ee-8622-39fa24e5d34d', m.id, 1, 'Logging and error handling', 'ASSIGNMENT', 'Complete a hands-on task for Logging and error handling. Build a small example, record your choices and review the lesson checklist.', NULL, NULL, 720, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'python-automation' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'f9028be2-6681-5d43-b6b7-3d1386d1e841', m.id, 2, 'Testing automation scripts', 'ARTICLE', 'Study the notes and examples for Testing automation scripts, including definitions, decisions and common mistakes.', NULL, NULL, 480, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'python-automation' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

INSERT INTO public.lessons
    (id, module_id, position, title, type, content, video_url, resource_url,
     duration_in_seconds, free_preview, created_at, updated_at, version)
SELECT 'dcae11cd-f4b1-538f-b669-563dee47d0bc', m.id, 3, 'Packaging and deployment', 'LIVE_SESSION', 'Join the guided session on Packaging and deployment. Work through the instructor example and finish the follow-up exercise afterwards.', NULL, NULL, 1800, FALSE, '2026-11-28T00:00:00+00:00', '2026-11-28T00:00:00+00:00', 0
  FROM public.course_modules m
  JOIN public.courses c ON c.id = m.course_id
 WHERE c.slug = 'python-automation' AND m.position = 4
ON CONFLICT (module_id, position) DO NOTHING;

COMMIT;
