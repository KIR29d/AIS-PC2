-- ============================================================
-- СКРИПТ СОЗДАНИЯ БАЗЫ ДАННЫХ АИС "CustomPC"
-- СУБД: Microsoft SQL Server
-- ============================================================

USE master;
GO

-- Создание базы данных
IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'CustomPC_DB')
BEGIN
    CREATE DATABASE CustomPC_DB;
    PRINT 'База данных CustomPC_DB успешно создана';
END
ELSE
BEGIN
    PRINT 'База данных CustomPC_DB уже существует';
END
GO

USE CustomPC_DB;
GO

-- ============================================================
-- ТАБЛИЦА: отделы
-- ============================================================
IF OBJECT_ID('dbo.отделы', 'U') IS NULL
BEGIN
    CREATE TABLE отделы (
        отдел_id INT IDENTITY(1,1) PRIMARY KEY,
        название VARCHAR(100) NOT NULL
    );
    PRINT 'Таблица "отделы" создана';
END
ELSE
BEGIN
    PRINT 'Таблица "отделы" уже существует';
END
GO

-- ============================================================
-- ТАБЛИЦА: склады
-- ============================================================
IF OBJECT_ID('dbo.склады', 'U') IS NULL
BEGIN
    CREATE TABLE склады (
        склад_id INT IDENTITY(1,1) PRIMARY KEY,
        название VARCHAR(100) NOT NULL,
        адрес NVARCHAR(MAX) NOT NULL
    );
    PRINT 'Таблица "склады" создана';
END
ELSE
BEGIN
    PRINT 'Таблица "склады" уже существует';
END
GO

-- ============================================================
-- ТАБЛИЦА: роли
-- ============================================================
IF OBJECT_ID('dbo.роли', 'U') IS NULL
BEGIN
    CREATE TABLE роли (
        роль_id INT IDENTITY(1,1) PRIMARY KEY,
        название_роли VARCHAR(50) NOT NULL UNIQUE
    );
    PRINT 'Таблица "роли" создана';
END
ELSE
BEGIN
    PRINT 'Таблица "роли" уже существует';
END
GO

-- ============================================================
-- ТАБЛИЦА: клиенты
-- ============================================================
IF OBJECT_ID('dbo.клиенты', 'U') IS NULL
BEGIN
    CREATE TABLE клиенты (
        клиент_id INT IDENTITY(1,1) PRIMARY KEY,
        тип_клиента VARCHAR(20) NOT NULL CHECK (тип_клиента IN ('физическое', 'юридическое')),
        фамилия VARCHAR(100) NULL,
        имя VARCHAR(100) NULL,
        отчество VARCHAR(100) NULL,
        наименование_организации VARCHAR(255) NULL,
        email VARCHAR(255) NOT NULL,
        номер_телефона VARCHAR(20) NOT NULL,
        дата_регистрации DATETIME NOT NULL DEFAULT GETDATE()
    );
    PRINT 'Таблица "клиенты" создана';
END
ELSE
BEGIN
    PRINT 'Таблица "клиенты" уже существует';
END
GO

-- ============================================================
-- ТАБЛИЦА: сотрудники
-- ============================================================
IF OBJECT_ID('dbo.сотрудники', 'U') IS NULL
BEGIN
    CREATE TABLE сотрудники (
        сотрудник_id INT IDENTITY(1,1) PRIMARY KEY,
        фамилия VARCHAR(100) NOT NULL,
        имя VARCHAR(100) NOT NULL,
        отчество VARCHAR(100) NULL,
        должность VARCHAR(100) NOT NULL,
        дата_приёма DATE NOT NULL,
        отдел_id INT NOT NULL,
        CONSTRAINT FK_сотрудники_отделы FOREIGN KEY (отдел_id) REFERENCES отделы(отдел_id)
    );
    PRINT 'Таблица "сотрудники" создана';
END
ELSE
BEGIN
    PRINT 'Таблица "сотрудники" уже существует';
END
GO

