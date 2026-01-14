-- ======================
-- TẠO DATABASE
-- ======================
CREATE DATABASE WorklogManagement;
GO

USE WorklogManagement;
GO

-- ======================
-- 1. PHASE (tạo đầu tiên vì nhiều bảng tham chiếu)
-- ======================
CREATE TABLE PHASE (
    phase_id INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
    phase_name NVARCHAR(20) NOT NULL
);
GO

-- ======================
-- 2. ROLE (bảng role dùng cho account, project, worklog)
-- ======================
CREATE TABLE ROLE (
    role_id INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
    role_name VARCHAR(20) NOT NULL
);
GO

-- ======================
-- 3. ACCOUNT
-- ======================
CREATE TABLE ACCOUNT (
    account VARCHAR(50) PRIMARY KEY NOT NULL,
    password VARCHAR(50) NOT NULL,
    fullname NVARCHAR(50) NOT NULL,
    gender BIT NOT NULL, -- 1 = Male, 0 = Female
    phone NUMERIC(10) NOT NULL,
    email NVARCHAR(50) NOT NULL,
    role_id INT NOT NULL,
    is_deleted BIT DEFAULT 0,
    FOREIGN KEY (role_id) REFERENCES ROLE(role_id)
);
GO

-- ======================
-- 4. PROJECT
-- ======================
CREATE TABLE PROJECT (
    project_id INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
    project_name NVARCHAR(50) NOT NULL,
    start_date DATE,
    finish_date DATE,
    status VARCHAR(15) NOT NULL,
    phase_id INT,
    size CHAR(1),
    description NVARCHAR(100),
    FOREIGN KEY (phase_id) REFERENCES PHASE(phase_id)
);
GO

-- ======================
-- 5. PROJECT_ROLE
-- ======================
CREATE TABLE PROJECT_ROLE (
    project_id INT NOT NULL,
    account VARCHAR(50) NOT NULL,
    start_date DATE NOT NULL,
    role_id INT NOT NULL,
    is_removed BIT DEFAULT 0,
    removed_date DATE,
    PRIMARY KEY (project_id, account),
    FOREIGN KEY (project_id) REFERENCES PROJECT(project_id),
    FOREIGN KEY (account) REFERENCES ACCOUNT(account),
    FOREIGN KEY (role_id) REFERENCES ROLE(role_id)
);
GO

-- ======================
-- 6. PRODUCT
-- ======================
CREATE TABLE PRODUCT (
    product_id INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
    project_id INT NOT NULL,
    product_name NVARCHAR(50) NOT NULL,
    start_date DATE NOT NULL,
    finish_date DATE,
    status VARCHAR(15) NOT NULL,
    phase_id INT,
    created_account VARCHAR(50) NOT NULL,
    FOREIGN KEY (project_id) REFERENCES PROJECT(project_id),
    FOREIGN KEY (phase_id) REFERENCES PHASE(phase_id),
    FOREIGN KEY (created_account) REFERENCES ACCOUNT(account)
);
GO

-- ======================
-- 7. MEETING
-- ======================
CREATE TABLE MEETING (
    meeting_id INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
    project_id INT NOT NULL,
    meeting_name NVARCHAR(50) NOT NULL,
    start_datetime DATETIME NOT NULL,
    finish_datetime DATETIME,
    status VARCHAR(15) NOT NULL,
    created_account VARCHAR(50) NOT NULL,
    conductor VARCHAR(50) NOT NULL,
    meeting_minutes NVARCHAR(2000),
    secretary VARCHAR(50) NOT NULL,
    phase_id INT,
    FOREIGN KEY (project_id) REFERENCES PROJECT(project_id),
    FOREIGN KEY (created_account) REFERENCES ACCOUNT(account),
    FOREIGN KEY (conductor) REFERENCES ACCOUNT(account),
    FOREIGN KEY (secretary) REFERENCES ACCOUNT(account),
    FOREIGN KEY (phase_id) REFERENCES PHASE(phase_id)
);
GO

-- ======================
-- 8. MEETING_ATTENDEES
-- ======================
CREATE TABLE MEETING_ATTENDEES (
    meeting_id INT NOT NULL,
    account VARCHAR(50) NOT NULL,
    PRIMARY KEY (meeting_id, account),
    FOREIGN KEY (meeting_id) REFERENCES MEETING(meeting_id),
    FOREIGN KEY (account) REFERENCES ACCOUNT(account)
);
GO

-- ======================
-- 9. WORKLOG
-- ======================
CREATE TABLE WORKLOG (
    worklog_id INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
    project_id INT NOT NULL,
    account VARCHAR(50) NOT NULL,
    start_date DATE NOT NULL,
    finish_date DATE NOT NULL,
    role_id INT NOT NULL,
    product_id INT,
    meeting_id INT,
    work_type VARCHAR(6) NOT NULL,
    content NVARCHAR(100) NOT NULL,
    phase_id INT NOT NULL,
    work_hours DECIMAL(4,2) NOT NULL,
    feedback VARCHAR(4),
    pmfeedback_account VARCHAR(50),
    status VARCHAR(15) NOT NULL,
    FOREIGN KEY (project_id) REFERENCES PROJECT(project_id),
    FOREIGN KEY (account) REFERENCES ACCOUNT(account),
    FOREIGN KEY (role_id) REFERENCES ROLE(role_id),
    FOREIGN KEY (product_id) REFERENCES PRODUCT(product_id),
    FOREIGN KEY (meeting_id) REFERENCES MEETING(meeting_id),
    FOREIGN KEY (phase_id) REFERENCES PHASE(phase_id),
    FOREIGN KEY (pmfeedback_account) REFERENCES ACCOUNT(account)
);
GO

-- ======================
-- 10. HOLIDAY
-- ======================
CREATE TABLE HOLIDAY (
    holiday_id INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
    holiday_name NVARCHAR(50) NOT NULL,
    holiday_date DATE NOT NULL,
    recurring BIT NOT NULL
);
GO


SET IDENTITY_INSERT ROLE ON;
INSERT INTO ROLE (role_id, role_name) VALUES
(1, 'Admin'),
(2, 'PM'),
(3, 'TL'),
(4, 'Dev'),
(5, 'Tester'),
(6, 'BA'),
(7, 'PTL');
SET IDENTITY_INSERT ROLE OFF;
GO

-- ======================
-- 2. PHASE
-- ======================
SET IDENTITY_INSERT PHASE ON;
INSERT INTO PHASE (phase_id, phase_name) VALUES
(1, 'Design'),
(2, 'Code'),
(3, 'Test');
SET IDENTITY_INSERT PHASE OFF;
GO

-- ======================
-- 3. ACCOUNT
-- ======================
INSERT INTO ACCOUNT (account, password, fullname, gender, phone, email, role_id, is_deleted)
VALUES
('NTHuy', 'Abc123', N'Nguyễn Tấn Huy', 1, 0919909090, N'huy@gmail.com', 1, 0);
GO


-- ACCOUNT
INSERT INTO ACCOUNT (account, password, fullname, gender, phone, email, role_id)
VALUES 
('TL_Phu', '123', N'Nguyễn Tấn Phu', 1, 0919909010, N'phu@gmail.com', 3),
('pm_hoa', '123', N'Lê Thu Hoa', 0, 0988888888, N'hoa@gmail.com', 2),
('dev_quan', '123', N'Nguyễn Văn Quân', 1, 0911111111, N'quan@gmail.com', 4),
('tester_mai', '123', N'Võ Thị Mai', 0, 0977777777, N'mai@gmail.com', 5);

-- PROJECT
INSERT INTO PROJECT (project_name, start_date, finish_date, status, phase_id, size, description)
VALUES
(N'Hệ thống quản lý nhà trọ', '2025-01-05', '2025-06-05', 'Open', 2, 'A', N'Dự án lớn về quản lý nhà trọ'),
(N'Ứng dụng bán laptop', '2025-02-01', '2025-09-01', 'Closed', 3, 'B', N'Website thương mại điện tử');

-- PROJECT_ROLE
INSERT INTO PROJECT_ROLE (project_id, account, start_date, role_id, is_removed)
VALUES
(1, 'pm_hoa', '2025-01-05', 2, 0),
(1, 'dev_quan', '2025-01-06', 4, 0),
(1, 'tester_mai', '2025-01-07', 5, 0),
(2, 'pm_hoa', '2025-02-01', 2, 0),
(2, 'dev_quan', '2025-02-03', 4, 0);

SELECT role_name 
FROM ROLE

