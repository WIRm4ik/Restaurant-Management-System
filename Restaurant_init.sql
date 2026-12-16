
CREATE DATABASE Restaurant;
GO

USE Restaurant;
GO

CREATE TABLE Roles (
    RoleID INT IDENTITY(1,1) PRIMARY KEY,
    RoleName NVARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Users (
    UserID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(200) NOT NULL,
    Email NVARCHAR(200) NOT NULL UNIQUE,
    PasswordHash NVARCHAR(255) NOT NULL,
    RoleID INT NOT NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    IsActive BIT NOT NULL DEFAULT 1,
    FOREIGN KEY (RoleID) REFERENCES Roles(RoleID)
);

CREATE TABLE Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName NVARCHAR(100) NOT NULL UNIQUE,
    Description NVARCHAR(500)
);

CREATE TABLE Dishes (
    DishID INT IDENTITY(1,1) PRIMARY KEY,
    DishName NVARCHAR(150) NOT NULL,
    Description NVARCHAR(500),
    Price DECIMAL(10,2) NOT NULL,
    CategoryID INT NOT NULL,
    IsAvailable BIT NOT NULL DEFAULT 1,
    FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
);

CREATE TABLE RestaurantTables (
    TableID INT IDENTITY(1,1) PRIMARY KEY,
    TableNumber INT NOT NULL UNIQUE,
    Seats INT NOT NULL,
    TableStatus NVARCHAR(30) NOT NULL DEFAULT N'Свободен'
);

CREATE TABLE Reservations (
    ReservationID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    TableID INT NOT NULL,
    ReservationDate DATETIME2 NOT NULL,
    GuestCount INT NOT NULL,
    ReservationStatus NVARCHAR(30) NOT NULL DEFAULT N'Ожидает подтверждения',
    Comment NVARCHAR(500),
    FOREIGN KEY (CustomerID) REFERENCES Users(UserID),
    FOREIGN KEY (TableID) REFERENCES RestaurantTables(TableID)
);

CREATE TABLE Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    TableID INT NOT NULL,
    WaiterID INT NOT NULL,
    CustomerID INT NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    OrderStatus NVARCHAR(30) NOT NULL DEFAULT N'Новый',
    FOREIGN KEY (TableID) REFERENCES RestaurantTables(TableID),
    FOREIGN KEY (WaiterID) REFERENCES Users(UserID),
    FOREIGN KEY (CustomerID) REFERENCES Users(UserID)
);

CREATE TABLE OrderItems (
    OrderItemID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    DishID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (DishID) REFERENCES Dishes(DishID)
);

CREATE TABLE Payments (
    PaymentID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL UNIQUE,
    Amount DECIMAL(10,2) NOT NULL,
    PaymentMethod NVARCHAR(30) NOT NULL,
    PaymentDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    PaymentStatus NVARCHAR(30) NOT NULL DEFAULT N'Оплачен',
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
);
GO

INSERT INTO Roles (RoleName) VALUES
(N'Администратор'),
(N'Официант'),
(N'Клиент');

DECLARE @RawOrders TABLE (
    OrderNumber INT,
    CreatedAt DATETIME2,
    CustomerName NVARCHAR(200),
    CustomerEmail NVARCHAR(200),
    CustomerPhone NVARCHAR(30),
    WaiterName NVARCHAR(200),
    WaiterEmail NVARCHAR(200),
    TableNumber INT,
    DishName NVARCHAR(150),
    CategoryName NVARCHAR(100),
    Price DECIMAL(10,2),
    Quantity INT,
    PaymentMethod NVARCHAR(30),
    PaymentStatus NVARCHAR(30)
);

