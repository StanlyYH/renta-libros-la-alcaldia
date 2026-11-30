-- Inicialización únicamente. No crea las tablas de dominio.
-- Ejecutar tras acordar y verificar el entorno MariaDB.
CREATE DATABASE IF NOT EXISTS renta_libros_la_alcaldia
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE renta_libros_la_alcaldia;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET time_zone = '+00:00';
