-- MySQL dump 10.13  Distrib 8.0.44, for Win64 (x86_64)
--
-- Host: localhost    Database: chattrix_db
-- ------------------------------------------------------
-- Server version	8.0.44

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `admin_sessions`
--

DROP TABLE IF EXISTS `admin_sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `admin_sessions` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `admin_id` int unsigned NOT NULL,
  `token_hash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ip_address` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_agent` text COLLATE utf8mb4_unicode_ci,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `expires_at` datetime NOT NULL,
  `revoked_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_admin_sessions_admin` (`admin_id`),
  CONSTRAINT `fk_admin_sessions_admin` FOREIGN KEY (`admin_id`) REFERENCES `admin_users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `admin_sessions`
--

LOCK TABLES `admin_sessions` WRITE;
/*!40000 ALTER TABLE `admin_sessions` DISABLE KEYS */;
/*!40000 ALTER TABLE `admin_sessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `admin_users`
--

DROP TABLE IF EXISTS `admin_users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `admin_users` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int unsigned NOT NULL,
  `permission_level` enum('SUPERADMIN','MODERATOR','SUPPORT') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'SUPERADMIN',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_id` (`user_id`),
  CONSTRAINT `fk_admin_users_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `admin_users`
--

LOCK TABLES `admin_users` WRITE;
/*!40000 ALTER TABLE `admin_users` DISABLE KEYS */;
/*!40000 ALTER TABLE `admin_users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `blocked_users`
--

