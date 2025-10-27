-- db_setup.sql
CREATE TABLE accounts (
    account_number CHAR(10) PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    balance NUMERIC(15, 2) NOT NULL CHECK (balance >= 0)
);

-- Sample data
INSERT INTO accounts (account_number, customer_name, balance) VALUES ('1234567890', 'Juan Perez', 1500.75);
INSERT INTO accounts (account_number, customer_name, balance) VALUES ('0987654321', 'Maria Lopez', 500.00);