INSERT INTO @RawOrders VALUES
(1001,'2026-12-10T12:15:00',N'Иван Иванов',N'ivan@mail.com',N'+7-900-111-11-11',N'Пётр Петров',N'petr@restaurant.com',1,N'Маргарита',N'Пицца',650,1,N'Карта',N'Оплачен'),
(1001,'2026-12-10T12:15:00',N'Иван Иванов',N'ivan@mail.com',N'+7-900-111-11-11',N'Пётр Петров',N'petr@restaurant.com',1,N'Кола',N'Напитки',150,2,N'Карта',N'Оплачен'),
(1002,'2026-12-10T13:05:00',N'Мария Смирнова',N'maria@mail.com',N'+7-900-222-22-22',N'Анна Морозова',N'anna@restaurant.com',2,N'Цезарь',N'Салаты',420,1,N'Наличные',N'Оплачен'),
(1002,'2026-12-10T13:05:00',N'Мария Смирнова',N'maria@mail.com',N'+7-900-222-22-22',N'Анна Морозова',N'anna@restaurant.com',2,N'Лимонад',N'Напитки',180,2,N'Наличные',N'Оплачен'),
(1003,'2026-12-10T14:20:00',N'Алексей Сидоров',N'alex@mail.com',N'+7-900-333-33-33',N'Пётр Петров',N'petr@restaurant.com',3,N'Бургер',N'Основные блюда',520,2,N'Онлайн',N'Оплачен'),
(1003,'2026-12-10T14:20:00',N'Алексей Сидоров',N'alex@mail.com',N'+7-900-333-33-33',N'Пётр Петров',N'petr@restaurant.com',3,N'Картофель фри',N'Закуски',220,1,N'Онлайн',N'Оплачен'),
(1004,'2026-12-10T15:10:00',N'Елена Кузнецова',N'elena@mail.com',N'+7-900-444-44-44',N'Анна Морозова',N'anna@restaurant.com',4,N'Паста Карбонара',N'Основные блюда',490,1,N'Карта',N'Ожидает оплаты'),
(1004,'2026-12-10T15:10:00',N'Елена Кузнецова',N'elena@mail.com',N'+7-900-444-44-44',N'Анна Морозова',N'anna@restaurant.com',4,N'Вода',N'Напитки',100,1,N'Карта',N'Ожидает оплаты'),
(1005,'2026-12-10T17:30:00',N'Иван Иванов',N'ivan@mail.com',N'+7-900-111-11-11',N'Пётр Петров',N'petr@restaurant.com',1,N'Пепперони',N'Пицца',720,1,N'Карта',N'Оплачен'),
(1005,'2026-12-10T17:30:00',N'Иван Иванов',N'ivan@mail.com',N'+7-900-111-11-11',N'Пётр Петров',N'petr@restaurant.com',1,N'Кола',N'Напитки',150,1,N'Карта',N'Оплачен'),
(1006,'2026-12-10T18:05:00',N'Мария Смирнова',N'maria@mail.com',N'+7-900-222-22-22',N'Анна Морозова',N'anna@restaurant.com',2,N'Чизкейк',N'Десерты',300,2,N'Наличные',N'Оплачен'),
(1006,'2026-12-10T18:05:00',N'Мария Смирнова',N'maria@mail.com',N'+7-900-222-22-22',N'Анна Морозова',N'anna@restaurant.com',2,N'Кофе',N'Напитки',190,2,N'Наличные',N'Оплачен'),
(1007,'2026-12-10T19:40:00',N'Дмитрий Волков',N'dmitry@mail.com',N'+7-900-555-55-55',N'Пётр Петров',N'petr@restaurant.com',5,N'Бургер',N'Основные блюда',520,1,N'Онлайн',N'Возврат'),
(1007,'2026-12-10T19:40:00',N'Дмитрий Волков',N'dmitry@mail.com',N'+7-900-555-55-55',N'Пётр Петров',N'petr@restaurant.com',5,N'Картофель фри',N'Закуски',220,1,N'Онлайн',N'Возврат'),
(1008,'2026-12-10T20:25:00',N'Елена Кузнецова',N'elena@mail.com',N'+7-900-444-44-44',N'Анна Морозова',N'anna@restaurant.com',4,N'Цезарь',N'Салаты',420,1,N'Карта',N'Оплачен'),
(1008,'2026-12-10T20:25:00',N'Елена Кузнецова',N'elena@mail.com',N'+7-900-444-44-44',N'Анна Морозова',N'anna@restaurant.com',4,N'Лимонад',N'Напитки',180,1,N'Карта',N'Оплачен');

