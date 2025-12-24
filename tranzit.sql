-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 14, 2025 at 09:04 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `tranzit`
--

-- --------------------------------------------------------

--
-- Table structure for table `appointments`
--

CREATE TABLE `appointments` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `hospital_id` int(11) NOT NULL,
  `doctor_id` int(11) DEFAULT NULL,
  `symptoms` text NOT NULL,
  `severity` varchar(50) DEFAULT NULL,
  `color` varchar(20) DEFAULT NULL,
  `alert_sent` tinyint(1) DEFAULT 0,
  `status` varchar(50) DEFAULT 'pending',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `appointment_time` time DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `appointments`
--

INSERT INTO `appointments` (`id`, `user_id`, `hospital_id`, `doctor_id`, `symptoms`, `severity`, `color`, `alert_sent`, `status`, `created_at`, `updated_at`, `appointment_time`) VALUES
(1, 1, 4, 1, 'I have chest pain, shortness of breath, and dizziness', 'Moderate', 'Yellow', 0, 'pending', '2025-12-14 09:45:32', '2025-12-14 09:45:32', '14:00:00'),
(2, 1, 4, 14, 'I have chest pain and short breath', 'Moderate', 'Yellow', 0, 'pending', '2025-12-14 19:40:54', '2025-12-14 19:40:54', '10:00:00'),
(3, 1, 4, 12, 'I have a chest pain and low breath', 'Moderate', 'Yellow', 0, 'pending', '2025-12-14 19:47:01', '2025-12-14 19:47:01', '11:30:00'),
(4, 1, 2, 4, 'I have a chest pain and short breath', 'Moderate', 'Yellow', 0, 'pending', '2025-12-14 20:01:06', '2025-12-14 20:01:06', '10:30:00');

-- --------------------------------------------------------

--
-- Table structure for table `hospitals`
--