SELECT account, fullname, case when gender = 1 then 'Nam'
when gender = 0 then 'Nữ' else N'Không xác định' END AS gender, phone,email, role_id
FROM ACCOUNT


SELECT count(account) as N'Số lượng'
FROM ACCOUNT

SELECT fullname
FROM ACCOUNT	


SELECT  case when gender = 1 then 'Male'
when gender = 0 then 'Female' else N'Không xác định' END AS gender
FROM ACCOUNT
WHERE account = '[Nhap account]'


SELECT role_name
FROM ROLE
INNER JOIN  ACCOUNT ON  ACCOUNT.role_id = ROLE.role_id
WHERE account = '[Nhap account]'

SELECT phone
FROM ACCOUNT
WHERE account = '[Nhap account]'

SELECT email
FROM ACCOUNT
WHERE account = 'NTHuy'

SELECT account, fullname, case when gender = 1 then 'Nam'
when gender = 0 then 'Nữ' else N'Không xác định' END AS gender, phone,email, Account.role_id
FROM ACCOUNT
INNER JOIN  ROLE ON  ACCOUNT.role_id = ROLE.role_id
ORDER BY account

SELECT password
FROM ACCOUNT
WHERE account = '[Nhap account]'


---tim kiếm--
SELECT account, fullname, case when gender = 1 then 'Nam'
when gender = 0 then 'Nữ' else N'Không xác định' END AS gender, phone,email, Account.role_id
FROM ACCOUNT
INNER JOIN  ROLE ON  ACCOUNT.role_id = ROLE.role_id
Where LOWER(account) like '%[Nhap account]%' and is_deleted= 0
ORDER BY account


SELECT account, fullname, case when gender = 1 then 'Nam'
when gender = 0 then 'Nữ' else N'Không xác định' END AS gender, phone,email, Account.role_id
FROM ACCOUNT
INNER JOIN  ROLE ON  ACCOUNT.role_id = ROLE.role_id
Where fullname = '[Nhap account]'
ORDER BY account


SELECT account, fullname, case when gender = 1 then 'Nam'
when gender = 0 then 'Nữ' else N'Không xác định' END AS gender, phone,email, role.role_name
FROM ACCOUNT
INNER JOIN  ROLE ON  ACCOUNT.role_id = ROLE.role_id
Where LOWER(fullname) like '%[Nhap fullname]%' and is_deleted = 0
ORDER BY account


SELECT account, fullname, case when gender = 1 then 'Nam'
when gender = 0 then 'Nữ' else N'Không xác định' END AS gender, phone,email, role.role_name
FROM ACCOUNT
INNER JOIN  ROLE ON  ACCOUNT.role_id = ROLE.role_id
Where phone like '%[Nhap phone]%' and is_deleted = 0
ORDER BY account


---full fields---
SELECT account, fullname, case when gender = 1 then 'Nam'
when gender = 0 then 'Nữ' else N'Không xác định' END AS gender, phone,email, role.role_name
FROM ACCOUNT
INNER JOIN  ROLE ON  ACCOUNT.role_id = ROLE.role_id
Where phone like '%[Nhap phone]%' and LOWER(account) like '%[Nhap account]%' and LOWER(fullname) like '%[Nhap fullname]%' and role_name = '[Nhap role_name]'
ORDER BY account

SELECT account, fullname, case when gender = 1 then 'Nam'
when gender = 0 then 'Nữ' else N'Không xác định' END AS gender, phone,email, role.role_name
FROM ACCOUNT
INNER JOIN  ROLE ON  ACCOUNT.role_id = ROLE.role_id
Where phone like '%9%' and LOWER(account) like '%nthuy%' and LOWER(fullname) like '%huy%' and role_name = 'Admin' and is_deleted = 0
ORDER BY account

--xóa ---
UPDATE ACCOUNT
SET is_deleted = 1
WHERE account = '[Nhap account]'


SELECT account, fullname, case when gender = 1 then 'Nam'
when gender = 0 then 'Nữ' else N'Không xác định' END AS gender, phone,email, role.role_name, is_deleted
FROM ACCOUNT
INNER JOIN  ROLE ON  ACCOUNT.role_id = ROLE.role_id
ORDER BY account



SELECT * 
FROM ACCOUNT
WHERE account is null



SELECT * 
FROM ACCOUNT
WHERE fullname is null

SELECT * 
FROM ACCOUNT
WHERE phone is null

SELECT * 
FROM ACCOUNT
WHERE email is null

SELECT * 
FROM ACCOUNT
WHERE account  like ''

SELECT *
FROM ACCOUNT
WHERE account like '%[Nhap account khong hop le]%'

SELECT *
FROM ACCOUNT
WHERE password like '%[Nhap password khong hop le]%'

SELECT *
FROM ACCOUNT
WHERE email like '%[Nhap email khong hop le]%'


SELECT *
FROM ACCOUNT
WHERE account = '[Nhap account chon sua]'

----Project mainternance--
INSERT INTO ACCOUNT (account, password, fullname, gender, phone, email, role_id)
VALUES
('pm_tuan', '123', N'Nguyễn Văn Tuấn', 1, 0909001001, N'tuan_pm@gmail.com', 2),
('pm_linh', '123', N'Trần Thị Linh', 0, 0909001002, N'linh_pm@gmail.com', 2),
('pm_nam',  '123', N'Lê Đức Nam',   1, 0909001003, N'nam_pm@gmail.com',  2);

-- Gán 3 PM này vào các dự án
INSERT INTO PROJECT_ROLE (project_id, account, start_date, role_id, is_removed)
VALUES
(1, 'pm_tuan', '2025-01-05', 2, 0),
(2, 'pm_linh', '2025-02-01', 2, 0),
(1, 'pm_nam',  '2025-03-01', 2, 0);

SELECT project.project_id, project_name, project.start_date, finish_date, Account.account, status, size
FROM PROJECT
inner join PROJECT_ROLE on PROJECT_ROLE.project_id = PROJECT.project_id
inner join ACCOUNT on ACCOUNT.account = PROJECT_ROLE.account
where PROJECT_ROLE.role_id = 2
order by project.project_id 

SELECT status
FROM PROJECT

SELECT description
FROM PROJECT
WHERE project_id = '[Project id da chon]'


SELECT MAX(project_id) + 1
FROM PROJECT

SELECT distinct(size)
FROM PROJECT

SELECT account
FROM ACCOUNT
INNER JOIN role on role.role_id = ACCOUNT.role_id
WHERE ACCOUNT.role_id <> 1

SELECT project_name
FROM PROJECT
WHERE project_id = '[Nhap project_id da chon]'


SELECT start_date
FROM PROJECT
WHERE project_id = '[Nhap project_id da chon]'

SELECT status
FROM PROJECT
WHERE project_id = '[Nhap project_id da chon]'

SELECT description
FROM PROJECT
WHERE project_id = '[Nhap project_id da chon]'



SELECT account
FROM PROJECT_ROLE
WHERE role_id = 2 and project_id = '1'


-- tim kiem project
SELECT 
    p.project_id AS ID,
    p.project_name AS [Project Name],
    p.start_date AS [Start Date],
    p.finish_date AS [Finish Date],
    STRING_AGG(a.account, ' - ') AS [PM],   
    p.status AS [Status],
    p.size AS [Size]
FROM PROJECT p
INNER JOIN PROJECT_ROLE pr ON pr.project_id = p.project_id
INNER JOIN ACCOUNT a ON a.account = pr.account
WHERE pr.role_id = 2 and CAST(p.project_id AS VARCHAR) LIKE '%[Nhap project id cua du an hien tai]%'
GROUP BY p.project_id, p.project_name, p.start_date, p.finish_date, p.status, p.size
ORDER BY p.project_id


SELECT 
    p.project_id AS ID,
    p.project_name AS [Project Name],
    p.start_date AS [Start Date],
    p.finish_date AS [Finish Date],
    STRING_AGG(a.account, ' - ') AS [PM],   
    p.status AS [Status],
    p.size AS [Size]
FROM PROJECT p
INNER JOIN PROJECT_ROLE pr ON pr.project_id = p.project_id
INNER JOIN ACCOUNT a ON a.account = pr.account
WHERE pr.role_id = 2 and p.project_name LIKE '%[Nhap project name cua du an hien tai]%'
GROUP BY p.project_id, p.project_name, p.start_date, p.finish_date, p.status, p.size
ORDER BY p.project_id

