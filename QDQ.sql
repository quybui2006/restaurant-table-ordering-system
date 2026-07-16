/*==============================================================================
  Project : QDQ - Restaurant Table Ordering System (PRJ301)
  DBMS    : Microsoft SQL Server
  Purpose : Full schema (3NF) + constraints + sample data
  Notes   :
    - No Customer table: customers do not have accounts.
    - Orders link directly to RestaurantTable.
    - No stored totals: all totals/statistics are computed from OrderDetail.
    - Role stored in a dedicated Role table; Account references it via role_id.
==============================================================================*/

------------------------------------------------------------------------------
-- 0. CREATE DATABASE
------------------------------------------------------------------------------
IF DB_ID('QDQ') IS NOT NULL
BEGIN
    ALTER DATABASE QDQ SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE QDQ;
END
GO

CREATE DATABASE QDQ;
GO

USE QDQ;
GO

------------------------------------------------------------------------------
-- 1. Role
--    Lookup table for account roles (Admin, Staff). Account references it
--    via role_id instead of storing the role name as free text.
------------------------------------------------------------------------------
CREATE TABLE Role (
    role_id     INT IDENTITY(1,1) NOT NULL,
    role_name   NVARCHAR(50)      NOT NULL,
    CONSTRAINT PK_Role       PRIMARY KEY (role_id),
    CONSTRAINT UQ_Role_Name  UNIQUE (role_name)
);
GO

------------------------------------------------------------------------------
-- 2. Account
--    Login accounts for Staff and Admin ONLY (no customers).
--    role_id is a foreign key to Role.
------------------------------------------------------------------------------
CREATE TABLE Account (
    account_id     INT IDENTITY(1,1) NOT NULL,
    username       NVARCHAR(50)      NOT NULL,
    password_hash  NVARCHAR(255)     NOT NULL,   -- store a hash, never plain text
    full_name      NVARCHAR(100)     NOT NULL,
    role_id        INT               NOT NULL,
    is_active      BIT               NOT NULL CONSTRAINT DF_Account_Active  DEFAULT (1),
    created_at     DATETIME          NOT NULL CONSTRAINT DF_Account_Created DEFAULT (GETDATE()),
    CONSTRAINT PK_Account       PRIMARY KEY (account_id),
    CONSTRAINT UQ_Account_User  UNIQUE (username),
    CONSTRAINT FK_Account_Role  FOREIGN KEY (role_id) REFERENCES Role(role_id)
);
GO

------------------------------------------------------------------------------
-- 3. RestaurantTable
--    A physical table in the restaurant. qr_code is unique (1:1 QR<->table),
--    so no separate QRCode table is needed. status is constrained to a fixed
--    set of values.
------------------------------------------------------------------------------
CREATE TABLE RestaurantTable (
    table_id      INT IDENTITY(1,1) NOT NULL,
    table_number  NVARCHAR(20)      NOT NULL,
    capacity      INT               NOT NULL,
    qr_code       NVARCHAR(100)     NOT NULL,
    status        NVARCHAR(20)      NOT NULL CONSTRAINT DF_Table_Status DEFAULT ('Available'),
    CONSTRAINT PK_Table          PRIMARY KEY (table_id),
    CONSTRAINT UQ_Table_Number   UNIQUE (table_number),
    CONSTRAINT UQ_Table_QR       UNIQUE (qr_code),
    CONSTRAINT CK_Table_Capacity CHECK (capacity > 0),
    CONSTRAINT CK_Table_Status   CHECK (status IN ('Available','Occupied','Cleaning'))
);
GO

------------------------------------------------------------------------------
-- 4. Category
--    Food categories used to browse the menu (Appetizers, Main Course, ...).
------------------------------------------------------------------------------
CREATE TABLE Category (
    category_id    INT IDENTITY(1,1) NOT NULL,
    category_name  NVARCHAR(100)     NOT NULL,
    description    NVARCHAR(255)     NULL,
    is_active      BIT               NOT NULL CONSTRAINT DF_Category_Active DEFAULT (1),
    CONSTRAINT PK_Category      PRIMARY KEY (category_id),
    CONSTRAINT UQ_Category_Name UNIQUE (category_name)
);
GO