-- ============================================================
-- ТАБЛИЦА: пользователи
-- ============================================================
IF OBJECT_ID('dbo.пользователи', 'U') IS NULL
BEGIN
    CREATE TABLE пользователи (
        пользователь_id INT IDENTITY(1,1) PRIMARY KEY,
        логин VARCHAR(100) NOT NULL UNIQUE,
        пароль VARCHAR(255) NOT NULL,
        роль_id INT NOT NULL,
        сотрудник_id INT NULL,
        клиент_id INT NULL,
        активен BIT NOT NULL DEFAULT 1,
        дата_создания DATETIME NOT NULL DEFAULT GETDATE(),
        дата_последнего_входа DATETIME NULL,
        CONSTRAINT FK_пользователи_роли FOREIGN KEY (роль_id) REFERENCES роли(роль_id),
        CONSTRAINT FK_пользователи_сотрудники FOREIGN KEY (сотрудник_id) REFERENCES сотрудники(сотрудник_id),
        CONSTRAINT FK_пользователи_клиенты FOREIGN KEY (клиент_id) REFERENCES клиенты(клиент_id)
    );
    PRINT 'Таблица "пользователи" создана';
END
ELSE
BEGIN
    PRINT 'Таблица "пользователи" уже существует';
END
GO

-- ============================================================
-- ТАБЛИЦА: компоненты
-- ============================================================
IF OBJECT_ID('dbo.компоненты', 'U') IS NULL
BEGIN
    CREATE TABLE компоненты (
        компонент_id INT IDENTITY(1,1) PRIMARY KEY,
        наименование VARCHAR(255) NOT NULL,
        тип VARCHAR(50) NOT NULL,
        производитель VARCHAR(100) NOT NULL
    );
    PRINT 'Таблица "компоненты" создана';
END
ELSE
BEGIN
    PRINT 'Таблица "компоненты" уже существует';
END
GO

-- ============================================================
-- ТАБЛИЦА: заказы
-- ============================================================
IF OBJECT_ID('dbo.заказы', 'U') IS NULL
BEGIN
    CREATE TABLE заказы (
        заказ_id INT IDENTITY(1,1) PRIMARY KEY,
        клиент_id INT NOT NULL,
        статус VARCHAR(50) NOT NULL CHECK (статус IN ('новый', 'в_работе', 'собран', 'отгружен', 'выполнен')),
        общая_сумма DECIMAL(12,2) NOT NULL,
        дата_создания DATETIME NOT NULL DEFAULT GETDATE(),
        дата_отгрузки DATETIME NULL,
        CONSTRAINT FK_заказы_клиенты FOREIGN KEY (клиент_id) REFERENCES клиенты(клиент_id)
    );
    PRINT 'Таблица "заказы" создана';
END
ELSE
BEGIN
    PRINT 'Таблица "заказы" уже существует';
END
GO

-- ============================================================
-- ТАБЛИЦА: сборочные_задания
-- ============================================================
IF OBJECT_ID('dbo.сборочные_задания', 'U') IS NULL
BEGIN
    CREATE TABLE сборочные_задания (
        сборка_id INT IDENTITY(1,1) PRIMARY KEY,
        название_конфигурации VARCHAR(255) NOT NULL,
        статус VARCHAR(50) NOT NULL CHECK (статус IN ('ожидает', 'в_сборке', 'готово')),
        сотрудник_id INT NULL,
        заказ_id INT NULL,
        дата_начала DATETIME NULL,
        дата_завершения DATETIME NULL,
        CONSTRAINT FK_сборочные_задания_сотрудники FOREIGN KEY (сотрудник_id) REFERENCES сотрудники(сотрудник_id),
        CONSTRAINT FK_сборочные_задания_заказы FOREIGN KEY (заказ_id) REFERENCES заказы(заказ_id)
    );
    PRINT 'Таблица "сборочные_задания" создана';
END
ELSE
BEGIN
    PRINT 'Таблица "сборочные_задания" уже существует';
END
GO

-- ============================================================
-- ТАБЛИЦА: остатки_на_складе
-- ============================================================
IF OBJECT_ID('dbo.остатки_на_складе', 'U') IS NULL
BEGIN
    CREATE TABLE остатки_на_складе (
        компонент_id INT NOT NULL,
        склад_id INT NOT NULL,
        количество INT NOT NULL CHECK (количество >= 0),
        дата_обновления DATETIME NOT NULL DEFAULT GETDATE(),
        PRIMARY KEY (компонент_id, склад_id),
        CONSTRAINT FK_остатки_компоненты FOREIGN KEY (компонент_id) REFERENCES компоненты(компонент_id),
        CONSTRAINT FK_остатки_склады FOREIGN KEY (склад_id) REFERENCES склады(склад_id)
    );
    PRINT 'Таблица "остатки_на_складе" создана';
END
ELSE
BEGIN
    PRINT 'Таблица "остатки_на_складе" уже существует';