---theo startdate
SELECT 
    p.project_id AS ID,
    p.project_name AS [Project Name],
    p.start_date AS [Start Date],
    p.finish_date AS [Finish Date],
    STRING_AGG(a.account, ' - ') AS [PM],   
    p.status AS [Status],
    p.size AS [Size]
FROM PROJECT p
INNER JOIN PROJECT_ROLE pr ON pr.project_id = p.project_id
INNER JOIN ACCOUNT a ON a.account = pr.account
WHERE pr.role_id = 2 and p.start_date between '[Nhap startdate]'and '[Nhap startdate]'
GROUP BY p.project_id, p.project_name, p.start_date, p.finish_date, p.status, p.size
ORDER BY p.project_id



--theo status
SELECT 
    p.project_id AS ID,
    p.project_name AS [Project Name],
    p.start_date AS [Start Date],
    p.finish_date AS [Finish Date],
    STRING_AGG(a.account, ' - ') AS [PM],   
    p.status AS [Status],
    p.size AS [Size]
FROM PROJECT p
INNER JOIN PROJECT_ROLE pr ON pr.project_id = p.project_id
INNER JOIN ACCOUNT a ON a.account = pr.account
WHERE pr.role_id = 2 and CAST(p.project_id AS VARCHAR) LIKE '%[Nhap project id cua du an hien tai]%' and p.project_name LIKE '%[Nhap project name cua du an hien tai]%' and p.start_date between '[Nhap startdate]'and '[Nhap startdate]' and status = '[Status da chon]' 
GROUP BY p.project_id, p.project_name, p.start_date, p.finish_date, p.status, p.size
ORDER BY p.project_id


SELECT 
    p.project_id AS ID,
    p.project_name AS [Project Name],
    p.start_date AS [Start Date],
    p.finish_date AS [Finish Date],
    STRING_AGG(a.account, ' - ') AS [PM],   
    p.status AS [Status],
    p.size AS [Size]
FROM PROJECT p
INNER JOIN PROJECT_ROLE pr ON pr.project_id = p.project_id
INNER JOIN ACCOUNT a ON a.account = pr.account
WHERE pr.role_id = 2 and p.project_id = '[Nhap project_id]'
GROUP BY p.project_id, p.project_name, p.start_date, p.finish_date, p.status, p.size


SELECT 
    p.project_id AS ID,
    p.project_name AS [Project Name],
    p.start_date AS [Start Date],
    p.finish_date AS [Finish Date],
    STRING_AGG(a.account, ' - ') AS [PM],   
    p.status AS [Status],
    p.size AS [Size]
FROM PROJECT p
INNER JOIN PROJECT_ROLE pr ON pr.project_id = p.project_id
INNER JOIN ACCOUNT a ON a.account = pr.account
WHERE pr.role_id = 2 and p.finish_date is null and status = 'Closed'
GROUP BY p.project_id, p.project_name, p.start_date, p.finish_date, p.status, p.size


SELECT 
    p.project_id AS ID,
    p.project_name AS [Project Name],
    p.start_date AS [Start Date],
    p.finish_date AS [Finish Date],
    STRING_AGG(a.account, ' - ') AS [PM],   
    p.status AS [Status],
    p.size AS [Size]
FROM PROJECT p
INNER JOIN PROJECT_ROLE pr ON pr.project_id = p.project_id
INNER JOIN ACCOUNT a ON a.account = pr.account
WHERE pr.role_id = 2 and p.start_date > p.finish_date
GROUP BY p.project_id, p.project_name, p.start_date, p.finish_date, p.status, p.size


--My project

SELECT 
    pr.project_id, 
    p.project_name, 
    p.start_date, 
    p.finish_date, 
    p.status,  
    STRING_AGG(a.account, ' - ') AS [PM],
    p.size
FROM PROJECT_ROLE pr
INNER JOIN PROJECT p ON p.project_id = pr.project_id 
INNER JOIN ACCOUNT a ON a.account = pr.account
WHERE pr.is_removed = 0 and a.account = 'dev_quan'
GROUP BY 
    pr.project_id, 
    p.project_name, 
    p.start_date, 
    p.finish_date, 
    p.status, 
    p.size
ORDER BY pr.project_id


--holiday
INSERT INTO HOLIDAY (holiday_name, holiday_date, recurring)
VALUES 
    (N'Tết Nguyên Đán', '2026-02-17', 1),      -- recurring = 1 → checked
    (N'Giỗ Tổ Hùng Vương', '2026-04-18', 1),   -- recurring = 1 → checked
    (N'Quốc Khánh', '2026-09-02', 1),          -- recurring = 1 → checked
    (N'Lễ Hội Mùa Xuân', '2025-12-25', 0),     -- recurring = 0 → unchecked
    (N'Lễ Hết Học Kỳ', '2025-09-15', 0),       -- recurring = 0 → unchecked
    (N'Lễ Đón Năm Mới', '2025-01-01', 1);      -- recurring = 1 → checked

SELECT 
    holiday_name AS [Holiday Name],
    holiday_date AS [Holiday Date],
    CASE 
        WHEN holiday_date > GETDATE() THEN 'Enable' 
        ELSE 'Disable' 
    END AS [Checkbox Status],
    CASE 
        WHEN recurring = 1 THEN 'Checked'
        ELSE 'Unchecked'
    END AS [Recurring Status]
FROM HOLIDAY
ORDER BY holiday_date DESC


SELECT holiday_name
FROM HOLIDAY
WHERE holiday_name = '[Nhap holiday name da chon]'

SELECT CASE 
        WHEN recurring = 1 THEN 'Checked'
        ELSE 'Unchecked'
    END AS [Recurring Status]
FROM HOLIDAY
WHERE holiday_name = '[Nhap holiday name da chon]'


--tim kiem
SELECT 
    holiday_name AS [Holiday Name],
    holiday_date AS [Holiday Date],
    CASE 
        WHEN holiday_date > GETDATE() THEN 'Enable' 
        ELSE 'Disable' 
    END AS [Checkbox Status],
    CASE 
        WHEN recurring = 1 THEN 'Checked'
        ELSE 'Unchecked'
    END AS [Recurring Status]
FROM HOLIDAY
WHERE holiday_name like N'%[Nhap holiday name]%'
ORDER BY holiday_date DESC

SELECT 
    holiday_name AS [Holiday Name],
    holiday_date AS [Holiday Date],
    CASE 
        WHEN holiday_date > GETDATE() THEN 'Enable' 
        ELSE 'Disable' 
    END AS [Checkbox Status],
    CASE 
        WHEN recurring = 1 THEN 'Checked'
        ELSE 'Unchecked'
    END AS [Recurring Status]
FROM HOLIDAY
WHERE holiday_date like '%Nhap year%'
ORDER BY holiday_date DESC

SELECT 
    holiday_name AS [Holiday Name],
    holiday_date AS [Holiday Date],
    CASE 
        WHEN holiday_date > GETDATE() THEN 'Enable' 
        ELSE 'Disable' 
    END AS [Checkbox Status],
    CASE 
        WHEN recurring = 1 THEN 'Checked'
        ELSE 'Unchecked'
    END AS [Recurring Status]
FROM HOLIDAY
WHERE holiday_name like N'%[Nhap holiday name]%' and holiday_date like '%Nhap year%' and recurring = 1
ORDER BY holiday_date DESC

--tạo
SELECT 
    holiday_name AS [Holiday Name],
    holiday_date AS [Holiday Date],
    CASE 
        WHEN holiday_date > GETDATE() THEN 'Enable' 
        ELSE 'Disable' 
    END AS [Checkbox Status],
    CASE 
        WHEN recurring = 1 THEN 'Checked'
        ELSE 'Unchecked'
    END AS [Recurring Status]
FROM HOLIDAY
WHERE holiday_name is null
ORDER BY holiday_date DESC


SELECT 
    holiday_name AS [Holiday Name],
    holiday_date AS [Holiday Date],
    CASE 
        WHEN holiday_date > GETDATE() THEN 'Enable' 
        ELSE 'Disable' 
    END AS [Checkbox Status],
    CASE 
        WHEN recurring = 1 THEN 'Checked'
        ELSE 'Unchecked'
    END AS [Recurring Status]
FROM HOLIDAY
WHERE holiday_date < GETDATE()
ORDER BY holiday_date DESC


--sửa
SELECT 
    holiday_name AS [Holiday Name],
    holiday_date AS [Holiday Date],
    CASE 
        WHEN holiday_date > GETDATE() THEN 'Enable' 
        ELSE 'Disable' 
    END AS [Checkbox Status],
    CASE 
        WHEN recurring = 1 THEN 'Checked'
        ELSE 'Unchecked'
    END AS [Recurring Status]