------------------------------------------------------------------------------
-- 5. FoodItem
--    A menu item belonging to one category. is_available acts as the
--    Enable/Disable menu flag. price is the CURRENT menu price.
------------------------------------------------------------------------------
CREATE TABLE FoodItem (
    food_id       INT IDENTITY(1,1) NOT NULL,
    category_id   INT               NOT NULL,
    food_name     NVARCHAR(100)     NOT NULL,
    description   NVARCHAR(500)     NULL,
    price         DECIMAL(10,2)     NOT NULL,
    image_url     NVARCHAR(255)     NULL,
    is_available  BIT               NOT NULL CONSTRAINT DF_Food_Available DEFAULT (1),
    CONSTRAINT PK_Food           PRIMARY KEY (food_id),
    CONSTRAINT FK_Food_Category  FOREIGN KEY (category_id) REFERENCES Category(category_id),
    CONSTRAINT CK_Food_Price     CHECK (price >= 0)
);
GO

------------------------------------------------------------------------------
-- 6. Orders
--    One order placed at a table. Linked DIRECTLY to RestaurantTable.
--    No total is stored here: the total is computed from OrderDetail.
--    Business rule "one active order per table" is enforced by the filtered
--    unique index below.
------------------------------------------------------------------------------
CREATE TABLE Orders (
    order_id    INT IDENTITY(1,1) NOT NULL,
    table_id    INT               NOT NULL,
    status      NVARCHAR(20)      NOT NULL CONSTRAINT DF_Order_Status  DEFAULT ('Pending'),
    note        NVARCHAR(255)     NULL,
    created_at  DATETIME          NOT NULL CONSTRAINT DF_Order_Created DEFAULT (GETDATE()),
    updated_at  DATETIME          NOT NULL CONSTRAINT DF_Order_Updated DEFAULT (GETDATE()),
    CONSTRAINT PK_Order        PRIMARY KEY (order_id),
    CONSTRAINT FK_Order_Table  FOREIGN KEY (table_id) REFERENCES RestaurantTable(table_id),
    CONSTRAINT CK_Order_Status CHECK (status IN
        ('Pending','Preparing','Ready','Served','Completed','Cancelled'))
);
GO

-- Enforce AT MOST ONE active order per table.
-- An order counts as "active" until it is Completed or Cancelled.
CREATE UNIQUE INDEX UX_Orders_OneActivePerTable
    ON Orders(table_id)
    WHERE status IN ('Pending','Preparing','Ready','Served');
GO

------------------------------------------------------------------------------
-- 7. OrderDetail
--    Line items of an order. Resolves the many-to-many between Orders and
--    FoodItem. unit_price is copied from FoodItem AT ORDER TIME so historical
--    invoices stay correct even if the menu price changes later.
--    Line total = quantity * unit_price is DERIVED (never stored).
------------------------------------------------------------------------------
CREATE TABLE OrderDetail (
    order_detail_id INT IDENTITY(1,1) NOT NULL,
    order_id        INT               NOT NULL,
    food_id         INT               NOT NULL,
    quantity        INT               NOT NULL,
    unit_price      DECIMAL(10,2)     NOT NULL,   -- price at the moment of ordering
    CONSTRAINT PK_OrderDetail        PRIMARY KEY (order_detail_id),
    CONSTRAINT FK_OrderDetail_Order  FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    CONSTRAINT FK_OrderDetail_Food   FOREIGN KEY (food_id)  REFERENCES FoodItem(food_id),
    CONSTRAINT UQ_OrderDetail_Line   UNIQUE (order_id, food_id),  -- one line per food per order
    CONSTRAINT CK_OrderDetail_Qty    CHECK (quantity > 0),
    CONSTRAINT CK_OrderDetail_Price  CHECK (unit_price >= 0)
);
GO

------------------------------------------------------------------------------
-- 8. Invoice
--    The bill generated when the customer requests payment. One invoice per
--    order (1:1). account_id records the STAFF who generated it.
--    No total is stored: invoice amount is computed from OrderDetail.
------------------------------------------------------------------------------
CREATE TABLE Invoice (
    invoice_id      INT IDENTITY(1,1) NOT NULL,
    order_id        INT               NOT NULL,
    account_id      INT               NOT NULL,   -- staff who generated the bill
    payment_method  NVARCHAR(20)      NOT NULL CONSTRAINT DF_Invoice_Method  DEFAULT ('Cash'),
    created_at      DATETIME          NOT NULL CONSTRAINT DF_Invoice_Created DEFAULT (GETDATE()),
    CONSTRAINT PK_Invoice          PRIMARY KEY (invoice_id),
    CONSTRAINT UQ_Invoice_Order    UNIQUE (order_id),                 -- 1 invoice per order
    CONSTRAINT FK_Invoice_Order    FOREIGN KEY (order_id)   REFERENCES Orders(order_id),
    CONSTRAINT FK_Invoice_Account  FOREIGN KEY (account_id) REFERENCES Account(account_id),
    CONSTRAINT CK_Invoice_Method   CHECK (payment_method IN ('Cash','Card','EWallet'))
);
GO