INSERT INTO Users (FullName, Email, PasswordHash, RoleID)
SELECT DISTINCT CustomerName, CustomerEmail, N'demo_hash', RoleID
FROM @RawOrders
CROSS JOIN Roles
WHERE RoleName = N'Клиент';

INSERT INTO Users (FullName, Email, PasswordHash, RoleID)
SELECT DISTINCT WaiterName, WaiterEmail, N'demo_hash', RoleID
FROM @RawOrders
CROSS JOIN Roles
WHERE RoleName = N'Официант';

INSERT INTO Categories (CategoryName)
SELECT DISTINCT CategoryName
FROM @RawOrders;

INSERT INTO Dishes (DishName, Price, CategoryID)
SELECT DISTINCT r.DishName, r.Price, c.CategoryID
FROM @RawOrders r
JOIN Categories c ON c.CategoryName = r.CategoryName;

INSERT INTO RestaurantTables (TableNumber, Seats)
VALUES (1,2),(2,4),(3,4),(4,6),(5,2);

INSERT INTO Orders (TableID, WaiterID, CustomerID, CreatedAt, OrderStatus)
SELECT DISTINCT
    t.TableID,
    w.UserID,
    c.UserID,
    r.CreatedAt,
    CASE MAX(CASE r.PaymentStatus
        WHEN N'Оплачен' THEN 3
        WHEN N'Ожидает оплаты' THEN 2
        WHEN N'Возврат' THEN 1
        ELSE 0 END)
        WHEN 3 THEN N'Оплачен'
        WHEN 2 THEN N'Новый'
        WHEN 1 THEN N'Отменён'
    END
FROM @RawOrders r
JOIN RestaurantTables t ON t.TableNumber = r.TableNumber
JOIN Users w ON w.Email = r.WaiterEmail
JOIN Users c ON c.Email = r.CustomerEmail
GROUP BY t.TableID, w.UserID, c.UserID, r.CreatedAt;

INSERT INTO OrderItems (OrderID, DishID, Quantity, UnitPrice)
SELECT o.OrderID, d.DishID, r.Quantity, r.Price
FROM @RawOrders r
JOIN RestaurantTables t ON t.TableNumber = r.TableNumber
JOIN Users w ON w.Email = r.WaiterEmail
JOIN Users c ON c.Email = r.CustomerEmail
JOIN Orders o ON o.TableID = t.TableID
    AND o.WaiterID = w.UserID
    AND o.CustomerID = c.UserID
    AND o.CreatedAt = r.CreatedAt
JOIN Dishes d ON d.DishName = r.DishName;

INSERT INTO Payments (OrderID, Amount, PaymentMethod, PaymentStatus)
SELECT o.OrderID,
       SUM(r.Price * r.Quantity),
       MAX(r.PaymentMethod),
       MAX(r.PaymentStatus)
FROM @RawOrders r
JOIN RestaurantTables t ON t.TableNumber = r.TableNumber
JOIN Users w ON w.Email = r.WaiterEmail
JOIN Users c ON c.Email = r.CustomerEmail
JOIN Orders o ON o.TableID = t.TableID
    AND o.WaiterID = w.UserID
    AND o.CustomerID = c.UserID
    AND o.CreatedAt = r.CreatedAt
GROUP BY o.OrderID;

INSERT INTO Reservations
(CustomerID, TableID, ReservationDate, GuestCount, ReservationStatus, Comment)
SELECT u.UserID, t.TableID, v.ReservationDate,
       v.GuestCount, v.ReservationStatus, v.Comment
FROM (VALUES
    (N'ivan@mail.com',3,CAST('2026-12-11T19:00:00' AS DATETIME2),2,N'Подтверждена',N'Столик у окна'),
    (N'maria@mail.com',5,CAST('2026-12-12T18:30:00' AS DATETIME2),4,N'Ожидает подтверждения',N'День рождения'),
    (N'elena@mail.com',2,CAST('2026-12-13T20:00:00' AS DATETIME2),3,N'Отменена',N'Изменились планы')
) v(CustomerEmail,TableNumber,ReservationDate,GuestCount,ReservationStatus,Comment)
JOIN Users u ON u.Email = v.CustomerEmail
JOIN RestaurantTables t ON t.TableNumber = v.TableNumber;
GO