FROM HOLIDAY
WHERE holiday_date < GETDATE()
ORDER BY holiday_date DESC

--- view project detail PM


SELECT status
FROM PROJECT
WHERE project_id = 'Nhap project id'

SELECT 
    STRING_AGG(a.account, ' - ') AS [PM]
FROM PROJECT_ROLE pr
INNER JOIN PROJECT p ON p.project_id = pr.project_id 
INNER JOIN ACCOUNT a ON a.account = pr.account
WHERE pr.is_removed = 0 and pr.role_id = 2 and pr.project_id = 'Nhap project id'


SELECT phase_name
FROM PHASE
INNER JOIN PROJECT ON  PROJECT.phase_id = PHASE.phase_id 


SELECT distinct phasename
FROM PROJECT


SELECT role_name
FROM ROLE
WHERE role_name <> 'Admin'

SELECT 
    CASE 
        WHEN pr.role_id <> 2 THEN 'Enable'  
        ELSE 'Disable'                       
    END AS [Checkbox],
    
    pr.account AS [Account],             
    a.fullname AS [Full Name],           
    r.role_name AS [Role],               
    
    CASE 
        WHEN a.gender = 1 THEN 'Male' 
        ELSE 'Female' 
    END AS [Gender],                    
    
    a.phone AS [Phone],                     
    a.email AS [Email],                     
    pr.start_date AS [Start Date]           

FROM PROJECT_ROLE pr
INNER JOIN ACCOUNT a ON a.account = pr.account
INNER JOIN ROLE r ON r.role_id = pr.role_id
WHERE pr.is_removed = 0 and project_id = 'Nhap project id'         
ORDER BY pr.account         


SELECT role_name
FROM PROJECT_ROLE
INNER JOIN ROLE ON ROLE.role_id = PROJECT_ROLE.role_id
WHERE account = 'dev_quan' and project_id = 'Nhap project_id'


SELECT role_name
FROM ROLE
WHERE role_id > 2

SELECT account
FROM ACCOUNT
WHERE role_id >1

SELECT role_name
FROM ROLE
INNER JOIN ACCOUNT A ON A.role_id = ROLE.role_id
WHERE A.account = 'Nhap account'


SELECT Project.project_id, project_name, project.start_date, finish_date, status, size, STRING_AGG(account.account, ' - ') as [PM], phase_name
FROM PROJECT
INNER JOIN PHASE ON PHASE.phase_id = PROJECT.phase_id
INNER JOIN PROJECT_ROLE ON PROJECT_ROLE.project_id= PROJECT.project_id
INNER JOIN ACCOUNT ON ACCOUNT.account = PROJECT_ROLE.account
WHERE PROJECT_ROLE.project_id = 'Nhap project id' and PHASE.phase_name = 'Nhap phase name' and PROJECT_ROLE.role_id = 2
GROUP BY Project.project_id, project_name, project.start_date, finish_date, status, size,  phase_name


SELECT Project.project_id, project_name, project.start_date, finish_date, status, size, STRING_AGG(account.account, ' - ') as [PM], phase_name
FROM PROJECT
INNER JOIN PHASE ON PHASE.phase_id = PROJECT.phase_id
INNER JOIN PROJECT_ROLE ON PROJECT_ROLE.project_id= PROJECT.project_id
INNER JOIN ACCOUNT ON ACCOUNT.account = PROJECT_ROLE.account
WHERE PROJECT_ROLE.project_id = 'Nhap project id' and PHASE.phase_name = 'Nhap phase name' and PROJECT_ROLE.role_id = 2 and PROJECT.start_date is null
GROUP BY Project.project_id, project_name, project.start_date, finish_date, status, size,  phase_name


SELECT Project.project_id, project_name, project.start_date, finish_date, status, size, STRING_AGG(account.account, ' - ') as [PM], phase_name
FROM PROJECT
INNER JOIN PHASE ON PHASE.phase_id = PROJECT.phase_id
INNER JOIN PROJECT_ROLE ON PROJECT_ROLE.project_id= PROJECT.project_id
INNER JOIN ACCOUNT ON ACCOUNT.account = PROJECT_ROLE.account
WHERE PROJECT_ROLE.project_id = 'Nhap project id' and PHASE.phase_name = 'Nhap phase name' and PROJECT_ROLE.role_id = 2 and PROJECT.finish_date is null and status = 'Closed'
GROUP BY Project.project_id, project_name, project.start_date, finish_date, status, size,  phase_name

SELECT Project.project_id, project_name, project.start_date, finish_date, status, size, STRING_AGG(account.account, ' - ') as [PM], phase_name
FROM PROJECT
INNER JOIN PHASE ON PHASE.phase_id = PROJECT.phase_id
INNER JOIN PROJECT_ROLE ON PROJECT_ROLE.project_id= PROJECT.project_id
INNER JOIN ACCOUNT ON ACCOUNT.account = PROJECT_ROLE.account
WHERE PROJECT_ROLE.project_id = 'Nhap project id' and PHASE.phase_name = 'Nhap phase name' and PROJECT_ROLE.role_id = 2 and PROJECT.start_date > PROJECT.finish_date
GROUP BY Project.project_id, project_name, project.start_date, finish_date, status, size,  phase_name


SELECT 
    CASE 
        WHEN pr.role_id <> 2 THEN 'Enable'  
        ELSE 'Disable'                       
    END AS [Checkbox],
    pr.account AS [Account],             
    a.fullname AS [Full Name],           
    r.role_name AS [Role],               
    CASE 
        WHEN a.gender = 1 THEN 'Male' 
        ELSE 'Female' 
    END AS [Gender],                    
    a.phone AS [Phone],                     
    a.email AS [Email],                     
    pr.start_date AS [Start Date]           
FROM PROJECT_ROLE pr
INNER JOIN ACCOUNT a ON a.account = pr.account
INNER JOIN ROLE r ON r.role_id = pr.role_id
WHERE pr.is_removed = 0 and project_id = 'Nhap project id' and pr.account like '%Nhap account%'        
ORDER BY pr.account    

SELECT 
    CASE 
        WHEN pr.role_id <> 2 THEN 'Enable'  
        ELSE 'Disable'                       
    END AS [Checkbox],
    pr.account AS [Account],             
    a.fullname AS [Full Name],           
    r.role_name AS [Role],               
    CASE 
        WHEN a.gender = 1 THEN 'Male' 
        ELSE 'Female' 
    END AS [Gender],                    
    a.phone AS [Phone],                     
    a.email AS [Email],                     
    pr.start_date AS [Start Date]           
FROM PROJECT_ROLE pr
INNER JOIN ACCOUNT a ON a.account = pr.account
INNER JOIN ROLE r ON r.role_id = pr.role_id
WHERE pr.is_removed = 0 and project_id = 'Nhap project id' and a.fullname like N'%Nhap fullname%'    
ORDER BY pr.account    


SELECT 
    CASE 
        WHEN pr.role_id <> 2 THEN 'Enable'  
        ELSE 'Disable'                       
    END AS [Checkbox],
    pr.account AS [Account],             
    a.fullname AS [Full Name],           
    r.role_name AS [Role],               
    CASE 
        WHEN a.gender = 1 THEN 'Male' 
        ELSE 'Female' 
    END AS [Gender],                    
    a.phone AS [Phone],                     
    a.email AS [Email],                     
    pr.start_date AS [Start Date]           
FROM PROJECT_ROLE pr
INNER JOIN ACCOUNT a ON a.account = pr.account
INNER JOIN ROLE r ON r.role_id = pr.role_id
WHERE pr.is_removed = 0 and project_id = 'Nhap project id' and role_name = 'Nhap rolename da chon'  
ORDER BY pr.account    

SELECT 
    CASE 
        WHEN pr.role_id <> 2 THEN 'Enable'  
        ELSE 'Disable'                       
    END AS [Checkbox],
    pr.account AS [Account],             
    a.fullname AS [Full Name],           
    r.role_name AS [Role],               
    CASE 
        WHEN a.gender = 1 THEN 'Male' 
        ELSE 'Female' 
    END AS [Gender],                    
    a.phone AS [Phone],                     
    a.email AS [Email],                     
    pr.start_date AS [Start Date]           
FROM PROJECT_ROLE pr
INNER JOIN ACCOUNT a ON a.account = pr.account
INNER JOIN ROLE r ON r.role_id = pr.role_id
WHERE pr.is_removed = 0 and project_id = 'Nhap project id' 
ORDER BY pr.account  