------------------------------------------------------------------------------
-- 9. AssistanceRequest
--    Records "Call Staff" and "Request Bill" actions raised at a table so
--    staff can see and handle them. handled_by is the staff who resolved it.
------------------------------------------------------------------------------
CREATE TABLE AssistanceRequest (
    request_id    INT IDENTITY(1,1) NOT NULL,
    table_id      INT               NOT NULL,
    request_type  NVARCHAR(20)      NOT NULL,
    status        NVARCHAR(20)      NOT NULL CONSTRAINT DF_Request_Status  DEFAULT ('Pending'),
    handled_by    INT               NULL,        -- staff who handled it (nullable)
    created_at    DATETIME          NOT NULL CONSTRAINT DF_Request_Created DEFAULT (GETDATE()),
    handled_at    DATETIME          NULL,
    CONSTRAINT PK_Request          PRIMARY KEY (request_id),
    CONSTRAINT FK_Request_Table    FOREIGN KEY (table_id)   REFERENCES RestaurantTable(table_id),
    CONSTRAINT FK_Request_Account  FOREIGN KEY (handled_by) REFERENCES Account(account_id),
    CONSTRAINT CK_Request_Type     CHECK (request_type IN ('CallStaff','RequestBill')),
    CONSTRAINT CK_Request_Status   CHECK (status IN ('Pending','Handled'))
);
GO

/*==============================================================================
  SAMPLE DATA
==============================================================================*/

------------------------------------------------------------------------------
-- Roles
------------------------------------------------------------------------------
INSERT INTO Role (role_name) VALUES
    (N'Admin'),
    (N'Staff');
GO

------------------------------------------------------------------------------
-- Accounts (password_hash values here are placeholders for demo only)
------------------------------------------------------------------------------
INSERT INTO Account (username, password_hash, full_name, role_id) VALUES
    (N'admin',  N'hash_admin_123',  N'System Administrator',
        (SELECT role_id FROM Role WHERE role_name = N'Admin')),
    (N'staff1', N'hash_staff_123',  N'Nguyen Van A',
        (SELECT role_id FROM Role WHERE role_name = N'Staff')),
    (N'staff2', N'hash_staff_456',  N'Tran Thi B',
        (SELECT role_id FROM Role WHERE role_name = N'Staff'));
GO

------------------------------------------------------------------------------
-- Restaurant tables (each with a unique QR code)
------------------------------------------------------------------------------
INSERT INTO RestaurantTable (table_number, capacity, qr_code, status) VALUES
    (N'T01', 2, N'QR-T01-abc123', N'Available'),
    (N'T02', 4, N'QR-T02-def456', N'Occupied'),
    (N'T03', 4, N'QR-T03-ghi789', N'Available'),
    (N'T04', 6, N'QR-T04-jkl012', N'Cleaning'),
    (N'T05', 2, N'QR-T05-mno345', N'Available');
GO

------------------------------------------------------------------------------
-- Categories
------------------------------------------------------------------------------
INSERT INTO Category (category_name, description) VALUES
    (N'Appetizers',  N'Starters and light bites'),
    (N'Main Course', N'Main dishes'),
    (N'Drinks',      N'Beverages'),
    (N'Desserts',    N'Sweet dishes');
GO

------------------------------------------------------------------------------
-- Food items
------------------------------------------------------------------------------
INSERT INTO FoodItem (category_id, food_name, description, price, is_available) VALUES
    ((SELECT category_id FROM Category WHERE category_name = N'Appetizers'),
        N'Spring Rolls', N'Crispy vegetable spring rolls', 45000, 1),
    ((SELECT category_id FROM Category WHERE category_name = N'Appetizers'),
        N'Chicken Wings', N'Spicy fried chicken wings', 60000, 1),
    ((SELECT category_id FROM Category WHERE category_name = N'Main Course'),
        N'Beef Pho', N'Traditional Vietnamese beef noodle soup', 70000, 1),
    ((SELECT category_id FROM Category WHERE category_name = N'Main Course'),
        N'Fried Rice', N'Fried rice with egg and vegetables', 55000, 1),
    ((SELECT category_id FROM Category WHERE category_name = N'Main Course'),
        N'Grilled Pork', N'Grilled pork with steamed rice', 65000, 0),  -- disabled item
    ((SELECT category_id FROM Category WHERE category_name = N'Drinks'),
        N'Iced Tea', N'Fresh iced tea', 15000, 1),
    ((SELECT category_id FROM Category WHERE category_name = N'Drinks'),
        N'Orange Juice', N'Fresh orange juice', 30000, 1),
    ((SELECT category_id FROM Category WHERE category_name = N'Desserts'),
        N'Flan', N'Caramel custard', 25000, 1);