END
GO

-- ============================================================
-- ТАБЛИЦА: компоненты_в_сборке
-- ============================================================
IF OBJECT_ID('dbo.компоненты_в_сборке', 'U') IS NULL
BEGIN
    CREATE TABLE компоненты_в_сборке (
        сборка_id INT NOT NULL,
        компонент_id INT NOT NULL,
        количество INT NOT NULL,
        PRIMARY KEY (сборка_id, компонент_id),
        CONSTRAINT FK_компоненты_в_сборке_сборка FOREIGN KEY (сборка_id) REFERENCES сборочные_задания(сборка_id),
        CONSTRAINT FK_компоненты_в_сборке_компоненты FOREIGN KEY (компонент_id) REFERENCES компоненты(компонент_id)
    );
    PRINT 'Таблица "компоненты_в_сборке" создана';
END
ELSE
BEGIN
    PRINT 'Таблица "компоненты_в_сборке" уже существует';
END
GO

-- ============================================================
-- ТАБЛИЦА: аудит_изменений
-- ============================================================
IF OBJECT_ID('dbo.аудит_изменений', 'U') IS NULL
BEGIN
    CREATE TABLE аудит_изменений (
        аудит_id INT IDENTITY(1,1) PRIMARY KEY,
        таблица VARCHAR(100) NOT NULL,
        операция VARCHAR(10) NOT NULL CHECK (операция IN ('INSERT', 'UPDATE', 'DELETE')),
        пользователь_id INT NOT NULL,
        дата_изменения DATETIME NOT NULL DEFAULT GETDATE(),
        детали NVARCHAR(MAX) NOT NULL,
        CONSTRAINT FK_аудит_пользователи FOREIGN KEY (пользователь_id) REFERENCES пользователи(пользователь_id)
    );
    PRINT 'Таблица "аудит_изменений" создана';
END
ELSE
BEGIN
    PRINT 'Таблица "аудит_изменений" уже существует';
END
GO

-- ============================================================
-- ЗАПОЛНЕНИЕ НАЧАЛЬНЫМИ ДАННЫМИ
-- ============================================================

-- Заполнение таблицы "роли"
IF NOT EXISTS (SELECT 1 FROM роли)
BEGIN
    INSERT INTO роли (название_роли) VALUES 
    ('администратор'),
    ('менеджер'),
    ('сборщик'),
    ('клиент');
    PRINT 'Таблица "роли" заполнена начальными данными';
END
GO

-- Заполнение таблицы "отделы"
IF NOT EXISTS (SELECT 1 FROM отделы)
BEGIN
    INSERT INTO отделы (название) VALUES 
    ('Отдел продаж'),
    ('Отдел сборки'),
    ('Склад'),
    ('Администрация');
    PRINT 'Таблица "отделы" заполнена начальными данными';
END
GO

-- Заполнение таблицы "склады"
IF NOT EXISTS (SELECT 1 FROM склады)
BEGIN
    INSERT INTO склады (название, адрес) VALUES 
    ('Основной склад', N'г. Москва, ул. Примерная, д. 1'),
    ('Склад комплектующих', N'г. Москва, ул. Складская, д. 5');
    PRINT 'Таблица "склады" заполнена начальными данными';
END
GO

-- Заполнение таблицы "компоненты" (примеры)
IF NOT EXISTS (SELECT 1 FROM компоненты)
BEGIN
    INSERT INTO компоненты (наименование, тип, производитель) VALUES 
    ('Intel Core i7-13700K', 'Процессор', 'Intel'),
    ('AMD Ryzen 7 7800X3D', 'Процессор', 'AMD'),
    ('NVIDIA GeForce RTX 4080', 'Видеокарта', 'NVIDIA'),
    ('Kingston Fury 32GB DDR5', 'Оперативная память', 'Kingston'),
    ('Samsung 980 PRO 1TB', 'SSD накопитель', 'Samsung'),
    ('Corsair RM850x', 'Блок питания', 'Corsair'),
    ('NZXT Kraken X63', 'СЖО', 'NZXT'),
    ('Lian Li O11 Dynamic', 'Корпус', 'Lian Li');
    PRINT 'Таблица "компоненты" заполнена начальными данными';
END
GO

PRINT '============================================================';
PRINT 'СКРИПТ ВЫПОЛНЕН УСПЕШНО';
PRINT 'База данных АИС "CustomPC" готова к работе';
PRINT '============================================================';
GO