UPDATE PROJECT_ROLE
SET is_removed = 1
WHERE account = 'Nhap account muon xoa'


--edit role for member
UPDATE PROJECT_ROLE
SET role_id = 3
WHERE account = 'dev_quan'

SELECT *
FROM PROJECT_ROLE

SELECT 
    pr.account AS [Account],             
    r.role_name AS [Role]                   
FROM PROJECT_ROLE pr
INNER JOIN ROLE r ON r.role_id = pr.role_id
WHERE pr.is_removed = 0 and project_id = 1 and account like '%dev_quan%'
ORDER BY pr.account  

--assign member
SELECT 
    CASE 
        WHEN pr.role_id <> 2 THEN 'Enable'  
        ELSE 'Disable'                       
    END AS [Checkbox],
    pr.account AS [Account],             
    a.fullname AS [Full Name],           
    r.role_name AS [Role],               
    CASE 
        WHEN a.gender = 1 THEN 'Male' 
        ELSE 'Female' 
    END AS [Gender],                    
    a.phone AS [Phone],                     
    a.email AS [Email],                     
    pr.start_date AS [Start Date]           
FROM PROJECT_ROLE pr
INNER JOIN ACCOUNT a ON a.account = pr.account
INNER JOIN ROLE r ON r.role_id = pr.role_id
WHERE pr.is_removed = 0 and project_id = 'Nhap project id' and pr.account = 'Nhap account'
ORDER BY pr.account  

SELECT 
    CASE 
        WHEN pr.role_id <> 2 THEN 'Enable'  
        ELSE 'Disable'                       
    END AS [Checkbox],
    pr.account AS [Account],             
    a.fullname AS [Full Name],           
    r.role_name AS [Role],               
    CASE 
        WHEN a.gender = 1 THEN 'Male' 
        ELSE 'Female' 
    END AS [Gender],                    
    a.phone AS [Phone],                     
    a.email AS [Email],                     
    pr.start_date AS [Start Date]           
FROM PROJECT_ROLE pr
INNER JOIN ACCOUNT a ON a.account = pr.account
INNER JOIN ROLE r ON r.role_id = pr.role_id
WHERE pr.is_removed = 0 and project_id = 'Nhap project id' and pr.account is null
ORDER BY pr.account  


SELECT 
    CASE 
        WHEN pr.role_id <> 2 THEN 'Enable'  
        ELSE 'Disable'                       
    END AS [Checkbox],
    pr.account AS [Account],             
    a.fullname AS [Full Name],           
    r.role_name AS [Role],               
    CASE 
        WHEN a.gender = 1 THEN 'Male' 
        ELSE 'Female' 
    END AS [Gender],                    
    a.phone AS [Phone],                     
    a.email AS [Email],                     
    pr.start_date AS [Start Date]           
FROM PROJECT_ROLE pr
INNER JOIN ACCOUNT a ON a.account = pr.account
INNER JOIN ROLE r ON r.role_id = pr.role_id
WHERE pr.is_removed = 0 and project_id = 'Nhap project id' and role_name is null
ORDER BY pr.account  

SELECT 
    CASE 
        WHEN pr.role_id <> 2 THEN 'Enable'  
        ELSE 'Disable'                       
    END AS [Checkbox],
    pr.account AS [Account],             
    a.fullname AS [Full Name],           
    r.role_name AS [Role],               
    CASE 
        WHEN a.gender = 1 THEN 'Male' 
        ELSE 'Female' 
    END AS [Gender],                    
    a.phone AS [Phone],                     
    a.email AS [Email],                     
    pr.start_date AS [Start Date]           
FROM PROJECT_ROLE pr
INNER JOIN ACCOUNT a ON a.account = pr.account
INNER JOIN ROLE r ON r.role_id = pr.role_id
WHERE pr.is_removed = 0 and project_id = 'Nhap project id' and start_date is null
ORDER BY pr.account  


SELECT 
    CASE 
        WHEN pr.role_id <> 2 THEN 'Enable'  
        ELSE 'Disable'                       
    END AS [Checkbox],
    pr.account AS [Account],             
    a.fullname AS [Full Name],           
    r.role_name AS [Role],               
    CASE 
        WHEN a.gender = 1 THEN 'Male' 
        ELSE 'Female' 
    END AS [Gender],                    
    a.phone AS [Phone],                     
    a.email AS [Email],                     
    pr.start_date AS [Start Date]           
FROM PROJECT_ROLE pr
INNER JOIN ACCOUNT a ON a.account = pr.account
INNER JOIN ROLE r ON r.role_id = pr.role_id
WHERE pr.is_removed = 0 and project_id = 'Nhap project id' and pr.account = 'Nhap account'
ORDER BY pr.account  


---Manage meetings
SET IDENTITY_INSERT MEETING ON;
INSERT INTO MEETING 
(meeting_id, project_id, meeting_name, start_datetime, finish_datetime, status, created_account, conductor, meeting_minutes, secretary, phase_id)
VALUES
(1, 1, N'Họp khởi động dự án', '2025-01-10 09:00:00', '2025-01-10 10:30:00', 'Done', 'pm_hoa', 'pm_hoa', N'Bàn về kế hoạch khởi động và phân công nhiệm vụ.', 'TL_Phu', 1),

(2, 1, N'Họp review giai đoạn thiết kế', '2025-02-05 14:00:00', '2025-02-05 15:30:00', 'Done', 'TL_Phu', 'pm_hoa', N'Xem xét thiết kế giao diện và database.', 'tester_mai', 1),

(3, 1, N'Họp tiến độ lập trình', '2025-03-10 09:30:00', '2025-03-10 11:00:00', 'Done', 'dev_quan', 'TL_Phu', N'Theo dõi tiến độ và xử lý các lỗi gặp phải trong code.', 'pm_hoa', 2),

(4, 2, N'Họp triển khai kiểm thử', '2025-07-01 13:00:00', '2025-07-01 14:30:00', 'Done', 'pm_linh', 'tester_mai', N'Phân công test case và báo cáo lỗi phát hiện.', 'dev_quan', 3),

(5, 2, N'Họp tổng kết dự án bán laptop', '2025-09-05 15:00:00', '2025-09-05 16:30:00', 'Done', 'pm_linh', 'pm_linh', N'Đánh giá hiệu quả dự án và rút kinh nghiệm.', 'TL_Phu', 3);
SET IDENTITY_INSERT MEETING OFF;
GO

INSERT INTO MEETING_ATTENDEES (meeting_id, account)
VALUES
-- Cuộc họp 1
(1, 'pm_hoa'),
(1, 'TL_Phu'),
(1, 'dev_quan'),
(1, 'tester_mai'),

-- Cuộc họp 2
(2, 'pm_hoa'),
(2, 'TL_Phu'),
(2, 'tester_mai'),

-- Cuộc họp 3
(3, 'dev_quan'),
(3, 'TL_Phu'),
(3, 'pm_hoa'),

-- Cuộc họp 4
(4, 'pm_linh'),
(4, 'tester_mai'),
(4, 'dev_quan'),

-- Cuộc họp 5
(5, 'pm_linh'),
(5, 'TL_Phu'),
(5, 'dev_quan'),
(5, 'tester_mai');
GO

UPDATE MEETING
SET status = CASE meeting_id
    WHEN 1 THEN 'Closed'       -- họp khởi động xong => Closed
    WHEN 2 THEN 'Closed'       -- họp review thiết kế => Closed
    WHEN 3 THEN 'Open'         -- họp tiến độ đang diễn ra => Open
    WHEN 4 THEN 'Closed'       -- họp kiểm thử => Closed
    WHEN 5 THEN 'Canceled'     -- họp tổng kết bị hủy => Canceled
END;


SELECT distinct (status)
FROM MEETING


SELECT 
	status
FROM MEETING
WHERE project_id = 'Nhap project_id' and meeting_id = 'Nhap meeting id'

SELECT MAX(meeting_id) + 1
FROM MEETING


SELECT account
FROM PROJECT_ROLE
WHERE account = 'Nhap account hien tai' and project_id = 'Nhap project id'

SELECT account
FROM PROJECT_ROLE
WHERE is_removed = 0 and project_id = 'Nhap project id'

SELECT phase_name
FROM PHASE

SELECT	conductor
FROM MEETING
WHERE project_id = 'Nhap project_id' and meeting_id = 'Nhap meeting id'