GO

------------------------------------------------------------------------------
-- An active order on table T02 (Occupied) with line items
------------------------------------------------------------------------------
INSERT INTO Orders (table_id, status, note)
VALUES ((SELECT table_id FROM RestaurantTable WHERE table_number = N'T02'),
        N'Preparing', N'No onion in the pho');
GO

DECLARE @orderId INT = (SELECT TOP 1 order_id FROM Orders ORDER BY order_id DESC);

INSERT INTO OrderDetail (order_id, food_id, quantity, unit_price) VALUES
    (@orderId, (SELECT food_id FROM FoodItem WHERE food_name = N'Beef Pho'),   2, 70000),
    (@orderId, (SELECT food_id FROM FoodItem WHERE food_name = N'Iced Tea'),   2, 15000),
    (@orderId, (SELECT food_id FROM FoodItem WHERE food_name = N'Spring Rolls'),1, 45000);
GO

------------------------------------------------------------------------------
-- A completed & paid order on table T01 (for sales statistics demo)
------------------------------------------------------------------------------
INSERT INTO Orders (table_id, status, note)
VALUES ((SELECT table_id FROM RestaurantTable WHERE table_number = N'T01'),
        N'Completed', NULL);
GO

DECLARE @paidOrderId INT = (SELECT TOP 1 order_id FROM Orders ORDER BY order_id DESC);

INSERT INTO OrderDetail (order_id, food_id, quantity, unit_price) VALUES
    (@paidOrderId, (SELECT food_id FROM FoodItem WHERE food_name = N'Fried Rice'),    1, 55000),
    (@paidOrderId, (SELECT food_id FROM FoodItem WHERE food_name = N'Orange Juice'),  1, 30000),
    (@paidOrderId, (SELECT food_id FROM FoodItem WHERE food_name = N'Flan'),          1, 25000);

INSERT INTO Invoice (order_id, account_id, payment_method)
VALUES (@paidOrderId,
        (SELECT account_id FROM Account WHERE username = N'staff1'),
        N'Cash');
GO

------------------------------------------------------------------------------
-- Assistance requests
------------------------------------------------------------------------------
INSERT INTO AssistanceRequest (table_id, request_type, status) VALUES
    ((SELECT table_id FROM RestaurantTable WHERE table_number = N'T02'), N'CallStaff',   N'Pending'),
    ((SELECT table_id FROM RestaurantTable WHERE table_number = N'T02'), N'RequestBill', N'Pending');
GO

/*==============================================================================
  EXAMPLE STATISTICS QUERIES (totals are COMPUTED, never stored)
------------------------------------------------------------------------------
-- Current total for a specific order:
--   SELECT order_id, SUM(quantity * unit_price) AS order_total
--   FROM OrderDetail WHERE order_id = @orderId GROUP BY order_id;

-- Total revenue from PAID (invoiced) orders:
--   SELECT SUM(od.quantity * od.unit_price) AS total_revenue
--   FROM Invoice i JOIN OrderDetail od ON od.order_id = i.order_id;

-- Daily sales report:
--   SELECT CAST(i.created_at AS DATE) AS sales_date,
--          COUNT(DISTINCT i.invoice_id) AS invoices,
--          SUM(od.quantity * od.unit_price) AS revenue
--   FROM Invoice i JOIN OrderDetail od ON od.order_id = i.order_id
--   GROUP BY CAST(i.created_at AS DATE)
--   ORDER BY sales_date;

-- Best-selling food items:
--   SELECT f.food_name, SUM(od.quantity) AS qty_sold
--   FROM OrderDetail od JOIN FoodItem f ON f.food_id = od.food_id
--   JOIN Invoice i ON i.order_id = od.order_id
--   GROUP BY f.food_name ORDER BY qty_sold DESC;
==============================================================================*/