DROP TABLE IF EXISTS `blocked_users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `blocked_users` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `blocker_id` int unsigned NOT NULL,
  `blocked_user_id` int unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_blocker_blocked` (`blocker_id`,`blocked_user_id`),
  KEY `fk_blocked_blocked_user` (`blocked_user_id`),
  CONSTRAINT `fk_blocked_blocked_user` FOREIGN KEY (`blocked_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_blocked_blocker` FOREIGN KEY (`blocker_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `blocked_users`
--

LOCK TABLES `blocked_users` WRITE;
/*!40000 ALTER TABLE `blocked_users` DISABLE KEYS */;
/*!40000 ALTER TABLE `blocked_users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `call_participants`
--

DROP TABLE IF EXISTS `call_participants`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `call_participants` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `call_id` int unsigned NOT NULL,
  `user_id` int unsigned NOT NULL,
  `joined_at` datetime DEFAULT NULL,
  `left_at` datetime DEFAULT NULL,
  `status` enum('INVITED','RINGING','ACCEPTED','DECLINED','LEFT','MISSED','BUSY','CANCELLED','TIMEOUT') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'INVITED',
  PRIMARY KEY (`id`),
  KEY `fk_call_part_call` (`call_id`),
  KEY `idx_call_part_user` (`user_id`),
  CONSTRAINT `fk_call_part_call` FOREIGN KEY (`call_id`) REFERENCES `calls` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_call_part_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=47 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `call_participants`
--

LOCK TABLES `call_participants` WRITE;
/*!40000 ALTER TABLE `call_participants` DISABLE KEYS */;
INSERT INTO `call_participants` VALUES (36,18,9,NULL,NULL,'RINGING'),(44,22,9,NULL,NULL,'RINGING');
/*!40000 ALTER TABLE `call_participants` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `calls`
--

DROP TABLE IF EXISTS `calls`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `calls` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `uuid` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `caller_id` int unsigned NOT NULL,
  `call_type` enum('VOICE','VIDEO') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'VOICE',
  `status` enum('CALLING','RINGING','ACCEPTED','CONNECTED','ENDED','MISSED','REJECTED','BUSY','CANCELLED','FAILED','TIMEOUT') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'CALLING',
  `started_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `answered_at` datetime DEFAULT NULL,
  `ended_at` datetime DEFAULT NULL,
  `duration` int unsigned NOT NULL DEFAULT '0',
  `end_reason` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uuid` (`uuid`),
  KEY `idx_calls_uuid` (`uuid`),
  KEY `idx_calls_caller` (`caller_id`),
  KEY `idx_calls_status` (`status`),
  KEY `idx_calls_created` (`created_at`),
  CONSTRAINT `fk_calls_caller` FOREIGN KEY (`caller_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `calls`
--

LOCK TABLES `calls` WRITE;
/*!40000 ALTER TABLE `calls` DISABLE KEYS */;
INSERT INTO `calls` VALUES (1,'ede13265-8908-480c-96c8-4539731a3c21',3,'VOICE','ENDED','2026-09-06 11:45:10',NULL,'2026-09-06 11:45:17',0,NULL,'2026-09-06 11:45:10'),(2,'32d984fc-a07d-4cb6-bc13-897b8e74f6bd',3,'VIDEO','ENDED','2026-09-06 11:45:18',NULL,'2026-09-06 11:45:28',0,NULL,'2026-09-06 11:45:18'),(3,'687f85f9-91a4-4c6f-807d-7342d988f5e5',3,'VIDEO','ENDED','2026-09-06 11:49:46',NULL,'2026-09-06 11:49:49',0,NULL,'2026-09-06 11:49:46'),(4,'1d2e3431-2ae8-4d3f-9c88-2460e3ba601c',3,'VOICE','ENDED','2026-09-11 16:02:58',NULL,'2026-09-11 16:03:04',0,NULL,'2026-09-11 16:02:58'),(5,'d3ce093e-2103-4fd7-8ce4-c68cc5d79ddc',3,'VIDEO','ENDED','2026-09-11 16:03:10',NULL,'2026-09-11 16:03:15',0,NULL,'2026-09-11 16:03:10'),(6,'57789611-94ca-48cc-8673-e5ccbd6c925e',3,'VIDEO','ENDED','2026-09-11 16:03:38',NULL,'2026-09-11 16:03:41',0,NULL,'2026-09-11 16:03:38'),(7,'cfe7c280-245b-4f44-bfd9-f2c13ca49ce4',3,'VIDEO','ENDED','2026-09-11 16:03:38',NULL,'2026-09-11 16:03:40',0,NULL,'2026-09-11 16:03:38'),(8,'28553704-384e-4e9a-9397-caf617f28c7f',3,'VOICE','ENDED','2026-09-12 10:27:16',NULL,'2026-09-12 10:27:17',0,NULL,'2026-09-12 10:27:16'),(9,'624a0f9e-26f9-46fe-995a-7ac31771d8b4',3,'VIDEO','ENDED','2026-09-18 15:41:57',NULL,'2026-09-18 15:42:03',0,NULL,'2026-09-18 15:41:57'),(10,'2a40b8c5-5790-4b6e-869b-ca377584c702',6,'VIDEO','ENDED','2026-09-30 14:48:19',NULL,'2026-09-30 14:48:20',0,NULL,'2026-09-30 14:48:19'),(11,'ec2f1569-30e3-46d1-98bc-0472ce022768',6,'VOICE','ENDED','2026-09-30 14:48:21',NULL,'2026-09-30 14:48:22',0,NULL,'2026-09-30 14:48:21'),(12,'6dfbb4aa-388f-464d-bb4c-d36a305956ee',3,'VIDEO','ENDED','2026-10-01 14:37:35',NULL,'2026-10-01 14:37:51',0,NULL,'2026-10-01 14:37:35'),(13,'b328993b-43a9-416f-8de2-b0548d9ecb53',3,'VIDEO','ENDED','2026-10-06 14:04:55',NULL,'2026-10-06 14:05:02',0,NULL,'2026-10-06 14:04:55'),(14,'905cc1df-c252-42dc-a0d2-878213458ab7',3,'VIDEO','ENDED','2026-10-06 14:10:58',NULL,'2026-10-06 14:11:11',0,NULL,'2026-10-06 14:10:58'),(15,'60ed8f99-9ea6-4e60-b4d6-2fae2ca5649f',3,'VIDEO','ENDED','2026-10-06 14:11:13',NULL,'2026-10-06 14:11:40',0,NULL,'2026-10-06 14:11:13'),(16,'6770130b-f3c4-4fff-b71d-ced8f6fd1a8d',3,'VIDEO','CANCELLED','2026-10-06 14:16:49',NULL,NULL,0,NULL,'2026-10-06 14:16:49'),(17,'f1bdf38b-33b0-46be-ae2f-a5e2d6e4a152',3,'VIDEO','CANCELLED','2026-10-06 14:17:27',NULL,NULL,0,NULL,'2026-10-06 14:17:27'),(18,'e496cf95-2c21-4dc5-bc5c-f51e7a1dedc7',3,'VIDEO','CANCELLED','2026-10-06 14:17:47',NULL,NULL,0,NULL,'2026-10-06 14:17:47'),(19,'9cfa1de6-ff22-4cf9-878c-7612c06396e2',3,'VIDEO','CANCELLED','2026-10-15 13:58:29',NULL,'2026-10-15 13:58:40',0,'caller_cancelled','2026-10-15 13:58:29'),(20,'ddd01ef4-8766-440c-88cc-775401d5338b',3,'VIDEO','CANCELLED','2026-10-15 14:30:06',NULL,'2026-10-15 14:30:08',0,'caller_cancelled','2026-10-15 14:30:06'),(21,'d00d0597-f60c-41d1-9654-de689c5468a9',3,'VIDEO','CALLING','2026-12-14 16:14:45',NULL,NULL,0,NULL,'2026-12-14 16:14:45'),(22,'a2aa9d4c-067a-4884-a09c-40c4625d0b0f',3,'VIDEO','CALLING','2026-12-14 16:14:57',NULL,NULL,0,NULL,'2026-12-14 16:14:57'),(23,'9a095dfc-cf23-4e82-a604-808928675d3e',6,'VIDEO','CALLING','2026-12-16 20:52:29',NULL,NULL,0,NULL,'2026-12-16 20:52:29');
/*!40000 ALTER TABLE `calls` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `contact_requests`
--

DROP TABLE IF EXISTS `contact_requests`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `contact_requests` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `sender_id` int unsigned NOT NULL,
  `receiver_id` int unsigned NOT NULL,
  `status` enum('PENDING','ACCEPTED','REJECTED','CANCELLED') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDING',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_sender_receiver` (`sender_id`,`receiver_id`),
  KEY `fk_cr_receiver` (`receiver_id`),
  CONSTRAINT `fk_cr_receiver` FOREIGN KEY (`receiver_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_cr_sender` FOREIGN KEY (`sender_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `contact_requests`
--

LOCK TABLES `contact_requests` WRITE;
/*!40000 ALTER TABLE `contact_requests` DISABLE KEYS */;
INSERT INTO `contact_requests` VALUES (2,6,3,'ACCEPTED','2026-09-06 13:21:01','2026-12-20 16:15:15'),(8,9,3,'ACCEPTED','2026-09-12 15:33:38','2026-09-12 15:46:47'),(12,9,6,'ACCEPTED','2026-09-12 15:56:36','2026-09-12 15:57:26'),(15,6,10,'ACCEPTED','2026-12-14 11:34:35','2026-12-14 11:35:30'),(18,3,6,'ACCEPTED','2026-12-16 20:51:39','2026-12-20 16:13:52');
/*!40000 ALTER TABLE `contact_requests` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `contacts`
--

DROP TABLE IF EXISTS `contacts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `contacts` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int unsigned NOT NULL,
  `contact_user_id` int unsigned NOT NULL,
  `custom_name` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_contact` (`user_id`,`contact_user_id`),
  KEY `fk_contacts_contact_user` (`contact_user_id`),
  CONSTRAINT `fk_contacts_contact_user` FOREIGN KEY (`contact_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_contacts_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `contacts`
--

LOCK TABLES `contacts` WRITE;
/*!40000 ALTER TABLE `contacts` DISABLE KEYS */;
INSERT INTO `contacts` VALUES (8,9,3,NULL,'2026-09-12 15:46:47'),(12,9,6,NULL,'2026-09-12 15:57:26'),(13,10,6,NULL,'2026-12-14 11:35:30'),(17,3,6,NULL,'2026-12-20 16:13:52'),(19,6,3,NULL,'2026-12-20 16:15:15');
/*!40000 ALTER TABLE `contacts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `conversation_members`
--

DROP TABLE IF EXISTS `conversation_members`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `conversation_members` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `conversation_id` int unsigned NOT NULL,
  `user_id` int unsigned NOT NULL,
  `role` enum('MEMBER','ADMIN') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'MEMBER',
  `joined_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `last_read_message_id` int unsigned DEFAULT NULL,
  `left_at` datetime DEFAULT NULL,
  `is_muted` tinyint(1) NOT NULL DEFAULT '0',
  `muted_until` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_conv_user` (`conversation_id`,`user_id`),
  KEY `idx_conv_members_user` (`user_id`),
  CONSTRAINT `fk_conv_members_conversation` FOREIGN KEY (`conversation_id`) REFERENCES `conversations` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_conv_members_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `conversation_members`
--

LOCK TABLES `conversation_members` WRITE;
/*!40000 ALTER TABLE `conversation_members` DISABLE KEYS */;
INSERT INTO `conversation_members` VALUES (7,4,9,'MEMBER','2026-09-12 15:47:50',35,NULL,0,NULL),(10,5,9,'MEMBER','2026-09-12 15:57:31',NULL,NULL,0,NULL),(14,7,10,'MEMBER','2026-12-14 11:35:37',29,NULL,0,NULL),(15,7,6,'MEMBER','2026-12-14 11:35:37',29,NULL,0,NULL),(17,8,9,'MEMBER','2026-12-14 16:14:11',NULL,NULL,0,NULL),(22,11,3,'MEMBER','2026-12-20 16:15:17',NULL,NULL,0,NULL),(23,11,6,'MEMBER','2026-12-20 16:15:17',NULL,NULL,0,NULL);
/*!40000 ALTER TABLE `conversation_members` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `conversations`
--

DROP TABLE IF EXISTS `conversations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `conversations` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `uuid` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `group_image` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `disappearing_duration` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT 'off',
  `theme_preference` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT 'default',
  `conversation_type` enum('DIRECT','GROUP') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'DIRECT',
  `created_by` int unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uuid` (`uuid`),
  KEY `fk_conversations_created_by` (`created_by`),
  KEY `idx_conversations_uuid` (`uuid`),
  KEY `idx_conversations_type` (`conversation_type`),
  CONSTRAINT `fk_conversations_created_by` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `conversations`
--

LOCK TABLES `conversations` WRITE;
/*!40000 ALTER TABLE `conversations` DISABLE KEYS */;
INSERT INTO `conversations` VALUES (4,'87227686-e0f3-45a9-a0e8-4de7ff0825ee',NULL,NULL,'off','default','DIRECT',9,'2026-09-12 15:47:50','2026-12-14 16:05:25'),(5,'d2d30a26-1aa3-47fe-8c8c-fe07178f642f',NULL,NULL,'off','default','DIRECT',6,'2026-09-12 15:57:31','2026-09-12 15:57:31'),(7,'80454ecc-a017-454f-8f03-8686dd061665',NULL,NULL,'off','default','DIRECT',10,'2026-12-14 11:35:37','2026-12-14 11:35:44'),(8,'3afeebf3-534d-4fe4-9905-17de52219b4f',NULL,NULL,'off','default','DIRECT',3,'2026-12-14 16:14:11','2026-12-14 16:14:16'),(11,'121bf356-6950-46d5-a0da-b32d6e4d4af7',NULL,NULL,'off','default','DIRECT',3,'2026-12-20 16:15:17','2026-12-20 16:15:34');
/*!40000 ALTER TABLE `conversations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `media_files`
--

DROP TABLE IF EXISTS `media_files`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `media_files` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `uuid` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `uploaded_by` int unsigned NOT NULL,
  `file_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `original_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `mime_type` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `file_size` bigint unsigned NOT NULL,
  `storage_path` varchar(2048) COLLATE utf8mb4_unicode_ci NOT NULL,
  `thumbnail_path` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `duration_seconds` int unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uuid` (`uuid`),
  KEY `idx_media_uuid` (`uuid`),
  KEY `idx_media_uploaded_by` (`uploaded_by`),
  CONSTRAINT `fk_media_files_uploaded_by` FOREIGN KEY (`uploaded_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `media_files`
--

LOCK TABLES `media_files` WRITE;
/*!40000 ALTER TABLE `media_files` DISABLE KEYS */;
INSERT INTO `media_files` VALUES (1,'5d364d54-93dd-4699-82b3-75818f2ffc1c',3,'e5c19f65-182a-4016-b097-81e26f2d81e8.jpg','scaled_efb40390-6c2a-45ae-b7d0-4f41294242cf6905392684566340163.jpg','image/jpeg',1068554,'/uploads/images/e5c19f65-182a-4016-b097-81e26f2d81e8.jpg',NULL,NULL,'2026-09-18 15:36:04'),(2,'110b0578-706d-4dfe-ba2a-91686fb88f80',6,'cd92efab-66b6-41cc-a694-73c7959f95fd.docx','website-design-brief.docx','application/vnd.openxmlformats-officedocument.wordprocessingml.document',13357,'/uploads/documents/cd92efab-66b6-41cc-a694-73c7959f95fd.docx',NULL,NULL,'2026-09-18 15:39:09'),(3,'0dd9fc64-85cb-46c5-b3a1-9686125481d6',6,'e45b5e7b-b9f2-448a-8f58-7dfac52054ca.jpg','scaled_1000056742.jpg','image/jpeg',1120277,'/uploads/images/e45b5e7b-b9f2-448a-8f58-7dfac52054ca.jpg',NULL,NULL,'2026-09-18 15:39:28'),(4,'95d0afcd-2a8d-4c77-ae25-f918df2cd6e5',3,'ea8af8cf-0bd9-4c7d-8743-e29b1a06e107.jpg','scaled_63c86e3b-c63a-4514-a2c6-5b0789f37d1f845260804969412044.jpg','image/jpeg',1227044,'/uploads/images/ea8af8cf-0bd9-4c7d-8743-e29b1a06e107.jpg',NULL,NULL,'2026-10-15 14:00:04'),(5,'808c8949-0198-40e6-9edf-97847c13e395',3,'d409c390-6e0f-45ee-aee9-97c3460a7bcd.m4a','voice_1797244197372.m4a','audio/mp4',82422,'/uploads/audio/d409c390-6e0f-45ee-aee9-97c3460a7bcd.m4a',NULL,NULL,'2026-12-14 16:00:15'),(6,'6ef50517-bd18-40fd-8d04-6208362efbab',3,'20cc4fc0-1d5f-42b7-afd1-59ea33c28401.jpg','scaled_1000080832.jpg','image/jpeg',188670,'/uploads/images/20cc4fc0-1d5f-42b7-afd1-59ea33c28401.jpg',NULL,NULL,'2026-12-14 16:04:36'),(7,'b0836bff-37db-452a-8716-72e5c1fe2143',3,'078093fd-b9b6-455d-92f7-8b93a37dc892.jpg','scaled_c96d5ff8-7668-486f-87a0-ce17b903912b661200843738067417.jpg','image/jpeg',1107610,'/uploads/images/078093fd-b9b6-455d-92f7-8b93a37dc892.jpg',NULL,NULL,'2026-12-14 16:04:56'),(8,'98fd1cbf-da43-437b-8a41-4e951830003d',3,'1cf7fa06-7af6-4385-b929-e5801e748dd8.pdf','Class_11_Mathematics_English_Volume_2_2025_Edition-www.tntextbooks.in.pdf','application/pdf',30284288,'/uploads/documents/1cf7fa06-7af6-4385-b929-e5801e748dd8.pdf',NULL,NULL,'2026-12-14 16:05:05'),(9,'06e51bd2-e389-4dd9-8f93-8acbe6689770',6,'99abd0d5-d857-42ae-a206-04016938982e.jpg','scaled_1000080832.jpg','image/jpeg',188670,'/uploads/images/99abd0d5-d857-42ae-a206-04016938982e.jpg',NULL,NULL,'2026-12-16 20:53:30'),(10,'0b26a1bc-bc6d-4933-90c3-15cdf922b0e2',6,'ebd405ae-7679-48ba-a98a-a3f519b267c9.m4a','voice_1797434621971.m4a','audio/mp4',68684,'/uploads/audio/ebd405ae-7679-48ba-a98a-a3f519b267c9.m4a',NULL,NULL,'2026-12-16 20:53:46'),(11,'bfe07c3e-e0b8-4799-847e-651035f9388b',6,'f451252c-28c7-4d4b-a911-849c7e326f2b.pdf','MDMDU00293420000011460_2026.pdf','application/pdf',115951,'/uploads/documents/f451252c-28c7-4d4b-a911-849c7e326f2b.pdf',NULL,NULL,'2026-12-16 20:55:12');
/*!40000 ALTER TABLE `media_files` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `message_deleted_for_users`
--

DROP TABLE IF EXISTS `message_deleted_for_users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `message_deleted_for_users` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `message_id` int unsigned NOT NULL,
  `user_id` int unsigned NOT NULL,
  `deleted_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_msg_del_user` (`message_id`,`user_id`),
  KEY `fk_msg_del_user` (`user_id`),
  CONSTRAINT `fk_msg_del_msg` FOREIGN KEY (`message_id`) REFERENCES `messages` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_msg_del_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `message_deleted_for_users`
--

LOCK TABLES `message_deleted_for_users` WRITE;
/*!40000 ALTER TABLE `message_deleted_for_users` DISABLE KEYS */;
/*!40000 ALTER TABLE `message_deleted_for_users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `message_reactions`
--

DROP TABLE IF EXISTS `message_reactions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `message_reactions` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `message_id` int unsigned NOT NULL,
  `user_id` int unsigned NOT NULL,
  `reaction` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_message_user_reaction` (`message_id`,`user_id`),
  KEY `fk_reactions_user` (`user_id`),
  KEY `idx_reactions_message` (`message_id`),
  CONSTRAINT `fk_reactions_message` FOREIGN KEY (`message_id`) REFERENCES `messages` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_reactions_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `message_reactions`
--

LOCK TABLES `message_reactions` WRITE;
/*!40000 ALTER TABLE `message_reactions` DISABLE KEYS */;
/*!40000 ALTER TABLE `message_reactions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `message_read_receipts`
--

DROP TABLE IF EXISTS `message_read_receipts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `message_read_receipts` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `message_id` int unsigned NOT NULL,
  `user_id` int unsigned NOT NULL,
  `delivered_at` datetime DEFAULT NULL,
  `read_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_receipt_msg_user` (`message_id`,`user_id`),
  KEY `fk_receipts_user` (`user_id`),
  KEY `idx_receipts_message` (`message_id`),
  CONSTRAINT `fk_receipts_message` FOREIGN KEY (`message_id`) REFERENCES `messages` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_receipts_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `message_read_receipts`
--

LOCK TABLES `message_read_receipts` WRITE;
/*!40000 ALTER TABLE `message_read_receipts` DISABLE KEYS */;
/*!40000 ALTER TABLE `message_read_receipts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `messages`
--

DROP TABLE IF EXISTS `messages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `messages` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `uuid` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `conversation_id` int unsigned NOT NULL,
  `sender_id` int unsigned NOT NULL,
  `message_type` enum('TEXT','IMAGE','VIDEO','AUDIO','DOCUMENT','LOCATION','CONTACT','SYSTEM','CALL') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'TEXT',
  `message_text` text COLLATE utf8mb4_unicode_ci,
  `media_id` int unsigned DEFAULT NULL,
  `reply_to_message_id` int unsigned DEFAULT NULL,
  `forwarded_from_message_id` int unsigned DEFAULT NULL,
  `latitude` decimal(10,8) DEFAULT NULL,
  `longitude` decimal(11,8) DEFAULT NULL,
  `location_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `contact_name` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `contact_phone` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` enum('SENT','DELIVERED','READ') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'SENT',
  `is_edited` tinyint(1) NOT NULL DEFAULT '0',
  `is_deleted` tinyint(1) NOT NULL DEFAULT '0',
  `deleted_for_all` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `delivered_at` timestamp NULL DEFAULT NULL,
  `read_at` timestamp NULL DEFAULT NULL,
  `expires_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uuid` (`uuid`),
  KEY `fk_messages_media` (`media_id`),
  KEY `fk_messages_reply` (`reply_to_message_id`),
  KEY `fk_messages_forward` (`forwarded_from_message_id`),
  KEY `idx_messages_conv_created` (`conversation_id`,`created_at`),
  KEY `idx_messages_sender` (`sender_id`),
  KEY `idx_messages_status` (`status`),
  CONSTRAINT `fk_messages_conversation` FOREIGN KEY (`conversation_id`) REFERENCES `conversations` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_messages_forward` FOREIGN KEY (`forwarded_from_message_id`) REFERENCES `messages` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_messages_media` FOREIGN KEY (`media_id`) REFERENCES `media_files` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_messages_reply` FOREIGN KEY (`reply_to_message_id`) REFERENCES `messages` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_messages_sender` FOREIGN KEY (`sender_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=43 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `messages`
--

LOCK TABLES `messages` WRITE;
/*!40000 ALTER TABLE `messages` DISABLE KEYS */;
INSERT INTO `messages` VALUES (25,'c4de58ee-e7ed-4022-b995-3388d6fb8b8f',4,3,'TEXT','Good morning 🌄',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'READ',0,0,0,'2026-09-18 16:12:24','2026-09-18 16:12:45',NULL,NULL,NULL),(29,'cd924112-876b-4a34-9483-cfdfdba755a4',7,10,'TEXT','Hi',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'READ',0,0,0,'2026-12-14 11:35:44','2026-12-14 11:35:59',NULL,NULL,NULL),(30,'c98b80eb-400f-4741-821d-e3f42d57f9ad',4,3,'AUDIO',NULL,5,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'READ',0,0,0,'2026-12-14 16:00:15','2026-12-14 16:08:29',NULL,NULL,NULL),(31,'df338f1b-6c13-4327-a194-26b69731d3c5',4,3,'LOCATION',NULL,NULL,NULL,NULL,11.49426710,77.27681790,'Current Location',NULL,NULL,'READ',0,0,0,'2026-12-14 16:04:06','2026-12-14 16:08:29',NULL,NULL,NULL),(32,'4102064c-a78b-4d2c-8cfe-c3cd44a8502c',4,3,'IMAGE',NULL,6,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'READ',0,0,0,'2026-12-14 16:04:36','2026-12-14 16:08:29',NULL,NULL,NULL),(33,'26d36a32-a354-46b6-8447-58de0edf015d',4,3,'IMAGE',NULL,7,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'READ',0,0,0,'2026-12-14 16:04:56','2026-12-14 16:08:29',NULL,NULL,NULL),(34,'5c8ccfd9-5233-4fca-9809-5b27fd22b550',4,3,'DOCUMENT','Class_11_Mathematics_English_Volume_2_2025_Edition-www.tntextbooks.in.pdf',8,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'READ',0,0,0,'2026-12-14 16:05:05','2026-12-14 16:08:29',NULL,NULL,NULL),(35,'e258c41c-253b-4d41-9dfb-b89abb794b7b',4,3,'CONTACT',NULL,NULL,NULL,NULL,NULL,NULL,NULL,'Pandi','1234567890','READ',0,0,0,'2026-12-14 16:05:25','2026-12-14 16:08:29',NULL,NULL,NULL),(36,'56116866-86fd-49a9-aca5-cde13e1fae26',8,3,'TEXT','hcjfdu',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'SENT',0,0,0,'2026-12-14 16:14:16','2026-12-14 16:14:16',NULL,NULL,NULL);
/*!40000 ALTER TABLE `messages` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notifications`
--

DROP TABLE IF EXISTS `notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `notifications` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int unsigned NOT NULL,
  `type` enum('MESSAGE','CALL','GROUP','SYSTEM','REPORT') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'MESSAGE',
  `title` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `body` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `reference_id` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_notifications_user_unread` (`user_id`,`is_read`),
  KEY `idx_notifications_created` (`created_at`),
  CONSTRAINT `fk_notifications_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notifications`
--

LOCK TABLES `notifications` WRITE;
/*!40000 ALTER TABLE `notifications` DISABLE KEYS */;
/*!40000 ALTER TABLE `notifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `password_reset_tokens`
--

DROP TABLE IF EXISTS `password_reset_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `password_reset_tokens` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int unsigned NOT NULL,
  `token_hash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `expires_at` datetime NOT NULL,
  `used_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_token_hash` (`token_hash`),
  CONSTRAINT `fk_prt_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `password_reset_tokens`
--

LOCK TABLES `password_reset_tokens` WRITE;
/*!40000 ALTER TABLE `password_reset_tokens` DISABLE KEYS */;
INSERT INTO `password_reset_tokens` VALUES (2,6,'8049b50ce36e0281a1b5deb4056bde3ebf95cbbdc08cb9a3df39a56025881401','2026-12-14 07:16:28',NULL,'2026-12-14 11:46:27');
/*!40000 ALTER TABLE `password_reset_tokens` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `reports`
--

DROP TABLE IF EXISTS `reports`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `reports` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `reporter_id` int unsigned NOT NULL,
  `reported_user_id` int unsigned NOT NULL,
  `message_id` int unsigned DEFAULT NULL,
  `reason` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `status` enum('PENDING','REVIEWING','RESOLVED','DISMISSED') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDING',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `reviewed_at` datetime DEFAULT NULL,
  `admin_notes` text COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`id`),
  KEY `fk_reports_reporter` (`reporter_id`),
  KEY `fk_reports_reported_user` (`reported_user_id`),
  KEY `fk_reports_message` (`message_id`),
  KEY `idx_reports_status` (`status`),
  KEY `idx_reports_created` (`created_at`),
  CONSTRAINT `fk_reports_message` FOREIGN KEY (`message_id`) REFERENCES `messages` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_reports_reported_user` FOREIGN KEY (`reported_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_reports_reporter` FOREIGN KEY (`reporter_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reports`
--

LOCK TABLES `reports` WRITE;
/*!40000 ALTER TABLE `reports` DISABLE KEYS */;
/*!40000 ALTER TABLE `reports` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `system_settings`
--

DROP TABLE IF EXISTS `system_settings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `system_settings` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `setting_key` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `setting_value` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `setting_key` (`setting_key`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `system_settings`
--

LOCK TABLES `system_settings` WRITE;
/*!40000 ALTER TABLE `system_settings` DISABLE KEYS */;
INSERT INTO `system_settings` VALUES (1,'max_upload_size_mb','50','Maximum allowed upload size in megabytes','2026-09-05 15:03:36'),(2,'allowed_image_types','image/jpeg,image/png,image/webp,image/gif','Allowed MIME types for images','2026-09-05 15:03:36'),(3,'allowed_video_types','video/mp4,video/quicktime,video/webm,video/3gpp','Allowed MIME types for video','2026-09-05 15:03:36'),(4,'allowed_audio_types','audio/mpeg,audio/wav,audio/aac,audio/ogg,audio/m4a,audio/webm','Allowed MIME types for audio/voice notes','2026-09-05 15:03:36'),(5,'allowed_doc_types','application/pdf,application/msword,application/vnd.openxmlformats-officedocument.wordprocessingml.document,application/vnd.ms-excel,application/vnd.openxmlformats-officedocument.spreadsheetml.sheet,application/vnd.ms-powerpoint,application/vnd.openxmlformats-officedocument.presentationml.presentation,text/plain','Allowed document MIME types','2026-09-05 15:03:36'),(6,'maintenance_mode','false','Enable or disable system-wide maintenance mode','2026-09-05 15:03:36'),(7,'allow_registrations','true','Allow new user registrations','2026-09-05 15:03:36'),(8,'max_group_members','256','Maximum number of participants allowed in a group','2026-09-05 15:03:36');
/*!40000 ALTER TABLE `system_settings` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_profiles`
--

DROP TABLE IF EXISTS `user_profiles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_profiles` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int unsigned NOT NULL,
  `full_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `username` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone_number` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `profile_image` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `about` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT 'Hey there! I am using Chattrix.',
  `date_of_birth` date DEFAULT NULL,
  `is_online` tinyint(1) NOT NULL DEFAULT '0',
  `last_seen` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_id` (`user_id`),
  UNIQUE KEY `username` (`username`),
  KEY `idx_profiles_username` (`username`),
  KEY `idx_profiles_full_name` (`full_name`),
  CONSTRAINT `fk_user_profiles_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_profiles`
--

LOCK TABLES `user_profiles` WRITE;
/*!40000 ALTER TABLE `user_profiles` DISABLE KEYS */;
INSERT INTO `user_profiles` VALUES (3,3,'akilesh','akil','7845566113','/uploads/avatars/d21c787e-ebcb-4d3d-b3c1-4eeaac8940ef.jpg','Good',NULL,0,'2026-12-20 11:24:07','2026-09-05 15:25:47','2026-12-20 16:54:06'),(6,6,'Pandi','pandi','1234567890',NULL,'kk',NULL,0,'2026-12-20 16:14:50','2026-09-06 13:20:45','2026-12-20 16:14:50'),(9,9,'Sandhiya Thirumalaisamy','sandhiyathirumalaisamyg',NULL,'https://lh3.googleusercontent.com/a/ACg8ocJZZOx1309-oXSH_2ZOEyp3vry94bhLbkurls4rFLjkZfZ9Xg=s96-c','Hey there! I am using Chattrix.',NULL,0,'2026-12-14 16:09:14','2026-09-12 15:28:53','2026-12-14 16:09:14'),(10,10,'Akilesh.G','akilesh2007g',NULL,'https://lh3.googleusercontent.com/a/ACg8ocI-6QCqV2WK2UQAgJRIZbR_Afy8LsJ7OO-9TQ-Cht5MEelQ4Q=s96-c','Hey there! I am using Chattrix.',NULL,0,'2026-12-14 06:07:47','2026-10-06 14:49:02','2026-12-14 11:37:47'),(11,11,'Shree Harini','shreeharini132025',NULL,'https://lh3.googleusercontent.com/a/ACg8ocJs-oJxNaSo6N7XJvmrEIr_Koj2eMdw25-IDdLEISJq4IShBg=s96-c','Hey there! I am using Chattrix.',NULL,0,'2026-12-14 11:46:22','2026-12-14 11:40:10','2026-12-14 11:46:22');
/*!40000 ALTER TABLE `user_profiles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_sessions`
--

DROP TABLE IF EXISTS `user_sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_sessions` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int unsigned NOT NULL,
  `refresh_token_hash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `device_name` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `device_type` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ip_address` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_agent` text COLLATE utf8mb4_unicode_ci,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `expires_at` datetime NOT NULL,
  `revoked_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_sessions_user_id` (`user_id`),
  KEY `idx_sessions_expires_at` (`expires_at`),
  CONSTRAINT `fk_user_sessions_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=176 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_sessions`
--

LOCK TABLES `user_sessions` WRITE;
/*!40000 ALTER TABLE `user_sessions` DISABLE KEYS */;
INSERT INTO `user_sessions` VALUES (3,3,'$2b$08$GPrPealgm2u/HqReMQIFCeb6zAHhRZZEQezyyr3HxfHWvDdOereVi','Flutter Client','Mobile/Web','::ffff:127.0.0.1','Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/152.0.0.0 Mobile Safari/537.36','2026-09-05 15:25:47','2026-10-05 09:55:47','2026-09-05 15:26:19'),(5,3,'$2b$08$Obnmu6/mBIeduLp.rr0Qtu16iEiD.YZgPXj2yP.yTbzQipgJirqSm','Flutter Client','Mobile/Web','::ffff:127.0.0.1','Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1','2026-09-05 17:47:01','2026-10-05 12:17:01','2026-09-05 21:18:00'),(6,3,'$2b$08$QuXLxJtp3SRQ8oQJ47EDuuBzZftbkuPy9B5kS9nxzCdR8BnIuVNX.','Flutter Client','Mobile/Web','::ffff:127.0.0.1','Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1','2026-09-05 18:12:15','2026-10-05 12:42:16','2026-09-05 21:18:00'),(7,3,'$2b$08$2beoyiv75Cb.sdgfjfNL8u3Vpw38rc33l9C3iW2gxJiJaMrTHmqp6','Flutter Client','Mobile/Web','::ffff:127.0.0.1','Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1','2026-09-05 18:17:24','2026-10-05 12:47:24','2026-09-05 21:18:00'),(8,3,'$2b$08$1AmFD0O1lZIqnaqWfTz0UuutBxthzB6.6r6Sw6.QZibYt2UoytJq6','Flutter Client','Mobile/Web','::ffff:127.0.0.1','Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1','2026-09-05 18:17:47','2026-10-05 12:47:47','2026-09-05 21:18:00'),(9,3,'$2b$08$l11fa5sbzwLYZowzCIvHVelTvLZPN1Y4bx1//23GN2EUN7JUAb2rm','Flutter Client','Mobile/Web','::ffff:127.0.0.1','Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1','2026-09-05 19:41:06','2026-10-05 14:11:06','2026-09-05 21:18:00'),(10,3,'$2b$08$yJiD8/LVPbGfDH/SYkPUMu4H.0D9PXSJu5.B5eJNs/RPIaBxd9e2S','Flutter Client','Mobile/Web','::ffff:127.0.0.1','Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1','2026-09-05 19:43:16','2026-10-05 14:13:17','2026-09-05 21:18:00'),(11,3,'$2b$08$2U52zuECh035Zs70dDrMBO1tSI4RDemAOlSQKgn3POH36CYV9UWSi','Flutter Client','Mobile/Web','::ffff:127.0.0.1','Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1','2026-09-05 19:50:48','2026-10-05 14:20:48','2026-09-05 21:18:00'),(12,3,'$2b$08$iTe/fSdjvczD2zGE/Hkl1eQeqtS5zN9RHJ82fQot/jmJxVGFz9KZC','Flutter Client','Mobile/Web','::ffff:127.0.0.1','Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1','2026-09-05 19:51:36','2026-10-05 14:21:36','2026-09-05 21:18:00'),(13,3,'$2b$08$FLk6N7i0dC8rQX2rmmWgDugr22A2zI6dfdWiqytNeI.aipMzQ.gw6','Flutter Client','Mobile/Web','::ffff:127.0.0.1','Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1','2026-09-05 20:25:28','2026-10-05 14:55:28','2026-09-05 21:18:00'),(14,3,'$2b$08$2J54yAftn6KL71mIvkCna./nfmPptlgJ9THT/rO.Iy1rmWdt7w4Pe','Flutter Client','Mobile/Web','::ffff:127.0.0.1','Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1','2026-09-05 20:55:42','2026-10-05 15:25:43','2026-09-05 21:18:00'),(15,3,'$2b$08$busxxJHp9wse7b.hl5VLg.bx5O1ZBasAfmORRX0F6VJ1HDKYZQIjm','Flutter Client','Mobile/Web','::ffff:127.0.0.1','Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1','2026-09-05 20:57:21','2026-10-05 15:27:22','2026-09-05 21:18:00'),(16,3,'$2b$08$0jcJRNLnlqIFaxNq.YrAOO4PkyDK1sqG2d890PCh0EM9I0NCjQQuq','Flutter Client','Mobile/Web','::ffff:127.0.0.1','Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1','2026-09-05 21:05:22','2026-10-05 15:35:22','2026-09-05 21:06:23'),(17,3,'$2b$08$mxjCsgEab8pxWnP0EYJkN.DxKWUUywu6S/AyRJqKEuHDl6cJl2Wkq','Flutter Client','Mobile/Web','::ffff:127.0.0.1','Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1','2026-09-05 21:18:17','2026-10-05 15:48:17','2026-09-05 21:35:05'),(18,3,'$2b$08$jgrkUk/Kv8IkBplu/wFOQeC3gR.9plDC3GV38Sdkjyeapm6GOfcQ6','Flutter Client','Mobile/Web','::ffff:127.0.0.1','Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1','2026-09-05 21:19:02','2026-10-05 15:49:03','2026-09-05 21:35:05'),(19,3,'$2b$08$a7CDCQOgt5D1VcJou9Et0u0R7eKYt6pNsrbVT/O8.6n2ou.Rr1NDG','Flutter Client','Mobile/Web','::ffff:127.0.0.1','Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1','2026-09-05 21:19:52','2026-10-05 15:49:53','2026-09-05 21:35:05'),(20,3,'$2b$08$r3YnTlUVJjxaimCZRs4bReMyxp2AbNQqhAb0g05x7tXh1uzLNWTZ2','Flutter Client','Mobile/Web','127.0.0.1','Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1','2026-09-05 21:34:37','2026-10-05 16:04:38','2026-09-05 21:35:05'),(21,3,'$2b$08$PDfEEWAMzqKSGxU6B4Bfd.eZltMhWq0zH98cD7pQvSRx3kur9kmT6','Flutter Client','Mobile/Web','127.0.0.1','Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1','2026-09-05 21:35:13','2026-10-05 16:05:13','2026-09-05 22:54:29'),(22,3,'$2b$08$85YGvwmEYrlWXvpcZoy/nu6Pie7gMwAYxEW/QgMIpwfbKNyHRnCYu','Flutter Client','Mobile/Web','127.0.0.1','Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1','2026-09-05 22:53:42','2026-10-05 17:23:43','2026-09-05 22:54:29'),(23,3,'$2b$08$EIP0.fHUnriDSp6fYRSGFe7oOx7BtDar4XVfTcPFF81b2CVCTBHl2','Flutter Client','Mobile/Web','127.0.0.1','Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1','2026-09-05 22:55:01','2026-10-05 17:25:02','2026-09-06 11:49:11'),(24,3,'$2b$08$mWdXgJ21EdyWUB2HFdAREOtkDjv.XygVOXiWZyfQYftxRiyesNOAu','Flutter Client','Mobile/Web','127.0.0.1','Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1','2026-09-05 22:56:53','2026-10-05 17:26:54','2026-09-06 11:49:11'),(26,3,'$2b$08$ciEd9Tc1O/ORn76I.31dK.xW1PBTlvf/81P3W4QZ1hm.uFc2Dz/ty','Flutter Client','Mobile/Web','127.0.0.1','Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1','2026-09-05 23:19:19','2026-10-05 17:49:20','2026-09-06 11:49:11'),(27,3,'$2b$08$DgS0wYnfEnKp6ClGy.tM5.QZizFggLjlkgH3hixrSKc.XpD7h2jTa','Flutter Client','Mobile/Web','127.0.0.1','Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1','2026-09-05 23:21:28','2026-10-05 17:51:28','2026-09-06 11:49:11'),(28,3,'$2b$08$VHBy1bRQjJnFmKc.xMYRUekrftAL7hCw8oiEAO8XSAjMYeWPtgro6','Flutter Client','Mobile/Web','127.0.0.1','Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/152.0.0.0 Mobile Safari/537.36','2026-09-05 23:40:09','2026-10-05 18:10:09','2026-09-06 11:49:11'),(30,3,'$2b$08$1YkoXT3E6oQSPRLnhyUfzu.Oh1kKeDB7PmN9T1KjIXTZgFEHTTwKq','Flutter Client','Mobile/Web','127.0.0.1','Mozilla/5.0 (Linux; Android 16; Pixel 10) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/152.0.0.0 Mobile Safari/537.36','2026-09-06 09:56:46','2026-10-06 04:26:47','2026-09-06 11:49:11'),(34,3,'$2b$08$hgPaK4NOqXJhsE7MiTPG0Ob.6ecaxKE0w9hYv/x.42kEoCDeA1jnC','Flutter Client','Mobile/Web','127.0.0.1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/152.0.0.0 Safari/537.36','2026-09-06 10:05:54','2026-10-06 04:35:55','2026-09-06 11:49:11'),(37,3,'$2b$08$w1QPJKoZ2mGUVdspBmwpiuP9tf4moBqcdgxPXbo3ISssNl4.PcrMe','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-06 11:40:43','2026-10-06 06:10:44','2026-09-06 11:49:11'),(38,3,'$2b$08$XY6oA1/2K3sjOgIRPEgmfeDmvjtQ14hwjuwVo.5K0LzekY1OUdMj6','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-06 11:42:05','2026-10-06 06:12:06','2026-09-06 11:49:11'),(40,3,'$2b$08$uUHhmwC7iwH34p6MZq0eYOSRjZaB8ALblmrd1ZMuQIgiQ6wejxFUC','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-06 11:44:43','2026-10-06 06:14:44','2026-09-06 11:49:11'),(41,3,'$2b$08$JUEiFa.uVGKd548mthRTQOoBfCBPwllQbntgUaVOPHkKQab4XDdJO','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-06 11:47:15','2026-10-06 06:17:16','2026-09-06 11:49:11'),(42,3,'$2b$08$KBOfthDyrC01V5IwfkVVfu0W/EX.g/4gpZn1rzJFs322BsKAYiEj6','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-06 11:49:32','2026-10-06 06:19:32','2026-09-06 11:51:12'),(43,3,'$2b$08$GyiLdJooUS5qvEYtF6hzvOUfxGCUQ6IIXo3BSkzLCLuBnyzQleNFi','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-06 11:51:50','2026-10-06 06:21:50','2026-09-06 13:19:40'),(44,3,'$2b$08$fprusxbPeHHEyuXV0Fm9v.4fT/xDmoOewmyD7ovjsnmpX3qpozE.q','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-06 13:13:22','2026-10-06 07:43:22','2026-09-06 13:19:40'),(45,3,'$2b$08$yKRzcZgaL8fsAga93vRKeOJA6URuk13yM5zYzaTRYg7ec3H/yQxpq','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-06 13:15:40','2026-10-06 07:45:40','2026-09-06 13:19:40'),(46,3,'$2b$08$8yM6iuRSHajVrWXjqwTFgeirn4GtUDP8cadN9VMSDQQJlpT6Ih/aa','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-06 13:19:02','2026-10-06 07:49:02','2026-09-06 13:19:40'),(47,6,'$2b$08$dEdxrz17TdFFji/JjCMfreaLiyOFw2HLUTjUC5.ZbN4JhGBqjy5Hi','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-06 13:20:45','2026-10-06 07:50:46','2026-09-11 15:59:27'),(48,3,'$2b$08$mxA.XpoLCITDneugek.hMOMMywCNQuzzaqz8FhV1bC/JoiMXSWDLO','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-06 13:21:20','2026-10-06 07:51:20','2026-09-06 13:21:46'),(49,6,'$2b$08$cGpPG51QyjrNrC1XgAP33ulZeZ4d5vFkiai90V/1bb1Vi700HaZau','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-06 13:22:01','2026-10-06 07:52:01','2026-09-11 15:59:27'),(50,6,'$2b$08$HlR5zvQ3rSKTPsKEeaLfoOOrQhH9ujBMZzc7VQv7eFtSlkMESSCGi','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-06 13:45:04','2026-10-06 08:15:05','2026-09-11 15:59:27'),(51,3,'$2b$08$jl88nZG//d6aAAgdemmOTOrMH5NtJVxW7FgloQXoXClpUi893JxVK','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-11 09:24:54','2026-10-11 03:54:55','2026-09-11 09:33:32'),(52,6,'$2b$08$vf4AbfDMINiwN7V5CJlWKeb0XWaTSpGcAD.EXE3ToecPss2ViYc6K','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-11 09:34:04','2026-10-11 04:04:05','2026-09-11 15:59:27'),(53,6,'$2b$08$k/puZP4nh8tHbtyvkJIYnuwp38vQKbGsY6GrCJSXOhzQ5PSJoalW.','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-11 09:54:10','2026-10-11 04:24:10','2026-09-11 15:59:27'),(54,6,'$2b$08$DJuMF5.C.tp9oqPiO7NgRuSZ913sRG4jAJO87h9X4tGAJfOdxtDDq','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-11 10:00:31','2026-10-11 04:30:32','2026-09-11 15:59:27'),(55,6,'$2b$08$.Ixiv7e0eviGf3oh8ZM9/.qnBNFZlZ3ZDFUXEN33uSvrrmyESBu.i','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-11 10:12:29','2026-10-11 04:42:29','2026-09-11 15:59:27'),(56,6,'$2b$08$KHfsEWpTAMvA4T/a/h6n2OuY1F/y7cmuSwlruLMju/LNE24/2xRCq','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-11 10:21:36','2026-10-11 04:51:36','2026-09-11 15:59:27'),(57,6,'$2b$08$2HZZ5W9c.Rr1oBOGOZa.5uEzWAn0FSR5bRyQPfBqkpk.CjZshYIti','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-11 11:16:47','2026-10-11 05:46:48','2026-09-11 15:59:27'),(58,6,'$2b$08$SeaqQtwW7uk1hs6R0OnameFIGKwarTAb4zBSsJLKEJiBUoi6mT94C','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-11 11:20:56','2026-10-11 05:50:57','2026-09-11 15:59:27'),(60,6,'$2b$08$OcalOf5H7QZauNdLY5HXbul6jgEU/l3aiFwNXiRI/VQl3qHhRr.SS','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-11 15:59:01','2026-10-11 10:29:02','2026-09-11 15:59:27'),(61,3,'$2b$08$dc6QsG1BBx1jsoHMaSI6Gui/2mQoHfMrtwbT2i1.cFnRfSq7FeSBy','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-11 15:59:58','2026-10-11 10:29:59','2026-09-12 09:37:39'),(62,6,'$2b$08$Tpo6F5o9Up2Po8e7xlgp1eRt3RrP6plxZ1wH4zKf9IizXDFlDzhq.','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 09:01:47','2026-10-12 03:31:47','2026-09-12 09:36:38'),(63,6,'$2b$08$GzRraGGoN4Y5EbZg0Asaf.s1MbBjcIuvHGQHkUvk12nHqPMftesEO','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 09:35:51','2026-10-12 04:05:52','2026-09-12 09:36:38'),(64,3,'$2b$08$ADD/uCPaTQgUlzyS7Y/8F.0FsoMSRK561RqgFxnbu5xj8lN.VvfOO','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 09:36:52','2026-10-12 04:06:52','2026-09-12 09:37:39'),(65,6,'$2b$08$6pjl3PJRgky8q9YWvHIVGuy5eNhMRZL2kszlox.bnXmmkHCYDjkdm','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 09:38:06','2026-10-12 04:08:07','2026-09-12 09:38:22'),(66,3,'$2b$08$5YYdQiSWUagEhE3xdaq2o.Yc1U9tUTShXDbh1N1Zb1VszodKiBcBq','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 09:38:36','2026-10-12 04:08:36','2026-09-12 10:04:26'),(67,3,'$2b$08$bkD9w4IFF4oh5thC6pyMceNgxgqPr23C6pbyGJGGcfSOcuKi6TgKW','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 09:45:02','2026-10-12 04:15:03','2026-09-12 10:04:26'),(68,3,'$2b$08$9e7eOI6s8SL60uNc2RXzCeWhaYmhEsAxjqKfxCDHptXa82FT7rjmW','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 09:52:47','2026-10-12 04:22:47','2026-09-12 10:04:26'),(69,3,'$2b$08$UpguxaBSYxgzZjBX/y/Cy.yGdjSuqth1BUVkZYa2Hg4vPULMn/pyO','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 10:00:43','2026-10-12 04:30:44','2026-09-12 10:04:26'),(70,3,'$2b$08$HrFjkuPfeC4XNFob3Ywfieh5lijgQxKm3zf9grGHk51t411LjZWDi','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 10:04:36','2026-10-12 04:34:36','2026-09-12 14:46:06'),(71,3,'$2b$08$Lic0NJ5C9Y6H1MloORKPBeHxiTV4wVxHOn7jYyDPeeMBr9CTot1ya','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 10:05:36','2026-10-12 04:35:37','2026-09-12 14:46:06'),(72,3,'$2b$08$tNVpWQAk2NStZInXcuPbG.qkvK4z3MS.bO7B0WGNt.B8qTpvJ5YUu','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 10:26:39','2026-10-12 04:56:40','2026-09-12 14:46:06'),(73,3,'$2b$08$rOLvjQeZ61vbBYzih8sGOuDO76enuiIT5WTkf2d0f3/jLZiaw3452','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 11:12:27','2026-10-12 05:42:28','2026-09-12 14:46:06'),(74,3,'$2b$08$kroC7tyESwbo16TFxAX/WulAIIAZjh370yakeKSB1gvAcUVTV4iEK','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 11:27:17','2026-10-12 05:57:18','2026-09-12 14:46:06'),(75,3,'$2b$08$5LHDLOC2phOHah2lNOlkH..iuo8MIVhHGKrsFK007E.B3ze8Xndny','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 11:31:58','2026-10-12 06:01:59','2026-09-12 14:46:06'),(76,3,'$2b$08$Mi11baOgLog34fkoVDByD.z.Evf9XLabzTPpQESuEISpvrMTARz8m','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 11:34:44','2026-10-12 06:04:45','2026-09-12 14:46:06'),(77,3,'$2b$08$vrchVULXL3UAUtth5WgJcupQ32XXMe654XMbITjxAU4W./kCTRyZ2','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 11:45:04','2026-10-12 06:15:04','2026-09-12 14:46:06'),(78,3,'$2b$08$6kmDQwZ2r4t3FvzaERGWOu0pgJPD77l2x0Qm8yRskpCCDA35cqE7G','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 14:44:28','2026-10-12 09:14:29','2026-09-12 14:46:06'),(79,6,'$2b$08$lAIIR6qmRfuLSxR4KghQXeMR1JYI.yIUV8GwiA7FCvsvnNV5O3Dgi','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 14:46:11','2026-10-12 09:16:12','2026-09-12 14:46:49'),(81,3,'$2b$08$kt9lboE4E8Z9M9mfHJpIQurRF.BATVstyNbM5btocQc.jMMki8FW.','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:05:09','2026-10-12 09:35:10','2026-09-12 15:05:25'),(84,3,'$2b$08$fX6Dn6gP6u8QUm6F8wvDKOr8JQIIVE2GXv8vVTDGE24YTqYv6eGmu','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:06:52','2026-10-12 09:36:52','2026-09-12 15:23:20'),(85,3,'$2b$08$Jw2SDqZ6LGio/yOG8nTqHuv6b.9f15Dj.OHshOwiGSeU.c9zEoLjC','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:13:04','2026-10-12 09:43:04','2026-09-12 15:23:20'),(86,3,'$2b$08$3FbTLkxTEiWN7/NKU3f9jOM.IhJg2c7cqy/aUn3ldXwliP7ss7jW.','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:20:33','2026-10-12 09:50:34','2026-09-12 15:23:20'),(87,6,'$2b$08$I4htbXPNajpRfWrp11jHjeQ9ZmkzEiM2uZjj6gBhldOZU3/7pffJW','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:23:25','2026-10-12 09:53:25','2026-09-12 15:24:05'),(88,3,'$2b$08$3abP2XKkaQt5QHZYawt5..M7CvawA.ZhgnB6hnrSrVqQ9w0daOeIu','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:24:14','2026-10-12 09:54:15','2026-09-12 15:26:24'),(89,6,'$2b$08$MAXR3QenNuschAuDfUuKaesQwBjipss1CX2DyQ0efyoEpZm3jCe2a','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:26:30','2026-10-12 09:56:31','2026-09-12 15:27:19'),(90,3,'$2b$08$YpEQBZci99v.Fdqnqe0Bju5vgxnJKzTbDf0pNRaFW/XBBvWi.ewhi','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:27:23','2026-10-12 09:57:24','2026-09-12 15:27:40'),(92,3,'$2b$08$u.o78lo3Q8UifHOXYLFo2usa2U8eIIq20P8FxHACW/vwn39BRWObG','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:28:03','2026-10-12 09:58:03','2026-09-12 15:29:54'),(93,9,'$2b$08$3KtzET3wVGYq/IXL9y9E7uTdV8XFfYgNShorHOmA43AjnVRJYIRYu','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:28:53','2026-10-12 09:58:54','2026-10-06 15:56:40'),(94,3,'$2b$08$G5gHoHXMqH3BI5Jic/sGGu9.4btkE5h/UF55jSZvNq9IVWBu3Jrea','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:29:24','2026-10-12 09:59:25','2026-09-12 15:29:54'),(95,9,'$2b$08$lwxn8BB6pOO.r.ajIms5dOTWudOJQNpoTbJmZMNsAxt4lJrhGdU8K','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:30:01','2026-10-12 10:00:02','2026-10-06 15:56:40'),(96,3,'$2b$08$JcZ7CStOMhC0EWFv7NjmRuPv5P0xxFIbgdql1evNQdh5qof4yxJQu','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:38:39','2026-10-12 10:08:39','2026-09-12 15:44:22'),(98,9,'$2b$08$VhtjrcrdV2nb19mnh2vr7uOmMz7GMS4aMva8G.46TaZBiAoXqzne2','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:43:47','2026-10-12 10:13:47','2026-10-06 15:56:40'),(99,3,'$2b$08$8jXqS7mN49yEtZ352g3UhevGpTRAzpRK8nBjtC9WMfL2zJrOnmZRq','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:44:01','2026-10-12 10:14:01','2026-09-12 15:44:22'),(101,9,'$2b$08$xjxpGOXrHz5MlaUUThpBLOc8dsrHlkTPztDpypobvRCtm0pHkOVuu','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:46:07','2026-10-12 10:16:07','2026-10-06 15:56:40'),(102,3,'$2b$08$KWpD4ImhO4rpyU0KowH5xOhL6soAa3uY.pCHwu1FF3zvVixAcSon6','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:46:41','2026-10-12 10:16:41','2026-09-12 15:47:09'),(103,9,'$2b$08$JlC3U/P2SeFkCIzMBH6BwOZoVKaceuVEe5nb4JjbU2w5aKeC2pz9O','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:47:35','2026-10-12 10:17:35','2026-10-06 15:56:40'),(105,3,'$2b$08$Nx3L54uqWKhZsBK9EedPruCJqthKJN1RA/cl83LtR/Pz.IoqYTMDu','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:54:19','2026-10-12 10:24:19','2026-09-18 15:36:19'),(106,3,'$2b$08$nO6UtTxMt5GUAJyrQ55smuMd1NVvTX7DHdCcdefyeillAWblEsG/W','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:54:41','2026-10-12 10:24:42','2026-09-18 15:36:19'),(107,3,'$2b$08$cBvxnXOZqa7efAfBmyfQueOR9rqwYvsFOWD101r.udFOjNK8I1lVO','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:54:59','2026-10-12 10:25:00','2026-09-18 15:36:19'),(108,9,'$2b$08$9UdEWK/Y31uk4xFTtk3.zuVPhi5hgI8F67QU0NPpKpzD16tiSyNda','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:56:08','2026-10-12 10:26:08','2026-10-06 15:56:40'),(109,6,'$2b$08$dytMbtTnJb9vJu4IIm5FOuED8C06Du288AE7BdcOdOBZh65OglYby','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:56:47','2026-10-12 10:26:47','2026-09-12 15:57:00'),(110,9,'$2b$08$VMTnU2mU253EzU/ostey2.GjKzgdy4hoYEAgoYaQegRQI3geztDpm','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:57:04','2026-10-12 10:27:04','2026-10-06 15:56:40'),(111,6,'$2b$08$xf3HxAvR5fp63EeK2J8qgOBKmNTYqKq2UmBBsBNA/oQvMIuaBrAsm','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 15:57:22','2026-10-12 10:27:22','2026-09-18 15:40:07'),(112,3,'$2b$08$Sk5YBSWbWTYfY6MnUHedZ.CYucg8njib5JaAvIiTgEwp/UVrgd4bO','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-12 16:14:15','2026-10-12 10:44:15','2026-09-18 15:36:19'),(113,3,'$2b$08$tHYTRILso.5pIwcTJBI70unL5gKBnwYBlgR4vN2vyzv9fjALtL0Pu','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-18 14:32:49','2026-10-18 09:02:50','2026-09-18 15:36:19'),(114,3,'$2b$08$Y5MQgCE8ADfwfcyqnhUpx.P9DCCjNlAGbgQ7h6aXL.d9T5N3dIJDC','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-18 15:35:18','2026-10-18 10:05:18','2026-09-18 15:36:19'),(115,6,'$2b$08$mStASTbxkPGZQE81vf5vN.y8/ns.q1ZS6CJ/eVcuMt0NtU/CCkxii','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-18 15:36:25','2026-10-18 10:06:25','2026-09-18 15:40:07'),(116,3,'$2b$08$5Y2DjtXT3dOINidz1TV0LeV4/u1.hNeQx7o7f8mi8BlctMgYAY6Su','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-18 15:40:15','2026-10-18 10:10:15','2026-09-18 16:12:37'),(117,3,'$2b$08$JHM2Hw2cETqi1AYtO9Bu6eZE8CO7nTo1z8f3fHE15Xwyp3Li7xDwe','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-18 15:42:28','2026-10-18 10:12:29','2026-09-18 16:12:37'),(118,3,'$2b$08$wpkOPXx7LDyOPbU/6T7ZA.1FI8FToLzlp6Z7QDRK92xuw4YXtfW1W','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-18 16:08:06','2026-10-18 10:38:07','2026-09-18 16:12:37'),(119,9,'$2b$08$1I9vkSXxqUdtb3ZCr/l3huDCqX15d7u0XMf7BV5iBTpaHcYOG14z.','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-18 16:12:43','2026-10-18 10:42:43','2026-10-06 15:56:40'),(121,9,'$2b$08$NoKJsD6G1RhGBBqRVaC8yeUHzgGmmZP305Kz2zdFRUYUaTwCfnrbG','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-18 16:13:44','2026-10-18 10:43:45','2026-10-06 15:56:40'),(122,3,'$2b$08$TOp1yvI5QuwC98VnkisJP.Hs55PKNqhjLzcmVdFUfv6p0NiSp8Tz6','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-18 16:15:07','2026-10-18 10:45:08','2026-09-30 14:47:49'),(123,3,'$2b$08$k0cjCJCDD3HmRzH0AaLV3uhDOk2gXJdLctNFf15GYB1qoQCKEBTdi','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-30 14:46:10','2026-10-30 09:16:11','2026-09-30 14:47:49'),(124,6,'$2b$08$P85y9rJ9gPqX709/cBDXpeyiV.tttMwaW94k.OnR15n1BFjFhd2wO','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-30 14:48:05','2026-10-30 09:18:05','2026-09-30 15:06:14'),(125,6,'$2b$08$dAeuJbns9gYyo2Liv7PVXuJWH5nMVAaQfLbUZdc.Ge/t/LFOCDfjy','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-30 15:06:03','2026-10-30 09:36:04','2026-09-30 15:06:14'),(126,9,'$2b$08$33rUNvKSL0aWKi3XorQs9.wnKf.Sc2O5xIygjjXMs4Hu/VySkTwr2','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-09-30 15:06:38','2026-10-30 09:36:38','2026-10-06 15:56:40'),(127,3,'$2b$08$PLl8A/epaPA6nREhGe2vlOS41DQM5thQQMquxY6IBKtK.FTjUkt6e','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-10-01 14:30:00','2026-10-31 09:00:01','2026-10-01 14:30:08'),(128,3,'$2b$08$onIQfCxpGv0WuPGb5BlFYOSWDSb2dMxGZsupUwmb7XTJSaEs69LT.','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-10-01 14:30:12','2026-10-31 09:00:13','2026-10-06 14:06:01'),(129,3,'$2b$08$oc1oOutPthWesOtvLhkLkOV8sHJAwgM7YUGjVNwb6KNvnuhfawNam','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-10-06 13:37:47','2026-11-05 08:07:48','2026-10-06 14:06:01'),(131,3,'$2b$08$yL47NjefLpanHIoKBm/3GeZ7/p7joErPFmV8TCBWgNO1TVjl0ZISW','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-10-06 14:06:56','2026-11-05 08:36:56','2026-10-15 14:19:23'),(133,10,'$2b$08$D.Yk.br6bH0Hvqn4a3etQ.Aob06WKQrD1E.j36Tk/nCGjqhgDU6tS','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-10-06 14:49:02','2026-11-05 09:19:02','2026-12-14 11:35:51'),(134,10,'$2b$08$JnB3eoXlIMIF9f9do51Q8e5jKRiASuCUP8q24IxqaHMUxFQ4dj5ra','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-10-06 14:50:23','2026-11-05 09:20:23','2026-12-14 11:35:51'),(135,3,'$2b$08$ZFjYbFnRDL0SCST4qjVOt.QkxfTiDI/b292u8lF39i2JOFU3jXOM6','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-10-06 14:58:17','2026-11-05 09:28:17','2026-10-15 14:19:23'),(136,3,'$2b$08$0YHk6A79EsL1OsqwLaVvdu4AGzit5JrvG06ZOYx9SFPNLIGjRrXT2','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-10-15 13:58:06','2026-11-14 08:28:07','2026-10-15 14:19:23'),(137,3,'$2b$08$jbTrJOw7SKoaB4S6PHuMFuUOAmLI/FqHBhm0AWjwVDTDnSrJQ8NU2','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-10-15 14:13:55','2026-11-14 08:43:55','2026-10-15 14:19:23'),(138,3,'$2b$08$vNE5.0Vpf9uMYQmolBw2ROVTfzX8gu9bV3pJwwfsxv.q.RsEOzy1i','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-10-15 14:19:10','2026-11-14 08:49:11','2026-10-15 14:19:23'),(139,3,'$2b$08$9WC/bIpqFSqWaXYRqBPMPO/UJsE2t6tfmO6H8aJ9AxfHOytxiZ0Xy','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-10-15 14:28:40','2026-11-14 08:58:40','2026-10-15 14:28:48'),(140,3,'$2b$08$noC8XbfAnmA3nMkSqKfcouTodauyrHdZdHtCujB9TwQxQKk0XZEXu','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-10-15 14:29:56','2026-11-14 08:59:57','2026-10-15 14:30:50'),(141,3,'$2b$08$BzEH5oxT/dqabib/74nbyunaUtOboQ5UOLYu/6ew2pSO.kJ3CvSEu','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-10-15 14:30:56','2026-11-14 09:00:56','2026-12-14 11:44:25'),(142,6,'$2b$08$LoiAWEzJp.DffKNjxTcizOuZj0Jz5t./Zoamw8bQ3x9s6gH0eSg/.','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-14 11:32:37','2027-01-13 06:02:38','2026-12-14 11:35:13'),(143,10,'$2b$08$HuPvXXWmWLqwZMIM2gqdTel.aU3kkX0FsdENmZ8HLjTF0aBsvciG6','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-14 11:35:20','2027-01-13 06:05:21','2026-12-14 11:35:51'),(144,6,'$2b$08$JwDTpR3mFWjMn4LEaLABSOd.tCWDUIcNfSvO7gn2JEP027FsMDpRm','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-14 11:35:56','2027-01-13 06:05:57','2026-12-14 11:36:09'),(145,10,'$2b$08$q42kYIkcs23JAy0XhAQ.PusQhPQNt.PL4vWehHtVH9yxksqnxrt.C','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-14 11:36:14','2027-01-13 06:06:15',NULL),(146,6,'$2b$08$b..tjAfccJlwfE.mR1y5PuXRI1W/.WWpj/H1P2bpZgcuooop2h8hC','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-14 11:37:07','2027-01-13 06:07:07','2026-12-14 16:08:23'),(147,11,'$2b$08$c/IQtyaCBxmaYZVmBoN9BeT0I2lLhTS.AMCr8zod6uNp38h2uVIia','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-14 11:40:10','2027-01-13 06:10:11','2026-12-14 11:44:06'),(148,3,'$2b$08$k6feTgebT7HdnXjo/9CFleD6fqjA9a/EPLoYwSLmVp/QVdKgRWTOW','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-14 11:44:13','2027-01-13 06:14:13','2026-12-14 11:44:25'),(149,11,'$2b$08$TJXd68aVSGNAAEjIxTGHKOiRJujpW3G0SojYDIZxATGXx9F.S/Kq6','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-14 11:44:28','2027-01-13 06:14:29','2026-12-14 11:45:06'),(150,3,'$2b$08$X5oxt/2yQS8dTCON/FZXu.mwPKqvfLOfTU2a93jM12c6GawGFUc66','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-14 15:47:15','2027-01-13 10:17:16','2026-12-14 16:05:35'),(151,3,'$2b$08$suEEfX6A4mdSUBov7pGGlO4vjrZNzR7V1Ty0P1kKM8ulwk1JjsVDm','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-14 16:06:48','2027-01-13 10:36:48','2026-12-14 16:06:56'),(152,6,'$2b$08$xlr37M1m0lL4YaEHf4adlOrVh5DLKfmXAdrBt1SF4/mTRIH5PGK1W','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-14 16:07:08','2027-01-13 10:37:08','2026-12-14 16:08:23'),(153,9,'$2b$08$fXd.YU.8DqINURyvYpBYyOj0Hw8GLmyvvGuyi4xKXV5tRRwLvE3Re','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-14 16:08:27','2027-01-13 10:38:27','2026-12-14 16:09:14'),(154,3,'$2b$08$33OM3EG1mEYaidGjr.Cy1.SLoHYEZvOEVQaEfTn5NeYHRghqhwqyS','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-14 16:09:24','2027-01-13 10:39:24','2026-12-14 16:13:50'),(155,3,'$2b$08$gA8VWmb63cOhLJe1g3vsFOdmTpE/7EaIC0Uw/sr7fzK19BQ20KNL6','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-14 16:13:56','2027-01-13 10:43:57','2026-12-15 09:21:57'),(156,3,'$2b$08$aRqHQErg/c/D0e0yIe4RwOHnOCewyU4QvPFgAGZQHYvJHOLnRWvPe','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-15 09:10:42','2027-01-14 03:40:42','2026-12-15 09:21:57'),(157,3,'$2b$08$bueEYitF6Oi.czmPjVZg7Oo5rILF3QoDXuHd3e5.wma0XpoSjjxjC','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-15 09:21:40','2027-01-14 03:51:40','2026-12-15 09:21:57'),(158,3,'$2b$08$8CjWXPTJlTOaby6LBfWiIeRv7eMdl/e9P4NILN0lltlqtbIcg8ySq','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-15 09:22:11','2027-01-14 03:52:11','2026-12-16 20:51:50'),(159,3,'$2b$08$s0UXWfJLV.qghju7ofzV4u9/Hu15VxnmHdcqnNbMCitQzMZeU8AwS','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-16 20:50:39','2027-01-15 15:20:39','2026-12-16 20:51:50'),(160,6,'$2b$08$R4Mfa7.9XEfOTgXDyu9b1e2fjnVw0WfGNOsMlob1wGFvHEYtFujUq','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-16 20:51:57','2027-01-15 15:21:58','2026-12-16 20:55:50'),(161,3,'$2b$08$mQRPaByZ7he9gzbjQFiSNOIeGPrCWVGNVm39ozo87bOViiUVl4ku6','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-16 20:56:45','2027-01-15 15:26:45','2026-12-16 21:01:27'),(162,3,'$2b$08$k.x6NHZmno0IydykQW66Ae.uLaGgXhSlGwdyQOGRFkMCg2fsBAi1m','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-16 20:57:47','2027-01-15 15:27:47','2026-12-16 21:01:27'),(163,6,'$2b$08$IkpILvGq.YmA5BHfKWnxS.3r0gqXIK3EUlGAmWdGxmExgsI2qk7va','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-16 21:01:31','2027-01-15 15:31:32','2026-12-16 22:01:20'),(164,3,'$2b$08$fQRaKUu7bSH/o84/Ifq3zehI.PiNBaCLmijDM/QNEMij28i4L8LaW','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-16 21:31:51','2027-01-15 16:01:51','2026-12-16 21:31:59'),(165,6,'$2b$08$rmKGG7juSyBsOm1Ha02Dbue2AldNMFo8ABdvHmeDXQvz0hr/ZYOnO','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-16 21:32:03','2027-01-15 16:02:03','2026-12-16 22:01:20'),(166,6,'$2b$08$E0Uotm.puvNO4l7X1VDw7O4dCWO7RaDrzHbw4dSSDmKZpks2kxV9C','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-16 21:42:22','2027-01-15 16:12:22','2026-12-16 22:01:20'),(167,3,'$2b$08$8MBois5rgkdYCvOUu1wnJuGSH5n0BsTrxRDVqmgrsy3gFcwNdL5Yy','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-16 22:03:34','2027-01-15 16:33:34','2026-12-16 22:03:52'),(168,3,'$2b$08$FOsaA2Xbz4//T4sGfEISJeHS1UQTfK/IETdZIpwIZJAbSq6eX6ZUO','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-20 15:26:25','2027-01-19 09:56:25','2026-12-20 15:30:25'),(169,3,'$2b$08$Z02MND2qPxZR.QeDw7F87O/H.qb7cFNG1vQbVoMU7XU2tEWw5vnoK','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-20 15:29:16','2027-01-19 09:59:16','2026-12-20 15:30:25'),(170,3,'$2b$08$bzrggN3ueZI4k1JE6yC0GOI051khBImCfaCwvH0kxQkrMVHOu6.dq','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-20 15:30:57','2027-01-19 10:00:58','2026-12-20 15:31:14'),(171,3,'$2b$08$RTSvFX.wwWAX7SZhrhDoLOPl37F1r9inHtNRVATie8fqiBG4vsaTW','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-20 15:56:39','2027-01-19 10:26:39','2026-12-20 16:13:25'),(172,3,'$2b$08$FTITzvpwooOX1UJLAGWYFe.RkRM3DtftaGSFHv22P13ThgW1OLGsK','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-20 16:05:16','2027-01-19 10:35:16','2026-12-20 16:13:25'),(173,6,'$2b$08$rCqAvfxD80qrH0mb/zHiXOu2npdO60wH1HJsQbKhABYcom3chzpA2','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-20 16:13:30','2027-01-19 10:43:31','2026-12-20 16:14:50'),(174,3,'$2b$08$/HmAtq9zpPEfm0w5XtNLC.Plud1blLmMFsMCz.CDcHLCcvSZ3g/2G','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-20 16:14:54','2027-01-19 10:44:55',NULL),(175,3,'$2b$08$7GPd75xg.J3nSKxgP7KQ/.wvLTITxbmPKyKeBnd/HoNulkqU2oaii','Flutter Client','Mobile/Web','127.0.0.1','Dart/3.13 (dart:io)','2026-12-20 16:18:01','2027-01-19 10:48:02',NULL);
/*!40000 ALTER TABLE `user_sessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_settings`
--

DROP TABLE IF EXISTS `user_settings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_settings` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int unsigned NOT NULL,
  `privacy_last_seen` enum('EVERYONE','MY_CONTACTS','NOBODY') COLLATE utf8mb4_unicode_ci DEFAULT 'EVERYONE',
  `privacy_online_status` enum('EVERYONE','MY_CONTACTS','NOBODY') COLLATE utf8mb4_unicode_ci DEFAULT 'EVERYONE',
  `privacy_profile_photo` enum('EVERYONE','MY_CONTACTS','NOBODY') COLLATE utf8mb4_unicode_ci DEFAULT 'EVERYONE',
  `privacy_about` enum('EVERYONE','MY_CONTACTS','NOBODY') COLLATE utf8mb4_unicode_ci DEFAULT 'EVERYONE',
  `read_receipts` tinyint(1) DEFAULT '1',
  `typing_indicators` tinyint(1) DEFAULT '1',
  `notifications_messages` tinyint(1) DEFAULT '1',
  `notifications_calls` tinyint(1) DEFAULT '1',
  `notifications_groups` tinyint(1) DEFAULT '1',
  `notification_sound` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT 'Default',
  `notification_vibrate` tinyint(1) DEFAULT '1',
  `enter_is_send` tinyint(1) DEFAULT '0',
  `media_auto_download_wifi` tinyint(1) DEFAULT '1',
  `media_auto_download_cellular` tinyint(1) DEFAULT '0',
  `theme_mode` enum('LIGHT','DARK','SYSTEM') COLLATE utf8mb4_unicode_ci DEFAULT 'LIGHT',
  `language` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT 'en',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_id` (`user_id`),
  CONSTRAINT `fk_user_settings_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=68 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_settings`
--

LOCK TABLES `user_settings` WRITE;
/*!40000 ALTER TABLE `user_settings` DISABLE KEYS */;
INSERT INTO `user_settings` VALUES (1,3,'EVERYONE','EVERYONE','EVERYONE','EVERYONE',1,1,1,1,1,'Default',1,0,1,0,'LIGHT','en','2026-09-05 22:01:16','2026-12-20 15:31:07'),(27,6,'EVERYONE','EVERYONE','EVERYONE','EVERYONE',1,1,1,1,1,'Default',1,0,1,0,'DARK','en','2026-09-11 09:34:39','2026-12-16 21:51:01'),(47,10,'EVERYONE','EVERYONE','EVERYONE','EVERYONE',1,1,1,1,1,'Default',1,0,1,0,'LIGHT','en','2026-12-14 11:36:37','2026-12-14 11:36:37'),(48,11,'EVERYONE','EVERYONE','EVERYONE','EVERYONE',1,1,1,1,1,'Default',1,0,1,0,'LIGHT','en','2026-12-14 11:40:48','2026-12-14 11:46:02');
/*!40000 ALTER TABLE `user_settings` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `uuid` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `role` enum('USER','ADMIN') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'USER',
  `account_status` enum('ACTIVE','BLOCKED','SUSPENDED','DELETED') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ACTIVE',
  `is_email_verified` tinyint(1) NOT NULL DEFAULT '0',
  `last_login_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uuid` (`uuid`),
  UNIQUE KEY `email` (`email`),
  KEY `idx_users_email` (`email`),
  KEY `idx_users_uuid` (`uuid`),
  KEY `idx_users_role` (`role`),
  KEY `idx_users_status` (`account_status`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (3,'a7bccd25-8fe3-4599-89cf-cc90e563c9b5','akilesh280907@gmail.com',NULL,'USER','ACTIVE',1,'2026-12-20 16:18:01','2026-09-05 15:25:47','2026-12-20 16:18:01'),(6,'074f99b7-6595-4dc2-a160-6339e6b74f34','akileshg.ad25@bitsathy.ac.in','abc123','ADMIN','ACTIVE',1,'2026-12-20 16:13:30','2026-09-06 13:20:45','2026-12-20 16:13:30'),(9,'2222c90e-08b7-461e-94e3-a605a366413a','sandhiyathirumalaisamy.g@gmail.com',NULL,'USER','ACTIVE',1,'2026-12-14 16:08:27','2026-09-12 15:28:53','2026-12-14 16:08:27'),(10,'63b57fcd-f3c4-4584-80ee-67ee57a1e7fb','akilesh2007.g@gmail.com',NULL,'USER','ACTIVE',1,'2026-12-14 11:36:14','2026-10-06 14:49:02','2026-12-14 11:36:14'),(11,'108a8890-c252-4d6e-8992-fafd8f20d622','shreeharini132025@gmail.com','f547a9dc-a9e0-4192-a6a1-5a3cbe3f6be6','USER','ACTIVE',1,'2026-12-14 11:44:28','2026-12-14 11:40:10','2026-12-14 11:44:28');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-21 12:06:33