SELECT meeting_name
FROM MEETING
WHERE project_id = 'Nhap project_id' and meeting_id = 'Nhap meeting id'


SELECT 
    CONVERT(time, start_datetime) AS [Time]
FROM MEETING;


SELECT 
	phase_name
FROM MEETING
INNER JOIN PHASE ON PHASE.phase_id = MEETING.phase_id
WHERE project_id = 'Nhap project_id' and meeting_id = 'Nhap meeting id'


SELECT phase_name
FROM PHASE


SELECT 
	secretary
FROM MEETING
WHERE project_id = 'Nhap project_id' and meeting_id = 'Nhap meeting id'

SELECT 
	meeting_minutes
FROM MEETING
WHERE project_id = 'Nhap project_id' and meeting_id = 'Nhap meeting id'


SELECT account
FROM MEETING_ATTENDEES
WHERE meeting_id = 'Nhap meeting id'

SELECT 
	Meeting_id, 
	meeting_name, 
	start_datetime,
	finish_datetime,
	conductor,
	status,
	secretary
FROM MEETING
WHERE project_id = 'Nhap project_id' and meeting_name like '%Nhap meeting name%'


SELECT 
	Meeting_id, 
	meeting_name, 
	start_datetime,
	finish_datetime,
	conductor,
	status,
	secretary
FROM MEETING
WHERE project_id = 'Nhap project_id' and start_datetime >= 'Nhap startdate' and start_datetime <= 'Nhap startdate'


SELECT 
	Meeting_id, 
	meeting_name, 
	start_datetime,
	finish_datetime,
	conductor,
	status,
	secretary
FROM MEETING
WHERE project_id = 'Nhap project_id' and status = 'Chon status'


SELECT 
	Meeting_id, 
	meeting_name, 
	start_datetime,
	finish_datetime,
	conductor,
	status,
	secretary
FROM MEETING
WHERE project_id = 'Nhap project_id'  and meeting_id = 'Nhap meeting id'

SELECT 
	MEETING.Meeting_id, 
	meeting_name, 
	start_datetime,
	finish_datetime,
	conductor,
	status,
	secretary
FROM MEETING
INNER JOIN MEETING_ATTENDEES ON MEETING.meeting_id = MEETING_ATTENDEES.meeting_id
WHERE project_id = 'Nhap project_id'  and account is null


SELECT 
	MEETING.Meeting_id, 
	meeting_name, 
	start_datetime,
	finish_datetime,
	conductor,
	status,
	secretary
FROM MEETING
WHERE project_id = 'Nhap project_id'  and finish_datetime is null and status = 'Closed'

SELECT 
	MEETING.Meeting_id, 
	meeting_name, 
	start_datetime,
	finish_datetime,
	conductor,
	status,
	secretary
FROM MEETING
WHERE project_id = 'Nhap project_id'  and meeting_minutes is null and secretary = 'Nhap account hien tai'


SELECT 
	MEETING.Meeting_id, 
	meeting_name, 
	start_datetime,
	finish_datetime,
	conductor,
	status,
	secretary
FROM MEETING
WHERE project_id = 'Nhap project_id'  and meeting_name = 'Nhap meeting name'

SELECT 
	MEETING.Meeting_id, 
	meeting_name
FROM MEETING
join product on product.product_name = MEETING.meeting_name
WHERE meeting.project_id = 'Nhap project_id'  


SELECT 
	MEETING.Meeting_id, 
	meeting_name, 
	start_datetime,
	finish_datetime,
	conductor,
	status,
	secretary
FROM MEETING
WHERE project_id = 'Nhap project_id'  and start_datetime > finish_datetime


---product

INSERT INTO PRODUCT (project_id, product_name, start_date, finish_date, status, phase_id, created_account)
VALUES
(1, N'Product 1', '2025-01-10', '2025-03-15', 'Closed', 1, 'pm_hoa'),
(1, N'Product 2', '2025-02-05', '2025-05-20', 'Open', 2, 'TL_Phu'),
(2, N'Product 3', '2025-03-01', '2025-06-30', 'Canceled', 3, 'tester_mai'),
(2, N'Product 1', '2025-04-15', NULL, 'Open', 2, 'dev_quan'),
(2, N'Product 2', '2025-05-10', NULL, 'Open', 3, 'TL_Phu')



SELECT distinct status
FROM PRODUCT 

SELECT product_id, product_name, start_date, finish_date, status, phase_name
FROM PRODUCT
INNER JOIN PHASE P ON P.phase_id = PRODUCT.phase_id
WHERE project_id = 1
ORDER BY product_id

SELECT MAX(product_id) +1 
FROM PRODUCT


SELECT phase_name
FROM PRODUCT
INNER JOIN PHASE P  ON P.phase_id = PRODUCT.phase_id
WHERE project_id = 'Nhap project id' and product_id = 'Nhap product id'

SELECT product_id, product_name, start_date, finish_date, status, phase_name
FROM PRODUCT
INNER JOIN PHASE P ON P.phase_id = PRODUCT.phase_id
WHERE project_id = 'Nhap project id' and product_id like '%Nhap product id%'
ORDER BY product_id


SELECT product_id, product_name, start_date, finish_date, status, phase_name
FROM PRODUCT
INNER JOIN PHASE P ON P.phase_id = PRODUCT.phase_id
WHERE project_id = 'Nhap project id' and product_name like '%Nhap product name%'
ORDER BY product_id


SELECT product_id, product_name, start_date, finish_date, status, phase_name
FROM PRODUCT
INNER JOIN PHASE P ON P.phase_id = PRODUCT.phase_id
WHERE project_id = 'Nhap project id' and start_date >= 'Nhap startdate' and start_date <= 'Nhap startdate' 
ORDER BY product_id

SELECT product_id, product_name, start_date, finish_date, status, phase_name
FROM PRODUCT
INNER JOIN PHASE P ON P.phase_id = PRODUCT.phase_id
WHERE project_id = 'Nhap project id' and status = 'Chon status'
ORDER BY product_id

SELECT product_id, product_name, start_date, finish_date, status, phase_name
FROM PRODUCT
INNER JOIN PHASE P ON P.phase_id = PRODUCT.phase_id
WHERE project_id = 'Nhap project id' and product_id = 'Nhap product id' and product_name is null
ORDER BY product_id

SELECT product_id, product_name, start_date, finish_date, status, phase_name
FROM PRODUCT
INNER JOIN PHASE P ON P.phase_id = PRODUCT.phase_id
WHERE project_id = 'Nhap project id' and product_id = 'Nhap product id' and start_date is null
ORDER BY product_id

SELECT product_id, product_name, start_date, finish_date, status, phase_name
FROM PRODUCT
INNER JOIN PHASE P ON P.phase_id = PRODUCT.phase_id
WHERE project_id = 'Nhap project id' and product_name = 'Nhap product name'
ORDER BY product_id

SELECT 
	PRODUCT.product_id, 
	product_name
FROM product
join MEETING on PRODUCT.product_name = MEETING.meeting_name
WHERE PRODUCT.project_id = 'Nhap project_id'


SELECT product_id, product_name, start_date, finish_date, status, phase_name
FROM PRODUCT
INNER JOIN PHASE P ON P.phase_id = PRODUCT.phase_id
WHERE project_id = 'Nhap project id' and status = 'Closed' and finish_date is null
ORDER BY product_id


SELECT 
	CASE
		WHEN  role_id = 3 THEN 'enable'
		ELSE  'disable'
	END AS status
FROM PROJECT_ROLE
WHERE account = 'Nhap account' and project_id = 'Nhap project id'

SELECT phase_name
FROM PHASE

SELECT *
FROM PRODUCT
---worklog
INSERT INTO WORKLOG (
    project_id, account, start_date, finish_date, role_id, product_id,
    meeting_id, work_type, content, phase_id, work_hours, feedback,
    pmfeedback_account, status
)
VALUES
(1, 'dev_quan', '2025-01-15', '2025-01-15', 2, 5, NULL, 'Create', N'Tạo giao diện Product', 1, 4.5, 'OK', 'pm_hoa', 'Open'),
(1, 'tester_mai', '2025-01-16', '2025-01-16', 3, 5, NULL, 'Test', N'Test chức năng thêm Product', 1, 3.0, 'OK', 'pm_hoa', 'Closed'),
(2, 'TL_Phu', '2025-02-10', '2025-02-10', 4, 6, NULL, 'Edit', N'Cập nhật thông tin Product', 2, 5.0, 'OK', 'pm_hoa', 'Updated'),
(2, 'dev_quan', '2025-04-20', '2025-04-20', 2, 8, NULL, 'Create', N'Tạo Product 1 cho Project 2', 2, 4.0, NULL, 'pm_hoa', 'Open'),
(2, 'tester_mai', '2025-05-12', '2025-05-13', 3, 9, NULL, 'Test', N'Test Product 2 cho Project 2', 3, 3.5, NULL, 'pm_hoa', 'Rejected');