CREATE TABLE `hospitals` (
  `id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `latitude` decimal(10,8) NOT NULL,
  `longitude` decimal(11,8) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `address` varchar(500) DEFAULT NULL,
  `rating` decimal(3,2) DEFAULT NULL,
  `total_beds` int(11) DEFAULT NULL,
  `image_url` text DEFAULT NULL,
  `map_image_url` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `hospitals`
--

INSERT INTO `hospitals` (`id`, `name`, `latitude`, `longitude`, `phone`, `address`, `rating`, `total_beds`, `image_url`, `map_image_url`, `created_at`, `updated_at`) VALUES
(1, 'Dallah Hospital', 24.75500000, 46.70500000, '+966112456789', 'King Fahad Road, Riyadh', 4.60, 250, 'assets/images/hospitals/dallah.jpg', 'https://via.placeholder.com/400x300?text=Dallah+Map', '2025-12-13 17:07:04', '2025-12-14 19:10:43'),
(2, 'King Faisal Specialist Hospital', 24.76500000, 46.72000000, '+966114647272', 'Al Zahra District, Riyadh', 4.80, 500, 'assets/images/hospitals/faisal.jpg', 'https://via.placeholder.com/400x300?text=King+Faisal+Map', '2025-12-13 17:07:04', '2025-12-14 19:10:43'),
(3, 'King Saud Medical City', 24.74000000, 46.74000000, '+966114801234', 'Al Azizia, Riyadh', 4.50, 400, 'assets/images/hospitals/saud.jpg', 'https://via.placeholder.com/400x300?text=King+Saud+Map', '2025-12-13 17:07:04', '2025-12-14 19:10:43'),
(4, 'Sulaiman Al Habib Hospital', 24.73000000, 46.66000000, '+966112214444', 'Al Malaz, Riyadh', 4.70, 300, 'assets/images/hospitals/sulaiman.jpg', 'https://via.placeholder.com/400x300?text=Sulaiman+Habib+Map', '2025-12-13 17:07:04', '2025-12-14 19:10:43'),
(5, 'King Abdul Aziz University Hospital', 24.72000000, 46.68000000, '+966114695555', 'Malaz District, Riyadh', 4.40, 350, 'assets/images/hospitals/abdullah.jpg', 'https://via.placeholder.com/400x300?text=King+Abdul+Aziz+Map', '2025-12-13 17:07:04', '2025-12-14 19:10:43');

-- --------------------------------------------------------

--
-- Table structure for table `hospital_doctors`
--

CREATE TABLE `hospital_doctors` (
  `id` int(11) NOT NULL,
  `hospital_id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `specialization` varchar(255) NOT NULL,
  `qualification` varchar(500) DEFAULT NULL,
  `experience_years` int(11) DEFAULT NULL,
  `available` tinyint(1) DEFAULT 1,
  `photo_url` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `hospital_doctors`
--

INSERT INTO `hospital_doctors` (`id`, `hospital_id`, `name`, `specialization`, `qualification`, `experience_years`, `available`, `photo_url`, `created_at`) VALUES
(1, 1, 'Dr. Ahmed Hassan', 'Cardiology', 'MD, Board Certified Cardiologist', 12, 1, 'https://via.placeholder.com/150x150?text=Dr+Ahmed', '2025-12-13 17:07:53'),
(2, 1, 'Dr. Fatima Al-Rashid', 'Emergency Medicine', 'MD, Emergency Specialist', 8, 1, 'https://via.placeholder.com/150x150?text=Dr+Fatima', '2025-12-13 17:07:53'),
(3, 1, 'Dr. Mohammed Al-Dosari', 'General Surgery', 'MD, Surgical Specialist', 10, 1, 'https://via.placeholder.com/150x150?text=Dr+Mohammed', '2025-12-13 17:07:53'),
(4, 2, 'Dr. Sarah Al-Otaibi', 'Cardiology', 'MD, Interventional Cardiologist', 15, 1, 'https://via.placeholder.com/150x150?text=Dr+Sarah', '2025-12-13 17:07:53'),
(5, 2, 'Dr. Khalid Al-Sadhan', 'Neurology', 'MD, Neurosurgeon', 14, 1, 'https://via.placeholder.com/150x150?text=Dr+Khalid', '2025-12-13 17:07:53'),
(6, 2, 'Dr. Layla Al-Shehri', 'Oncology', 'MD, Medical Oncologist', 11, 1, 'https://via.placeholder.com/150x150?text=Dr+Layla', '2025-12-13 17:07:53'),
(7, 2, 'Dr. Omar Al-Ghamdi', 'Emergency Medicine', 'MD, Emergency Consultant', 9, 1, 'https://via.placeholder.com/150x150?text=Dr+Omar', '2025-12-13 17:07:53'),
(8, 3, 'Dr. Noor Al-Qurashi', 'Orthopedics', 'MD, Orthopedic Surgeon', 13, 1, 'https://via.placeholder.com/150x150?text=Dr+Noor', '2025-12-13 17:07:53'),
(9, 3, 'Dr. Hassan Al-Johani', 'Emergency Medicine', 'MD, Trauma Specialist', 10, 1, 'https://via.placeholder.com/150x150?text=Dr+Hassan', '2025-12-13 17:07:53'),
(10, 3, 'Dr. Amira Al-Harbi', 'General Surgery', 'MD, General Surgeon', 9, 1, 'https://via.placeholder.com/150x150?text=Dr+Amira', '2025-12-13 17:07:53'),
(11, 3, 'Dr. Youssef Al-Anazi', 'Trauma Care', 'MD, Trauma Surgeon', 11, 1, 'https://via.placeholder.com/150x150?text=Dr+Youssef', '2025-12-13 17:07:53'),
(12, 4, 'Dr. Huda Al-Farhan', 'Cardiology', 'MD, Cardiac Specialist', 13, 1, 'https://via.placeholder.com/150x150?text=Dr+Huda', '2025-12-13 17:07:53'),
(13, 4, 'Dr. Tariq Al-Shammari', 'Emergency Medicine', 'MD, ER Consultant', 8, 1, 'https://via.placeholder.com/150x150?text=Dr+Tariq', '2025-12-13 17:07:53'),
(14, 4, 'Dr. Maha Al-Suwaiyel', 'Pediatrics', 'MD, Pediatrician', 10, 1, 'https://via.placeholder.com/150x150?text=Dr+Maha', '2025-12-13 17:07:53'),
(15, 4, 'Dr. Ali Al-Mutairi', 'General Surgery', 'MD, Surgical Specialist', 12, 1, 'https://via.placeholder.com/150x150?text=Dr+Ali', '2025-12-13 17:07:53'),
(16, 5, 'Dr. Rania Al-Saeed', 'Neurology', 'MD, Neurologist', 11, 1, 'https://via.placeholder.com/150x150?text=Dr+Rania', '2025-12-13 17:07:53'),
(17, 5, 'Dr. Ibrahim Al-Qahtani', 'Emergency Medicine', 'MD, Emergency Physician', 9, 1, 'https://via.placeholder.com/150x150?text=Dr+Ibrahim', '2025-12-13 17:07:53'),
(18, 5, 'Dr. Noura Al-Hazza', 'General Surgery', 'MD, Surgeon', 10, 1, 'https://via.placeholder.com/150x150?text=Dr+Noura', '2025-12-13 17:07:53'),
(19, 5, 'Dr. Samir Al-Ghamdi', 'Pediatrics', 'MD, Pediatric Specialist', 8, 1, 'https://via.placeholder.com/150x150?text=Dr+Samir', '2025-12-13 17:07:53');

-- --------------------------------------------------------

--
-- Table structure for table `hospital_specializations`
--

CREATE TABLE `hospital_specializations` (
  `id` int(11) NOT NULL,
  `hospital_id` int(11) NOT NULL,
  `specialization` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `hospital_specializations`
--

INSERT INTO `hospital_specializations` (`id`, `hospital_id`, `specialization`, `created_at`) VALUES
(1, 1, 'Cardiology', '2025-12-13 17:07:29'),
(2, 1, 'Emergency Medicine', '2025-12-13 17:07:29'),
(3, 1, 'General Surgery', '2025-12-13 17:07:29'),
(4, 2, 'Cardiology', '2025-12-13 17:07:29'),
(5, 2, 'Neurology', '2025-12-13 17:07:29'),
(6, 2, 'Oncology', '2025-12-13 17:07:29'),
(7, 2, 'Emergency Medicine', '2025-12-13 17:07:29'),
(8, 3, 'Orthopedics', '2025-12-13 17:07:29'),
(9, 3, 'Emergency Medicine', '2025-12-13 17:07:29'),
(10, 3, 'General Surgery', '2025-12-13 17:07:29'),
(11, 3, 'Trauma Care', '2025-12-13 17:07:29'),
(12, 4, 'Cardiology', '2025-12-13 17:07:29'),
(13, 4, 'Emergency Medicine', '2025-12-13 17:07:29'),
(14, 4, 'Pediatrics', '2025-12-13 17:07:29'),
(15, 4, 'General Surgery', '2025-12-13 17:07:29'),
(16, 5, 'Neurology', '2025-12-13 17:07:29'),
(17, 5, 'Emergency Medicine', '2025-12-13 17:07:29'),
(18, 5, 'General Surgery', '2025-12-13 17:07:29'),
(19, 5, 'Pediatrics', '2025-12-13 17:07:29');

-- --------------------------------------------------------

--
-- Table structure for table `hospital_status`
--

CREATE TABLE `hospital_status` (
  `id` int(11) NOT NULL,
  `hospital_id` int(11) NOT NULL,
  `available_beds` int(11) DEFAULT 0,
  `waiting_time_minutes` int(11) DEFAULT 0,
  `status` varchar(20) DEFAULT 'green',
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `hospital_status`
--

INSERT INTO `hospital_status` (`id`, `hospital_id`, `available_beds`, `waiting_time_minutes`, `status`, `updated_at`) VALUES
(1, 1, 45, 15, 'green', '2025-12-13 17:08:16'),
(2, 2, 120, 10, 'green', '2025-12-13 17:08:16'),
(3, 3, 80, 25, 'yellow', '2025-12-13 17:08:16'),
(4, 4, 65, 20, 'green', '2025-12-13 17:08:16'),
(5, 5, 55, 30, 'yellow', '2025-12-13 17:08:16');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `national_id` varchar(20) NOT NULL,
  `email` varchar(255) NOT NULL,
  `password` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `national_id`, `email`, `password`, `created_at`, `updated_at`) VALUES
(1, 'Ali Ahmed', '1234567890', 'ali@example.com', 'pbkdf2:sha256:1000000$xnBPokrxxMFku5lC$33861cca4686994d4b27758bb3ce131918f8114da196da23650b868e45e589d1', '2025-12-11 15:04:16', '2025-12-11 15:04:16'),
(2, 'Hamza Hasnat', '5313575478212', 'hbk@abc.com', 'pbkdf2:sha256:1000000$fNguXhYEcYq7UTw9$c71904be1a2580e4626e8dd41ff8ba52877517932c6881dbe062ba3a4b697118', '2025-12-11 15:36:27', '2025-12-11 15:36:27'),
(3, 'Umar Hasnat', '5231923410525', 'umar@abc.com', 'pbkdf2:sha256:1000000$VToDfnS4DXUy7fNs$c77ec471be96b952dcd3cbc61c2808a97547b9639e58a2a4058545bdf66f5dd5', '2025-12-11 15:40:33', '2025-12-11 15:40:33');

-- --------------------------------------------------------

--
-- Table structure for table `user_locations`
--

CREATE TABLE `user_locations` (
  `id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `latitude` decimal(10,8) NOT NULL,
  `longitude` decimal(11,8) NOT NULL,
  `area` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `user_locations`
--

INSERT INTO `user_locations` (`id`, `name`, `latitude`, `longitude`, `area`, `created_at`) VALUES
(1, 'North Gate - Business District', 24.76500000, 46.71000000, 'North Riyadh', '2025-12-13 17:06:21'),
(2, 'Downtown Center - Olaya Street', 24.75000000, 46.68000000, 'Central Riyadh', '2025-12-13 17:06:21'),
(3, 'East Mall - King Fahad Road', 24.74000000, 46.72000000, 'East Riyadh', '2025-12-13 17:06:21'),
(4, 'South Point - Dirab', 24.72000000, 46.65000000, 'South Riyadh', '2025-12-13 17:06:21'),
(5, 'West Plaza - Al Sulaymani', 24.73000000, 46.62000000, 'West Riyadh', '2025-12-13 17:06:21');

-- --------------------------------------------------------

--
-- Table structure for table `user_medical_history`
--

CREATE TABLE `user_medical_history` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `appointment_id` int(11) DEFAULT NULL,
  `previous_conditions` text DEFAULT NULL,
  `allergies` text DEFAULT NULL,
  `medications` text DEFAULT NULL,
  `blood_type` varchar(10) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `user_profile`
--

CREATE TABLE `user_profile` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `profile_picture` varchar(255) DEFAULT NULL,
  `bio` text DEFAULT NULL,
  `phone_number` varchar(20) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `user_profile`
--

INSERT INTO `user_profile` (`id`, `user_id`, `profile_picture`, `bio`, `phone_number`, `created_at`, `updated_at`) VALUES
(1, 1, NULL, 'I have allergies to penicillin', '+966501234567', '2025-12-11 15:04:16', '2025-12-14 10:53:40'),
(2, 2, NULL, NULL, NULL, '2025-12-11 15:36:27', '2025-12-11 15:36:27'),
(3, 3, NULL, NULL, NULL, '2025-12-11 15:40:33', '2025-12-11 15:40:33');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `appointments`
--
ALTER TABLE `appointments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `hospital_id` (`hospital_id`),
  ADD KEY `doctor_id` (`doctor_id`);

--
-- Indexes for table `hospitals`
--
ALTER TABLE `hospitals`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `hospital_doctors`
--
ALTER TABLE `hospital_doctors`
  ADD PRIMARY KEY (`id`),
  ADD KEY `hospital_id` (`hospital_id`);

--
-- Indexes for table `hospital_specializations`
--
ALTER TABLE `hospital_specializations`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_hospital_spec` (`hospital_id`,`specialization`);

--
-- Indexes for table `hospital_status`
--
ALTER TABLE `hospital_status`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_hospital_status` (`hospital_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `national_id` (`national_id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indexes for table `user_locations`
--
ALTER TABLE `user_locations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `user_medical_history`
--
ALTER TABLE `user_medical_history`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `appointment_id` (`appointment_id`);

--
-- Indexes for table `user_profile`
--
ALTER TABLE `user_profile`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_id` (`user_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `appointments`
--
ALTER TABLE `appointments`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `hospitals`
--
ALTER TABLE `hospitals`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `hospital_doctors`
--
ALTER TABLE `hospital_doctors`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT for table `hospital_specializations`
--
ALTER TABLE `hospital_specializations`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT for table `hospital_status`
--
ALTER TABLE `hospital_status`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `user_locations`
--
ALTER TABLE `user_locations`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `user_medical_history`
--
ALTER TABLE `user_medical_history`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `user_profile`
--
ALTER TABLE `user_profile`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `appointments`
--
ALTER TABLE `appointments`
  ADD CONSTRAINT `appointments_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `appointments_ibfk_2` FOREIGN KEY (`hospital_id`) REFERENCES `hospitals` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `appointments_ibfk_3` FOREIGN KEY (`doctor_id`) REFERENCES `hospital_doctors` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `hospital_doctors`
--
ALTER TABLE `hospital_doctors`
  ADD CONSTRAINT `hospital_doctors_ibfk_1` FOREIGN KEY (`hospital_id`) REFERENCES `hospitals` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `hospital_specializations`
--
ALTER TABLE `hospital_specializations`
  ADD CONSTRAINT `hospital_specializations_ibfk_1` FOREIGN KEY (`hospital_id`) REFERENCES `hospitals` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `hospital_status`
--
ALTER TABLE `hospital_status`
  ADD CONSTRAINT `hospital_status_ibfk_1` FOREIGN KEY (`hospital_id`) REFERENCES `hospitals` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `user_medical_history`
--
ALTER TABLE `user_medical_history`
  ADD CONSTRAINT `user_medical_history_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `user_medical_history_ibfk_2` FOREIGN KEY (`appointment_id`) REFERENCES `appointments` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `user_profile`
--
ALTER TABLE `user_profile`
  ADD CONSTRAINT `user_profile_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
