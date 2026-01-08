DROP DATABASE IF EXISTS InstaCartDB;

CREATE DATABASE InstaCartDB;
USE InstaCartDB;


CREATE TABLE Aisles (
	aisle_id INT PRIMARY KEY,
    aisle VARCHAR(1000)
);

CREATE TABLE Departments (
	department_id INT PRIMARY KEY,
    department VARCHAR(1000)
);

CREATE TABLE Orders (
	order_id INT PRIMARY KEY,
    user_id INT,
    eval_set VARCHAR(100),
    order_number INT,
    order_dow INT,
    order_hour_of_day INT,
    days_since_prior_order INT
);

CREATE TABLE Products (
	product_id INT PRIMARY KEY,
    product_name VARCHAR(1000),
    aisle_id INT,
    department_id INT,
    FOREIGN KEY (aisle_id) REFERENCES Aisles(aisle_id),
    FOREIGN KEY (department_id) REFERENCES Departments(department_id)
);