SELECT distinct work_type
FROM WORKLOG

SELECT distinct status
FROM WORKLOG

SELECT product_name
FROM PRODUCT
WHERE project_id = 'Nhap project id'

SELECT meeting_name
FROM MEETING
WHERE project_id = 'Nhap project id'


SELECT 
W.account,
    CASE 
        WHEN W.Status = 'Rejected' THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS Checkbox_Status,
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment,
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 1 and W.account = 'tester_mai'
ORDER BY W.Start_Date DESC


SELECT MAX(worklog_id) + 1
FROM WORKLOG 

SELECT  FORMAT(W.Work_Hours, '0.00') AS Hours
FROM WORKLOG W


SELECT WORKlog_ID
FROM WORKLOG w
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account'


SELECT start_date
FROM WORKLOG w
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account'

SELECT work_type
FROM WORKLOG w
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account'


SELECT product_name
FROM WORKLOG w
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account' 



SELECT meeting_name
FROM WORKLOG w
LEFT JOIN MEETING ON W.meeting_id = MEETING.meeting_id
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account' 



SELECT work_hours
FROM WORKLOG w
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account' 


SELECT content
FROM WORKLOG w
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account' 




--search worklog
SELECT 
    CASE 
        WHEN W.Status = 'Rejected' THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS Checkbox_Status,
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment,
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account'  and W.start_date >= 'Nhap startdate'
ORDER BY W.Start_Date DESC

SELECT 
    CASE 
        WHEN W.Status = 'Rejected' THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS Checkbox_Status,
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment,
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account'  and W.start_date <= 'Nhap startdate'
ORDER BY W.Start_Date DESC


SELECT 
    CASE 
        WHEN W.Status = 'Rejected' THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS Checkbox_Status,
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment,
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account'  and W.start_date >= 'Nhap startdate' and W.start_date <= 'Nhap startdate'
ORDER BY W.Start_Date DESC


SELECT 
    CASE 
        WHEN W.Status = 'Rejected' THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS Checkbox_Status,
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment,
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account'  and W.work_type = 'Nhap work type'
ORDER BY W.Start_Date DESC


SELECT 
    CASE 
        WHEN W.Status = 'Rejected' THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS Checkbox_Status,
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment,
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account'  and W.status = 'Nhap status'
ORDER BY W.Start_Date DESC

SELECT 
    CASE 
        WHEN W.Status = 'Rejected' THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS Checkbox_Status,
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment,
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account'  and W.status = 'Nhap status'
ORDER BY W.Start_Date DESC

SELECT 
    CASE 
        WHEN W.Status = 'Rejected' THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS Checkbox_Status,
    W.Worklog_ID AS ID,
    W.Start_Date,
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment,
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
ORDER BY W.Start_Date DESC

SELECT 
    CASE 
        WHEN W.Status = 'Rejected' THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS Checkbox_Status,
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment,
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account'  and W.status = 'Nhap status' and W.work_type = 'Nhap work type' and W.start_date >= 'Nhap startdate' and W.start_date <= 'Nhap startdate' and P.product_name = 'Nhap product name' and  M.meeting_name = 'Nhap meeting name'
ORDER BY W.Start_Date DESC


SELECT 
    CASE 
        WHEN W.Status = 'Rejected' THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS Checkbox_Status,
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment,
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account' 
ORDER BY W.Start_Date DESC

SELECT 
    CASE 
        WHEN W.Status = 'Rejected' THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS Checkbox_Status,
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment,
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account'  and W.worklog_id ='Nhap worklog id'
ORDER BY W.Start_Date DESC


SELECT 
    CASE 
        WHEN W.Status = 'Rejected' THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS Checkbox_Status,
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment,
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account'  and W.worklog_id ='Nhap worklog id' and M.meeting_id = 'Nhap meeting id'
ORDER BY W.Start_Date DESC


SELECT 
    CASE 
        WHEN W.Status = 'Rejected' THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS Checkbox_Status,
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment,
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account'  and W.worklog_id ='Nhap worklog id' and W.start_date is null
ORDER BY W.Start_Date DESC

SELECT 
    CASE 
        WHEN W.Status = 'Rejected' THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS Checkbox_Status,
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment,
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account'  and W.worklog_id ='Nhap worklog id' and W.finish_date is null
ORDER BY W.Start_Date DESC


SELECT 
    CASE 
        WHEN W.Status = 'Rejected' THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS Checkbox_Status,
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment,
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account'  and W.worklog_id ='Nhap worklog id' and W.work_type is null
ORDER BY W.Start_Date DESC


SELECT 
    CASE 
        WHEN W.Status = 'Rejected' THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS Checkbox_Status,
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment,
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account'  and W.worklog_id ='Nhap worklog id' and P.product_name is null
ORDER BY W.Start_Date DESC

SELECT 
    CASE 
        WHEN W.Status = 'Rejected' THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS Checkbox_Status,
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment,
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account'  and W.worklog_id ='Nhap worklog id' and M.meeting_name is null
ORDER BY W.Start_Date DESC

SELECT 
    CASE 
        WHEN W.Status = 'Rejected' THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS Checkbox_Status,
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment,
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account'  and W.worklog_id ='Nhap worklog id' and phase_name is null
ORDER BY W.Start_Date DESC

SELECT 
    CASE 
        WHEN W.Status = 'Rejected' THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS Checkbox_Status,
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment,
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account'  and W.worklog_id ='Nhap worklog id' and work_hours is null
ORDER BY W.Start_Date DESC

SELECT 
    CASE 
        WHEN W.Status = 'Rejected' THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS Checkbox_Status,
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment,
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account'  and W.worklog_id ='Nhap worklog id' and content is null
ORDER BY W.Start_Date DESC

SELECT 
    CASE 
        WHEN W.Status = 'Rejected' THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS Checkbox_Status,
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment,
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account'  and W.start_date > W.finish_date
ORDER BY W.Start_Date DESC


SELECT 
    CASE 
        WHEN W.Status = 'Rejected' THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS Checkbox_Status,
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment,
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id' and W.account = 'Nhap account'  and work_hours = 0
ORDER BY W.Start_Date DESC


--view all worklog
SELECT role_name
FROM ROLE
WHERE role_id > 2


SELECT 
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id' 
ORDER BY W.Start_Date DESC


SELECT 
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id'  and W.start_date <= 'Nhap startdate'
ORDER BY W.Start_Date DESC
(Hiển thị ra kết quả đúng theo yêu cầu là ok)


SELECT 
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id'   and W.start_date >= 'Nhap startdate' and W.start_date <= 'Nhap startdate'
ORDER BY W.Start_Date DESC

SELECT 
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id'   and W.account like '%Nhap account%'
ORDER BY W.Start_Date DESC

SELECT 
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
INNER JOIN ROLE R ON R.role_id = W.role_id
WHERE W.project_id = 'Nhap project id'   and role_name = 'Nhap role name'
ORDER BY W.Start_Date DESC


SELECT 
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
INNER JOIN ROLE R ON R.role_id = W.role_id
WHERE W.project_id = 'Nhap project id'   and W.status = 'Nhap status'
ORDER BY W.Start_Date DESC

SELECT 
    W.Worklog_ID AS ID,
    W.Start_Date,
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
ORDER BY W.Start_Date DESC


SELECT 
    W.Worklog_ID AS ID,
    W.Start_Date,
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment
FROM WORKLOG W
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
ORDER BY W.Start_Date DESC


SELECT 
    W.Worklog_ID AS ID,
    W.Start_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    W.Work_Type AS Type,
    PH.Phase_Name AS Phase,
    FORMAT(W.Work_Hours, '0.00') AS Hours,
    W.Status,
    W.Feedback AS Comment
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
WHERE W.project_id = 'Nhap project id' and W.status = 'Nhap status' and W.work_type = 'Nhap work type' and W.start_date >= 'Nhap startdate' and W.start_date <= 'Nhap startdate' and P.product_name = 'Nhap product name' and  M.meeting_name = 'Nhap meeting name'
ORDER BY W.Start_Date DESC
(Hiển thị ra kết quả đúng theo yêu cầu là ok) 

