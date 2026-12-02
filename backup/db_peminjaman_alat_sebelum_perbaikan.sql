/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.19  Distrib 10.11.19-MariaDB, for Win64 (AMD64)
--
-- Host: localhost    Database: db_peminjaman_alat
-- ------------------------------------------------------
-- Server version	10.11.19-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `alat`
--

DROP TABLE IF EXISTS `alat`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `alat` (
  `id_alat` int(11) NOT NULL AUTO_INCREMENT,
  `id_kategori` int(11) NOT NULL,
  `kode_alat` varchar(20) NOT NULL,
  `kode_prefix` varchar(3) NOT NULL,
  `barcode` varchar(30) DEFAULT NULL,
  `barcode_pabrik` varchar(30) DEFAULT NULL,
  `nama_alat` varchar(100) NOT NULL,
  `stok` int(11) NOT NULL DEFAULT 0,
  `kondisi` enum('baik','rusak ringan','rusak berat') NOT NULL DEFAULT 'baik',
  `keterangan` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id_alat`),
  UNIQUE KEY `kode_alat` (`kode_alat`),
  UNIQUE KEY `barcode` (`barcode`),
  UNIQUE KEY `uq_alat_barcode` (`barcode`),
  UNIQUE KEY `uq_alat_barcode_pabrik` (`barcode_pabrik`),
  KEY `fk_alat_kategori` (`id_kategori`),
  KEY `idx_alat_nama` (`nama_alat`),
  CONSTRAINT `fk_alat_kategori` FOREIGN KEY (`id_kategori`) REFERENCES `kategori` (`id_kategori`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `alat`
--

LOCK TABLES `alat` WRITE;
/*!40000 ALTER TABLE `alat` DISABLE KEYS */;
INSERT INTO `alat` VALUES
(1,1,'ALT-001','LPT','ALT-001',NULL,'Laptop Praktik',10,'baik',NULL),
(2,1,'ALT-002','MSE','ALT-002',NULL,'Mouse USB',15,'baik',NULL),
(3,2,'ALT-003','RTR','ALT-003',NULL,'Router MikroTik',5,'baik',NULL),
(4,2,'ALT-004','SWT','ALT-004',NULL,'Switch 8 Port',6,'baik',NULL),
(5,2,'ALT-005','TLS','ALT-005',NULL,'Crimping Tool',8,'baik',NULL),
(6,3,'ALT-006','MTR','ALT-006',NULL,'Multimeter Digital',6,'baik',NULL),
(7,3,'ALT-007','TLS','ALT-007',NULL,'Solder Set',5,'rusak ringan',NULL),
(8,4,'ALT-008','PRJ','ALT-008',NULL,'Proyektor',3,'baik',NULL),
(9,1,'ALT-009','KBD','ALT-009',NULL,'Keyboard USB',12,'baik',NULL),
(10,3,'ALT-010','ALT','ALT-010',NULL,'cas',0,'baik',NULL);
/*!40000 ALTER TABLE `alat` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_alat_bi_barcode
BEFORE INSERT ON alat
FOR EACH ROW
BEGIN
    IF NEW.barcode IS NULL OR NEW.barcode = '' THEN
        SET NEW.barcode = NEW.kode_alat;
    END IF;
END 
*/;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_alat_bu_cek_stok
BEFORE UPDATE ON alat
FOR EACH ROW
BEGIN
    IF NEW.stok < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Stok alat tidak boleh negatif';
    END IF;
END 
*/;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `alat_unit`
--

DROP TABLE IF EXISTS `alat_unit`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `alat_unit` (
  `id_unit` int(11) NOT NULL AUTO_INCREMENT,
  `id_alat` int(11) NOT NULL,
  `id_kelompok` int(11) DEFAULT NULL,
  `kode_aset` varchar(20) NOT NULL,
  `kode_prefix` varchar(3) NOT NULL,
  `nomor_urut` int(10) unsigned NOT NULL,
  `nomor_seri` varchar(100) DEFAULT NULL,
  `tahun_perolehan` year(4) DEFAULT NULL,
  `lokasi` varchar(150) DEFAULT NULL,
  `kondisi` enum('baik','rusak ringan','rusak berat') NOT NULL DEFAULT 'baik',
  `status` enum('tersedia','dipinjam','perawatan','hilang','dihapus') NOT NULL DEFAULT 'tersedia',
  `foto` varchar(255) DEFAULT NULL,
  `keterangan` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id_unit`),
  UNIQUE KEY `kode_aset` (`kode_aset`),
  UNIQUE KEY `uq_prefix_nomor` (`kode_prefix`,`nomor_urut`),
  KEY `idx_unit_alat` (`id_alat`),
  KEY `idx_unit_kelompok` (`id_kelompok`),
  KEY `idx_unit_status` (`status`),
  KEY `idx_unit_nomor_seri` (`nomor_seri`),
  CONSTRAINT `fk_unit_alat` FOREIGN KEY (`id_alat`) REFERENCES `alat` (`id_alat`) ON UPDATE CASCADE,
  CONSTRAINT `fk_unit_kelompok` FOREIGN KEY (`id_kelompok`) REFERENCES `kelompok_alat` (`id_kelompok`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=128 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `alat_unit`
--

LOCK TABLES `alat_unit` WRITE;
/*!40000 ALTER TABLE `alat_unit` DISABLE KEYS */;
INSERT INTO `alat_unit` VALUES
(1,1,NULL,'LPT-0001','LPT',1,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(2,1,NULL,'LPT-0002','LPT',2,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(3,1,NULL,'LPT-0003','LPT',3,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(4,1,NULL,'LPT-0004','LPT',4,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(5,1,NULL,'LPT-0005','LPT',5,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(6,1,NULL,'LPT-0006','LPT',6,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(7,1,NULL,'LPT-0007','LPT',7,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(8,1,NULL,'LPT-0008','LPT',8,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(9,1,NULL,'LPT-0009','LPT',9,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(10,1,NULL,'LPT-0010','LPT',10,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(11,2,NULL,'MSE-0001','MSE',1,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(12,2,NULL,'MSE-0002','MSE',2,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(13,2,NULL,'MSE-0003','MSE',3,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(14,2,NULL,'MSE-0004','MSE',4,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(15,2,NULL,'MSE-0005','MSE',5,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(16,2,NULL,'MSE-0006','MSE',6,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(17,2,NULL,'MSE-0007','MSE',7,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(18,2,NULL,'MSE-0008','MSE',8,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(19,2,NULL,'MSE-0009','MSE',9,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(20,2,NULL,'MSE-0010','MSE',10,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(21,2,NULL,'MSE-0011','MSE',11,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(22,2,NULL,'MSE-0012','MSE',12,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(23,2,NULL,'MSE-0013','MSE',13,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(24,2,NULL,'MSE-0014','MSE',14,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(25,2,NULL,'MSE-0015','MSE',15,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(26,3,NULL,'RTR-0001','RTR',1,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(27,3,NULL,'RTR-0002','RTR',2,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(28,3,NULL,'RTR-0003','RTR',3,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(29,3,NULL,'RTR-0004','RTR',4,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(30,3,NULL,'RTR-0005','RTR',5,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(31,4,NULL,'SWT-0001','SWT',1,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(32,4,NULL,'SWT-0002','SWT',2,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(33,4,NULL,'SWT-0003','SWT',3,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(34,4,NULL,'SWT-0004','SWT',4,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(35,4,NULL,'SWT-0005','SWT',5,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(36,4,NULL,'SWT-0006','SWT',6,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(37,5,NULL,'TLS-0001','TLS',1,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(38,5,NULL,'TLS-0002','TLS',2,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(39,5,NULL,'TLS-0003','TLS',3,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(40,5,NULL,'TLS-0004','TLS',4,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(41,5,NULL,'TLS-0005','TLS',5,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(42,5,NULL,'TLS-0006','TLS',6,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(43,5,NULL,'TLS-0007','TLS',7,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(44,5,NULL,'TLS-0008','TLS',8,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(45,6,NULL,'MTR-0001','MTR',1,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(46,6,NULL,'MTR-0002','MTR',2,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(47,6,NULL,'MTR-0003','MTR',3,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(48,6,NULL,'MTR-0004','MTR',4,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(49,6,NULL,'MTR-0005','MTR',5,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(50,6,NULL,'MTR-0006','MTR',6,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(51,7,NULL,'TLS-0009','TLS',9,NULL,NULL,NULL,'rusak ringan','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(52,7,NULL,'TLS-0010','TLS',10,NULL,NULL,NULL,'rusak ringan','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(53,7,NULL,'TLS-0011','TLS',11,NULL,NULL,NULL,'rusak ringan','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(54,7,NULL,'TLS-0012','TLS',12,NULL,NULL,NULL,'rusak ringan','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(55,7,NULL,'TLS-0013','TLS',13,NULL,NULL,NULL,'rusak ringan','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(56,8,NULL,'PRJ-0001','PRJ',1,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(57,8,NULL,'PRJ-0002','PRJ',2,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(58,8,NULL,'PRJ-0003','PRJ',3,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(59,9,NULL,'KBD-0001','KBD',1,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(60,9,NULL,'KBD-0002','KBD',2,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(61,9,NULL,'KBD-0003','KBD',3,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(62,9,NULL,'KBD-0004','KBD',4,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(63,9,NULL,'KBD-0005','KBD',5,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(64,9,NULL,'KBD-0006','KBD',6,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(65,9,NULL,'KBD-0007','KBD',7,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(66,9,NULL,'KBD-0008','KBD',8,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(67,9,NULL,'KBD-0009','KBD',9,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(68,9,NULL,'KBD-0010','KBD',10,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(69,9,NULL,'KBD-0011','KBD',11,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL),
(70,9,NULL,'KBD-0012','KBD',12,NULL,NULL,NULL,'baik','tersedia',NULL,NULL,'2026-12-02 00:13:14','2026-12-02 00:13:14',NULL);
/*!40000 ALTER TABLE `alat_unit` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `detail_peminjaman`
--

DROP TABLE IF EXISTS `detail_peminjaman`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `detail_peminjaman` (
  `id_detail` int(11) NOT NULL AUTO_INCREMENT,
  `id_peminjaman` int(11) NOT NULL,
  `id_unit` int(11) NOT NULL,
  `kondisi_keluar` enum('baik','rusak ringan','rusak berat') NOT NULL DEFAULT 'baik',
  `kondisi_kembali` enum('baik','rusak ringan','rusak berat') DEFAULT NULL,
  `catatan` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_detail`),
  UNIQUE KEY `uq_peminjaman_unit` (`id_peminjaman`,`id_unit`),
  KEY `idx_detail_unit` (`id_unit`),
  CONSTRAINT `fk_detail_peminjaman` FOREIGN KEY (`id_peminjaman`) REFERENCES `peminjaman` (`id_peminjaman`) ON UPDATE CASCADE,
  CONSTRAINT `fk_detail_unit` FOREIGN KEY (`id_unit`) REFERENCES `alat_unit` (`id_unit`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `detail_peminjaman`
--

LOCK TABLES `detail_peminjaman` WRITE;
/*!40000 ALTER TABLE `detail_peminjaman` DISABLE KEYS */;
/*!40000 ALTER TABLE `detail_peminjaman` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `kategori`
--

DROP TABLE IF EXISTS `kategori`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `kategori` (
  `id_kategori` int(11) NOT NULL AUTO_INCREMENT,
  `nama_kategori` varchar(50) NOT NULL,
  `deskripsi` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id_kategori`),
  UNIQUE KEY `nama_kategori` (`nama_kategori`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `kategori`
--

LOCK TABLES `kategori` WRITE;
/*!40000 ALTER TABLE `kategori` DISABLE KEYS */;
INSERT INTO `kategori` VALUES
(1,'Komputer',NULL),
(2,'Jaringan',NULL),
(3,'Elektronika',NULL),
(4,'Presentasi',NULL);
/*!40000 ALTER TABLE `kategori` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `kelompok_alat`
--

DROP TABLE IF EXISTS `kelompok_alat`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `kelompok_alat` (
  `id_kelompok` int(11) NOT NULL AUTO_INCREMENT,
  `kode_kelompok` varchar(30) NOT NULL,
  `nama_kelompok` varchar(100) NOT NULL,
  `lokasi` varchar(150) DEFAULT NULL,
  `keterangan` varchar(255) DEFAULT NULL,
  `status` enum('aktif','nonaktif') NOT NULL DEFAULT 'aktif',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_kelompok`),
  UNIQUE KEY `kode_kelompok` (`kode_kelompok`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `kelompok_alat`
--

LOCK TABLES `kelompok_alat` WRITE;
/*!40000 ALTER TABLE `kelompok_alat` DISABLE KEYS */;
/*!40000 ALTER TABLE `kelompok_alat` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `kode_aset_counter`
--

DROP TABLE IF EXISTS `kode_aset_counter`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `kode_aset_counter` (
  `kode_prefix` varchar(3) NOT NULL,
  `nomor_terakhir` int(10) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`kode_prefix`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `kode_aset_counter`
--

LOCK TABLES `kode_aset_counter` WRITE;
/*!40000 ALTER TABLE `kode_aset_counter` DISABLE KEYS */;
INSERT INTO `kode_aset_counter` VALUES
('KBD',12),
('LPT',10),
('MON',0),
('MSE',15),
('MTR',6),
('PC',0),
('PRJ',3),
('RTR',5),
('SWT',6),
('TLS',13);
/*!40000 ALTER TABLE `kode_aset_counter` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `log_aktivitas`
--

DROP TABLE IF EXISTS `log_aktivitas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `log_aktivitas` (
  `id_log` int(11) NOT NULL AUTO_INCREMENT,
  `id_user` int(11) DEFAULT NULL,
  `aktivitas` varchar(100) NOT NULL,
  `keterangan` text DEFAULT NULL,
  `waktu` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_log`),
  KEY `fk_log_user` (`id_user`),
  KEY `idx_log_waktu` (`waktu`),
  CONSTRAINT `fk_log_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `log_aktivitas`
--

LOCK TABLES `log_aktivitas` WRITE;
/*!40000 ALTER TABLE `log_aktivitas` DISABLE KEYS */;
INSERT INTO `log_aktivitas` VALUES
(1,4,'PENGAJUAN PEMINJAMAN','ID peminjaman: 1, jumlah: 2','2026-11-30 02:47:40'),
(2,2,'STATUS DISETUJUI','Status berubah dari menunggu menjadi disetujui','2026-11-30 02:47:45'),
(3,2,'STATUS DIKEMBALIKAN','Status berubah dari disetujui menjadi dikembalikan','2026-11-30 02:48:47'),
(4,3,'PENGAJUAN PEMINJAMAN','ID peminjaman: 2, jumlah: 5','2026-11-30 02:50:30'),
(5,2,'STATUS DITOLAK','Status berubah dari menunggu menjadi ditolak','2026-11-30 02:50:38'),
(6,3,'PENGAJUAN PEMINJAMAN','ID peminjaman: 3, jumlah: 1','2026-11-30 02:52:29'),
(7,3,'PENGAJUAN PEMINJAMAN','ID peminjaman: 4, jumlah: 1','2026-11-30 02:52:33'),
(8,3,'PENGAJUAN PEMINJAMAN','ID peminjaman: 5, jumlah: 1','2026-11-30 02:52:37'),
(9,1,'Login','Berhasil login ke sistem','2026-11-30 06:05:14'),
(10,1,'Login','Berhasil login ke sistem','2026-11-30 06:06:26'),
(11,1,'Login','Berhasil login ke sistem','2026-12-02 00:19:45'),
(12,2,'Login','Berhasil login ke sistem','2026-12-02 00:53:20'),
(13,3,'Login','Berhasil login ke sistem','2026-12-02 00:53:35'),
(14,1,'Login','Berhasil login ke sistem','2026-12-02 00:53:49'),
(15,1,'Tambah model alat','cas (ALT-010)','2026-12-02 01:24:23'),
(16,1,'Login','Berhasil login ke sistem','2026-12-02 01:35:00'),
(17,1,'Login','Berhasil login ke sistem','2026-12-02 01:40:51'),
(18,1,'Login','Berhasil login ke sistem','2026-12-02 01:41:48'),
(19,1,'Login','Berhasil login ke sistem','2026-12-02 02:10:45'),
(20,1,'Login','Berhasil login ke sistem','2026-12-02 02:12:28'),
(21,1,'Login','Berhasil login ke sistem','2026-12-02 02:34:44'),
(22,1,'Login','Berhasil login ke sistem','2026-12-02 02:43:18'),
(23,1,'Login','Berhasil login ke sistem','2026-12-02 03:25:10'),
(24,1,'Backup Database','Mengunduh backup database beserta routine dan trigger','2026-12-02 03:25:36'),
(25,1,'Ubah Alat','Mengubah data alat ID 10','2026-12-02 03:26:08'),
(26,1,'STATUS DISETUJUI','Status berubah dari menunggu menjadi disetujui','2026-12-02 03:26:15'),
(27,1,'Setujui Peminjaman','Peminjaman ID 5 disetujui','2026-12-02 03:26:15'),
(28,1,'STATUS DIKEMBALIKAN','Status berubah dari disetujui menjadi dikembalikan','2026-12-02 03:26:20'),
(29,1,'Proses Pengembalian','Peminjaman ID 5 dikembalikan, kondisi baik','2026-12-02 03:26:20'),
(30,2,'Login','Berhasil login ke sistem','2026-12-02 03:26:45'),
(31,3,'Login','Berhasil login ke sistem','2026-12-02 03:30:39'),
(32,2,'Login','Berhasil login ke sistem','2026-12-02 03:30:51'),
(33,1,'Login','Berhasil login ke sistem','2026-12-02 03:31:57');
/*!40000 ALTER TABLE `log_aktivitas` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `peminjaman`
--

DROP TABLE IF EXISTS `peminjaman`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `peminjaman` (
  `id_peminjaman` int(11) NOT NULL AUTO_INCREMENT,
  `id_user` int(11) NOT NULL,
  `id_alat` int(11) NOT NULL,
  `id_petugas` int(11) DEFAULT NULL,
  `jumlah` int(11) NOT NULL DEFAULT 1,
  `tgl_pengajuan` datetime NOT NULL DEFAULT current_timestamp(),
  `tgl_pinjam` date NOT NULL,
  `tgl_kembali_rencana` date NOT NULL,
  `status` enum('menunggu','disetujui','ditolak','dikembalikan') NOT NULL DEFAULT 'menunggu',
  `catatan` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id_peminjaman`),
  KEY `fk_pinjam_user` (`id_user`),
  KEY `fk_pinjam_alat` (`id_alat`),
  KEY `fk_pinjam_petugas` (`id_petugas`),
  KEY `idx_peminjaman_status` (`status`),
  CONSTRAINT `fk_pinjam_alat` FOREIGN KEY (`id_alat`) REFERENCES `alat` (`id_alat`) ON UPDATE CASCADE,
  CONSTRAINT `fk_pinjam_petugas` FOREIGN KEY (`id_petugas`) REFERENCES `users` (`id_user`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_pinjam_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON UPDATE CASCADE,
  CONSTRAINT `chk_pinjam_jumlah` CHECK (`jumlah` > 0),
  CONSTRAINT `chk_pinjam_tanggal` CHECK (`tgl_kembali_rencana` >= `tgl_pinjam`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `peminjaman`
--

LOCK TABLES `peminjaman` WRITE;
/*!40000 ALTER TABLE `peminjaman` DISABLE KEYS */;
INSERT INTO `peminjaman` VALUES
(1,4,3,2,2,'2026-11-30 09:47:40','2026-11-30','2026-12-02','dikembalikan',NULL),
(2,3,8,2,5,'2026-11-30 09:50:30','2026-11-30','2026-12-02','ditolak','Stok tidak mencukupi'),
(3,3,1,NULL,1,'2026-11-30 09:52:29','2026-11-30','2026-12-02','menunggu',NULL),
(4,3,2,NULL,1,'2026-11-30 09:52:33','2026-11-30','2026-12-02','menunggu',NULL),
(5,3,4,1,1,'2026-11-30 09:52:37','2026-11-30','2026-12-02','dikembalikan',NULL);
/*!40000 ALTER TABLE `peminjaman` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_peminjaman_ai_log
AFTER INSERT ON peminjaman
FOR EACH ROW
BEGIN
    INSERT INTO log_aktivitas
    (id_user, aktivitas, keterangan)
    VALUES (
        NEW.id_user,
        'PENGAJUAN PEMINJAMAN',
        CONCAT('ID peminjaman: ', NEW.id_peminjaman,
               ', jumlah: ', NEW.jumlah)
    );
END 
*/;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_peminjaman_au_log
AFTER UPDATE ON peminjaman
FOR EACH ROW
BEGIN
    IF OLD.status <> NEW.status THEN
        INSERT INTO log_aktivitas
        (id_user, aktivitas, keterangan)
        VALUES (
            COALESCE(NEW.id_petugas, NEW.id_user),
            CONCAT('STATUS ', UPPER(NEW.status)),
            CONCAT('Status berubah dari ',
                   OLD.status, ' menjadi ', NEW.status)
        );
    END IF;
END 
*/;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `pengembalian`
--

DROP TABLE IF EXISTS `pengembalian`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `pengembalian` (
  `id_pengembalian` int(11) NOT NULL AUTO_INCREMENT,
  `id_peminjaman` int(11) NOT NULL,
  `id_petugas` int(11) NOT NULL,
  `tgl_kembali` date NOT NULL,
  `kondisi_kembali` enum('baik','rusak ringan','rusak berat') NOT NULL DEFAULT 'baik',
  `hari_terlambat` int(11) NOT NULL DEFAULT 0,
  `denda` decimal(10,2) NOT NULL DEFAULT 0.00,
  `catatan` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id_pengembalian`),
  UNIQUE KEY `id_peminjaman` (`id_peminjaman`),
  KEY `fk_kembali_petugas` (`id_petugas`),
  CONSTRAINT `fk_kembali_petugas` FOREIGN KEY (`id_petugas`) REFERENCES `users` (`id_user`) ON UPDATE CASCADE,
  CONSTRAINT `fk_kembali_pinjam` FOREIGN KEY (`id_peminjaman`) REFERENCES `peminjaman` (`id_peminjaman`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pengembalian`
--

LOCK TABLES `pengembalian` WRITE;
/*!40000 ALTER TABLE `pengembalian` DISABLE KEYS */;
INSERT INTO `pengembalian` VALUES
(1,1,2,'2026-12-06','baik',4,16000.00,NULL),
(2,5,1,'2026-12-02','baik',0,0.00,NULL);
/*!40000 ALTER TABLE `pengembalian` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_pengembalian_ai
AFTER INSERT ON pengembalian
FOR EACH ROW
BEGIN
    DECLARE v_id_alat INT;
    DECLARE v_jumlah INT;

    SELECT id_alat, jumlah
    INTO v_id_alat, v_jumlah
    FROM peminjaman
    WHERE id_peminjaman = NEW.id_peminjaman;

    UPDATE alat
    SET stok = stok + v_jumlah
    WHERE id_alat = v_id_alat;

    UPDATE peminjaman
    SET status = 'dikembalikan'
    WHERE id_peminjaman = NEW.id_peminjaman;
END 
*/;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `riwayat_lokasi_alat`
--

DROP TABLE IF EXISTS `riwayat_lokasi_alat`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `riwayat_lokasi_alat` (
  `id_riwayat` int(11) NOT NULL AUTO_INCREMENT,
  `id_unit` int(11) NOT NULL,
  `lokasi_sebelumnya` varchar(150) DEFAULT NULL,
  `lokasi_baru` varchar(150) NOT NULL,
  `id_petugas` int(11) DEFAULT NULL,
  `tanggal_perubahan` timestamp NULL DEFAULT current_timestamp(),
  `keterangan` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id_riwayat`),
  KEY `idx_riwayat_unit` (`id_unit`),
  KEY `fk_riwayat_petugas` (`id_petugas`),
  CONSTRAINT `fk_riwayat_petugas` FOREIGN KEY (`id_petugas`) REFERENCES `users` (`id_user`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_riwayat_unit` FOREIGN KEY (`id_unit`) REFERENCES `alat_unit` (`id_unit`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `riwayat_lokasi_alat`
--

LOCK TABLES `riwayat_lokasi_alat` WRITE;
/*!40000 ALTER TABLE `riwayat_lokasi_alat` DISABLE KEYS */;
/*!40000 ALTER TABLE `riwayat_lokasi_alat` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id_user` int(11) NOT NULL AUTO_INCREMENT,
  `nama_lengkap` varchar(100) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` enum('admin','petugas','peminjam') NOT NULL DEFAULT 'peminjam',
  `no_telp` varchar(15) DEFAULT NULL,
  `status` enum('aktif','nonaktif') NOT NULL DEFAULT 'aktif',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_user`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES
(1,'Administrator','admin','240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9','admin','081200000001','aktif','2026-11-30 02:42:44'),
(2,'Budi Petugas','petugas1','2dad904f71aa0dcf6ea1addaa084a5865ffe448e4d3f900668e1cc7e7b6153d7','petugas','081200000002','aktif','2026-11-30 02:42:44'),
(3,'Siti Aminah','siswa1','ca82d8a67832679fdc39c9156f087e31236b833ee7371eb3d6e081aeb90016c9','peminjam','081200000003','aktif','2026-11-30 02:42:44'),
(4,'Andi Pratama','siswa2','ca82d8a67832679fdc39c9156f087e31236b833ee7371eb3d6e081aeb90016c9','peminjam','081200000004','aktif','2026-11-30 02:42:44');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary table structure for view `v_inventaris_alat`
--

DROP TABLE IF EXISTS `v_inventaris_alat`;
/*!50001 DROP VIEW IF EXISTS `v_inventaris_alat`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
/*!50001 CREATE VIEW `v_inventaris_alat` AS SELECT
 NULL AS `id_alat`,
 NULL AS `kode_alat`,
 NULL AS `barcode`,
 NULL AS `nama_alat`,
 NULL AS `nama_kategori`,
 NULL AS `kondisi`,
 NULL AS `stok_tersedia`,
 NULL AS `sedang_dipinjam`,
 NULL AS `total_aset` */;
SET character_set_client = @saved_cs_client;

--
-- Temporary table structure for view `vw_laporan_peminjaman`
--

DROP TABLE IF EXISTS `vw_laporan_peminjaman`;
/*!50001 DROP VIEW IF EXISTS `vw_laporan_peminjaman`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
/*!50001 CREATE VIEW `vw_laporan_peminjaman` AS SELECT
 NULL AS `id_peminjaman`,
 NULL AS `nama_peminjam`,
 NULL AS `nama_alat`,
 NULL AS `jumlah`,
 NULL AS `tgl_pinjam`,
 NULL AS `tgl_kembali_rencana`,
 NULL AS `status` */;
SET character_set_client = @saved_cs_client;

--
-- Dumping events for database 'db_peminjaman_alat'
--

--
-- Dumping routines for database 'db_peminjaman_alat'
--
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `fn_hitung_denda` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_hitung_denda`(p_rencana DATE,
    p_kembali DATE,
    p_jumlah INT
) RETURNS decimal(10,2)
    DETERMINISTIC
BEGIN
    DECLARE v_hari INT;

    SET v_hari = DATEDIFF(p_kembali, p_rencana);

    IF v_hari > 0 THEN
        RETURN v_hari * p_jumlah * 2000;
    ELSE
        RETURN 0;
    END IF;
END
;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `fn_pinjam_aktif` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_pinjam_aktif`(p_id_user INT
) RETURNS int(11)
    READS SQL DATA
BEGIN
    DECLARE v_total INT;

    SELECT COUNT(*)
    INTO v_total
    FROM peminjaman
    WHERE id_user = p_id_user
    AND status IN ('menunggu', 'disetujui');

    RETURN v_total;
END
;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_ajukan_peminjaman` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_ajukan_peminjaman`(
    IN p_id_user INT,
    IN p_id_alat INT,
    IN p_jumlah INT,
    IN p_tgl_pinjam DATE,
    IN p_tgl_kembali DATE
)
BEGIN
    IF fn_pinjam_aktif(p_id_user) >= 3 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Maksimal 3 peminjaman aktif';
    ELSE
        INSERT INTO peminjaman
        (id_user, id_alat, jumlah, tgl_pinjam, tgl_kembali_rencana)
        VALUES
        (p_id_user, p_id_alat, p_jumlah, p_tgl_pinjam, p_tgl_kembali);

        SELECT LAST_INSERT_ID() AS id_peminjaman;
    END IF;
END
;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_proses_pengembalian` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_proses_pengembalian`(
    IN p_id_peminjaman INT,
    IN p_id_petugas INT,
    IN p_tgl_kembali DATE,
    IN p_kondisi VARCHAR(20)
)
main: BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_rencana DATE;
    DECLARE v_jumlah INT;
    DECLARE v_hari INT;
    DECLARE v_denda DECIMAL(10,2);
    DECLARE v_found INT DEFAULT 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_found = 0;

    START TRANSACTION;

    SELECT status, tgl_kembali_rencana, jumlah
    INTO v_status, v_rencana, v_jumlah
    FROM peminjaman
    WHERE id_peminjaman = p_id_peminjaman
    FOR UPDATE;

    IF v_found = 0 OR v_status <> 'disetujui' THEN
        ROLLBACK;
        SELECT 'GAGAL: Peminjaman tidak ditemukan atau belum disetujui' AS pesan;
        LEAVE main;
    END IF;

    SET v_hari = GREATEST(DATEDIFF(p_tgl_kembali, v_rencana), 0);

    SET v_denda = fn_hitung_denda(
        v_rencana,
        p_tgl_kembali,
        v_jumlah
    );

    INSERT INTO pengembalian (
        id_peminjaman,
        id_petugas,
        tgl_kembali,
        kondisi_kembali,
        hari_terlambat,
        denda
    )
    VALUES (
        p_id_peminjaman,
        p_id_petugas,
        p_tgl_kembali,
        p_kondisi,
        v_hari,
        v_denda
    );

    COMMIT;

    SELECT 'BERHASIL DIKEMBALIKAN' AS pesan,
           v_hari AS hari_terlambat,
           v_denda AS denda;
END
;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_setujui_peminjaman` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_setujui_peminjaman`(
    IN p_id_peminjaman INT,
    IN p_id_petugas INT
)
main: BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_id_alat INT;
    DECLARE v_jumlah INT;
    DECLARE v_stok INT;
    DECLARE v_found INT DEFAULT 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_found = 0;

    START TRANSACTION;

    SELECT status, id_alat, jumlah
    INTO v_status, v_id_alat, v_jumlah
    FROM peminjaman
    WHERE id_peminjaman = p_id_peminjaman
    FOR UPDATE;

    IF v_found = 0 THEN
        ROLLBACK;
        SELECT 'GAGAL: Peminjaman tidak ditemukan' AS pesan;
        LEAVE main;
    END IF;

    IF v_status <> 'menunggu' THEN
        ROLLBACK;
        SELECT 'GAGAL: Status bukan menunggu' AS pesan;
        LEAVE main;
    END IF;

    SET v_found = 1;

    SELECT stok INTO v_stok
    FROM alat
    WHERE id_alat = v_id_alat
    FOR UPDATE;

    IF v_found = 0 OR v_stok < v_jumlah THEN
        ROLLBACK;
        SELECT 'GAGAL: Stok tidak mencukupi' AS pesan;
        LEAVE main;
    END IF;

    UPDATE alat
    SET stok = stok - v_jumlah
    WHERE id_alat = v_id_alat;

    UPDATE peminjaman
    SET status = 'disetujui',
        id_petugas = p_id_petugas
    WHERE id_peminjaman = p_id_peminjaman;

    COMMIT;

    SELECT 'BERHASIL DISETUJUI' AS pesan;
END
;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_tolak_peminjaman` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_tolak_peminjaman`(
    IN p_id_peminjaman INT,
    IN p_id_petugas INT,
    IN p_catatan VARCHAR(255)
)
BEGIN
    UPDATE peminjaman
    SET status = 'ditolak',
        id_petugas = p_id_petugas,
        catatan = p_catatan
    WHERE id_peminjaman = p_id_peminjaman
    AND status = 'menunggu';

    IF ROW_COUNT() > 0 THEN
        SELECT 'BERHASIL DITOLAK' AS pesan;
    ELSE
        SELECT 'GAGAL: Peminjaman tidak ditemukan atau bukan menunggu' AS pesan;
    END IF;
END
;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Final view structure for view `v_inventaris_alat`
--

/*!50001 DROP VIEW IF EXISTS `v_inventaris_alat`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_inventaris_alat` AS select `a`.`id_alat` AS `id_alat`,`a`.`kode_alat` AS `kode_alat`,`a`.`barcode` AS `barcode`,`a`.`nama_alat` AS `nama_alat`,`k`.`nama_kategori` AS `nama_kategori`,`a`.`kondisi` AS `kondisi`,`a`.`stok` AS `stok_tersedia`,coalesce(sum(case when `p`.`status` = 'disetujui' then `p`.`jumlah` else 0 end),0) AS `sedang_dipinjam`,`a`.`stok` + coalesce(sum(case when `p`.`status` = 'disetujui' then `p`.`jumlah` else 0 end),0) AS `total_aset` from ((`alat` `a` join `kategori` `k` on(`a`.`id_kategori` = `k`.`id_kategori`)) left join `peminjaman` `p` on(`a`.`id_alat` = `p`.`id_alat`)) group by `a`.`id_alat`,`a`.`kode_alat`,`a`.`barcode`,`a`.`nama_alat`,`k`.`nama_kategori`,`a`.`kondisi`,`a`.`stok` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_laporan_peminjaman`
--

/*!50001 DROP VIEW IF EXISTS `vw_laporan_peminjaman`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_laporan_peminjaman` AS select `p`.`id_peminjaman` AS `id_peminjaman`,`u`.`nama_lengkap` AS `nama_peminjam`,`a`.`nama_alat` AS `nama_alat`,`p`.`jumlah` AS `jumlah`,`p`.`tgl_pinjam` AS `tgl_pinjam`,`p`.`tgl_kembali_rencana` AS `tgl_kembali_rencana`,`p`.`status` AS `status` from ((`peminjaman` `p` join `users` `u` on(`p`.`id_user` = `u`.`id_user`)) join `alat` `a` on(`p`.`id_alat` = `a`.`id_alat`)) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-02 10:55:32