SELECT role_name
FROM ROLE
WHERE role_id > 2


SELECT 
    CASE 
        WHEN W.Status IN ('Open', 'Updated') THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS [Select Checkbox],
    W.Account,
    R.Role_Name AS [Role],
    W.Start_Date,
    W.Finish_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    PH.Phase_Name AS [Phase],
    W.Type_Work AS [Work Type],
    'Read (Clickable)' AS [Content],
    FORMAT(W.Work_Hours, '0.00') AS [Hours],
    W.Status,
    CASE 
        WHEN W.Feedback IS NULL OR LTRIM(RTRIM(W.Feedback)) = '' THEN ''
        ELSE W.Feedback
    END AS [Comment (Editable, Maxlength: 4, Type: Number)],
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
LEFT JOIN ROLE R ON W.Role_ID = R.Role_ID
WHERE 
    W.Project_ID = 'Nhap project id'
    AND W.Status = 'Open'        
ORDER BY 
    W.Start_Date DESC        



SELECT 
    CASE 
        WHEN W.Status IN ('Open', 'Updated') THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS [Select Checkbox],
    W.Account,
    R.Role_Name AS [Role],
    W.Start_Date,
    W.Finish_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    PH.Phase_Name AS [Phase],
    W.Type_Work AS [Work Type],
    'Read (Clickable)' AS [Content],
    FORMAT(W.Work_Hours, '0.00') AS [Hours],
    W.Status,
    CASE 
        WHEN W.Feedback IS NULL OR LTRIM(RTRIM(W.Feedback)) = '' THEN ''
        ELSE W.Feedback
    END AS [Comment (Editable, Maxlength: 4, Type: Number)],
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
LEFT JOIN ROLE R ON W.Role_ID = R.Role_ID
WHERE 
    W.Project_ID = 'Nhap project id'
    AND W.Status = 'Open'      
	AND W.worklog_id = 'Nhap worklog id'
ORDER BY 
    W.Start_Date DESC    
(Thực hiện 2 lần, trước và sau khi xóa topic thành công. Hiển thị kết quả hai lần khác nhau là ok)

SELECT 
    CASE 
        WHEN W.Status IN ('Open', 'Updated') THEN 'Enable (Unchecked)'
        ELSE 'Disable'
    END AS [Select Checkbox],
    W.Account,
    R.Role_Name AS [Role],
    W.Start_Date,
    W.Finish_Date,
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    PH.Phase_Name AS [Phase],
    W.Type_Work AS [Work Type],
    'Read (Clickable)' AS [Content],
    FORMAT(W.Work_Hours, '0.00') AS [Hours],
    W.Status,
    CASE 
        WHEN W.Feedback IS NULL OR LTRIM(RTRIM(W.Feedback)) = '' THEN ''
        ELSE W.Feedback
    END AS [Comment (Editable, Maxlength: 4, Type: Number)],
    W.Pmfeedback_Account AS [Reviewed By]
FROM WORKLOG W
LEFT JOIN PRODUCT P ON W.Product_ID = P.Product_ID
LEFT JOIN MEETING M ON W.Meeting_ID = M.Meeting_ID
LEFT JOIN PHASE PH ON W.Phase_ID = PH.Phase_ID
LEFT JOIN ROLE R ON W.Role_ID = R.Role_ID
WHERE W.project_id = 'Nhap project id' 
and W.status = 'Nhap status' 
and W.work_type = 'Nhap work type' 
and W.start_date >= 'Nhap startdate' 
and W.start_date <= 'Nhap startdate' 
and P.product_name = 'Nhap product name' 
and  M.meeting_name = 'Nhap meeting name'
ORDER BY 
    W.Start_Date DESC 



WITH Combined AS (
    SELECT 
        Status,
        Project_ID,
        'Product' AS SourceType
    FROM PRODUCT
    WHERE Project_ID = 'Nhap project id'

    UNION ALL

    SELECT 
        Status,
        Project_ID,
        'Meeting' AS SourceType
    FROM MEETING
    WHERE Project_ID = 'Nhap project id'
)
SELECT 
    C.Status,
    COUNT(*) AS TotalCount,
    CAST(COUNT(*) * 100.0 / 
        (SELECT COUNT(*) FROM Combined) AS DECIMAL(5,2)) AS PercentageA
FROM Combined C
WHERE C.Status IN ('Open', 'Closed', 'Pending', 'Canceled')
GROUP BY C.Status
ORDER BY C.Status


SELECT 
    (COUNT(P.Product_ID) + COUNT(M.Meeting_ID)) AS Total
FROM Product P
FULL OUTER JOIN Meeting M 
    ON P.Project_ID = M.Project_ID
WHERE P.Project_ID = 'Nhap project id'
   OR M.Project_ID = 'Nhap project id'


SELECT Product_Name AS Name, 'Product' AS Type
FROM Product
WHERE Project_ID = 'Nhap project id'
  AND Status IN ('Open', 'Closed')
UNION ALL
SELECT Meeting_Name AS Name, 'Meeting' AS Type
FROM Meeting
WHERE Project_ID = 'Nhap project id'
  AND Status IN ('Open', 'Closed')


SELECT 
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting],
    SUM(W.Hours) AS Total_Hours,
    COUNT(W.Account) AS Total_Accounts
FROM Worklog W
LEFT JOIN Product P ON W.Product_ID = P.Product_ID
LEFT JOIN Meeting M ON W.Meeting_ID = M.Meeting_ID
WHERE 
    W.Project_ID = 'Nhap project id'
    AND (
        (P.Product_Name IS NOT NULL AND P.Product_Name = P.Product_Name)
        OR (M.Meeting_Name IS NOT NULL AND M.Meeting_Name = M.Meeting_Name)
    )
GROUP BY 
    COALESCE(P.Product_Name, M.Meeting_Name)

SELECT distinct account
FROM PROJECT_ROLE

SELECT 
    W.Work_Type,
    (SUM(W.Hours) * 100.0 / 
        (SELECT SUM(W2.Hours) 
         FROM Worklog W2 
         WHERE W2.Project_ID = 'Nhap project id'
           AND W2.Account = 'Nhap account')
    ) AS Percentage
FROM Worklog W
WHERE 
    W.Project_ID = 'Nhap project id'
    AND W.Account = 'Nhap account'
GROUP BY 
    W.Work_Type;


SELECT 
    W.Work_Type,
    (SUM(W.Hours) * 100.0 / 
        (SELECT SUM(W2.Hours)
         FROM Worklog W2
         WHERE W2.Project_ID = 'Nhap project id')
    ) AS Percentage
FROM Worklog W
WHERE 
    W.Project_ID = 'Nhap project id'
GROUP BY 
    W.Work_Type;

SELECT distinct role_name
FROM PROJECT_ROLE
INNER JOIN ROLE ON ROLE.role_id = PROJECT_ROLE.role_id
WHERE project_id = 'Nhap project id'

SELECT 
    R.Role_Name,
    W.Work_Type,
    SUM(W.Work_Hours) AS Total_Hours
FROM Worklog W
INNER JOIN Role R ON W.Role_ID = R.Role_ID
WHERE 
    W.Project_ID = 'Nhap project id'
GROUP BY 
    R.Role_Name, 
    W.Work_Type
ORDER BY 
    R.Role_Name, 
    W.Work_Type

SELECT 
    COALESCE(P.Product_Name, M.Meeting_Name) AS [Product/Meeting]
FROM Worklog W
LEFT JOIN Product P ON W.Product_ID = P.Product_ID
LEFT JOIN Meeting M ON W.Meeting_ID = M.Meeting_ID
WHERE 
    W.Project_ID = 'Nhap project id'
    AND W.Account = 'Nhap account'
GROUP BY 
    COALESCE(P.Product_Name, M.Meeting_Name)
ORDER BY 
    [Product/Meeting]

	SELECT 
    COALESCE(p.Product_name, m.Meeting_name) AS WorkItemName,
    w.Work_type,
    SUM(w.Hours) AS TotalHours
FROM Worklog w
LEFT JOIN Product p ON w.Product_id = p.Product_id
LEFT JOIN Meeting m ON w.Meeting_id = m.Meeting_id
WHERE 
    w.Project_id = 'Nhap project id'
    AND w.Account = 'Nhap account'
GROUP BY 
    COALESCE(p.Product_name, m.Meeting_name),
    w.Work_type
ORDER BY 
    WorkItemName
