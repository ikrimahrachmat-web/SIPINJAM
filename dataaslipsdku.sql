INSERT INTO KELAS_MAHASISWA (id_kelas, nama_kelas) VALUES 
(1, '5'),
(2, '3 A'),
(3, '3 B'),
(4, '1 A'),
(5, '1 B');

INSERT INTO RUANGAN (id_ruangan, nama_ruangan, kapasitas) VALUES 
('LAB-KOMP', 'LAB KOMPUTER', 50),
('RUANG-17', 'RUANG 17', 50),
('RUANG-19', 'RUANG 19', 50);

INSERT INTO `ADMIN` (username, `password`) VALUES 
('admin_psdku', 'admin123');

INSERT INTO MAHASISWA (nim, nama, `password`, id_kelas) VALUES
-- 1A
('21114022610001', 'Aditia Nirwana Putra', 'mhs123', 1),
('21114022610003', 'Akhmad Nur Faozan', 'mhs123', 1),
('21114022610005', 'Amanda Artha Mulia Anugrah', 'mhs123', 1),
('21114022610007', 'Andika Orlando Asmara Yormin Dafa', 'mhs123', 1),
('21114022610009', 'Aprillia Qonita Isma', 'mhs123', 1),
('21114022610011', 'Bryant Hizkia Lumban Batu', 'mhs123', 1),
('21114022610013', 'Daffa Hibatullah Javier', 'mhs123', 1),
('21114022610015', 'Fadhilah Ramadhani Wulanudin', 'mhs123', 1),
('21114022610017', 'Fitri Nur Hasanah', 'mhs123', 1),
('21114022610019', 'Hasna Khoirotus Sani', 'mhs123', 1),
('21114022610021', 'Irsyad Amanullah', 'mhs123', 1),
('21114022610023', 'Jeason Febriano Irawan Pamo', 'mhs123', 1),
('21114022610025', 'Josua Monang Okto Firdaus M', 'mhs123', 1),
('21114022610027', 'Meinaldo Bagas Santoso', 'mhs123', 1),
('21114022610029', 'Muhammad Al Fahri', 'mhs123', 1),
('21114022610031', 'Nadira Galih Anggraeni', 'mhs123', 1),
('21114022610033', 'Naufal Fikri', 'mhs123', 1),
('21114022610035', 'Nouval Lutvil Alifian', 'mhs123', 1),
('21114022610037', 'Nurul Widianingsih', 'mhs123', 1),
('21114022610039', 'Pio Raguel Senaru', 'mhs123', 1),
('21114022610041', 'Rafif Arvazean', 'mhs123', 1),
('21114022610043', 'Rifky Danu Pramudito', 'mhs123', 1),
('21114022610045', 'Riska Amelia Hapsari', 'mhs123', 1),
('21114022610047', 'Ully Nur Aulia', 'mhs123', 1),
('21114022610049', 'Zaena Nur Azizah', 'mhs123', 1),
-- 1B
('21114022610002', 'Aevy Triani Rahmadani', 'mhs123', 2),
('21114022610004', 'Alfin Risqi Ariyanto', 'mhs123', 2),
('21114022610006', 'Amarilys Zahro Qurrotaa''yun', 'mhs123', 2),
('21114022610008', 'Annasrulloh', 'mhs123', 2),
('21114022610010', 'Aulia Dwiyanti Nur Azizah', 'mhs123', 2),
('21114022610014', 'Dino Pratama Junior', 'mhs123', 2),
('21114022610016', 'Fahri Faizal Adharis', 'mhs123', 2),
('21114022610018', 'Hanif Abdurrahman', 'mhs123', 2),
('21114022610020', 'Heliandra Audrey Atha Fahrezi', 'mhs123', 2),
('21114022610022', 'Istiqomah', 'mhs123', 2),
('21114022610024', 'Jibril Mohammad Shaheen', 'mhs123', 2),
('21114022610026', 'Kamila Maulida', 'mhs123', 2),
('21114022610028', 'Muhamad Ulil Albab', 'mhs123', 2),
('21114022610030', 'Muhammad Fathir Hussaini', 'mhs123', 2),
('21114022610032', 'Nafisah Khoirotun Hanan', 'mhs123', 2),
('21114022610034', 'Nisa Nafiisatul ''Aini', 'mhs123', 2),
('21114022610036', 'Nur Rizqiah Rachmani Sofi', 'mhs123', 2),
('21114022610038', 'Oktaviani Ramadhani', 'mhs123', 2),
('21114022610040', 'Primananda Andhika', 'mhs123', 2),
('21114022610042', 'Razaan Nasyith Arista Rahmadhany', 'mhs123', 2),
('21114022610044', 'Rinaldi Budi Satrio', 'mhs123', 2),
('21114022610046', 'Sofi Adila', 'mhs123', 2),
('21114022610048', 'Wafiq Ahmad Sakhiya Ni''am', 'mhs123', 2),
('21114022610050', 'Zidny Ilham Kurniawan', 'mhs123', 2),
-- 3A
('L0325001', 'Arifa Syifaul Qulbi', 'mhs123', 3),
('L0325002', 'Arya Lani Riyonggani Nurdian', 'mhs123', 3),
('L0325003', 'Inka Putri Yulia Rohmah', 'mhs123', 3),
('L0325004', 'Iqbal Rifa''i', 'mhs123', 3),
('L0325009', 'Rafik Badilah', 'mhs123', 3),
('L0325010', 'Razan Muhammad Ihsan', 'mhs123', 3),
('L0325011', 'Re''fandi Indra Maulana', 'mhs123', 3),
('L0325012', 'Ritma Nadia Yanayir', 'mhs123', 3),
('L0325018', 'Bening Aqilla Fakhrun Nissa', 'mhs123', 3),
('L0325019', 'Bintang Gemilang Febriano', 'mhs123', 3),
('L0325020', 'Deni Septiawan', 'mhs123', 3),
('L0325025', 'Firli Syawala', 'mhs123', 3),
('L0325026', 'Hanung Yoga Adi Pramono', 'mhs123', 3),
('L0325027', 'Ibrey Diba Tarigan', 'mhs123', 3),
('L0325028', 'Ikrimah', 'mhs123', 3),
('L0325033', 'Noer Afdila', 'mhs123', 3),
('L0325034', 'Tyasastri Hning Kurniasih', 'mhs123', 3),
('L0325035', 'Valda Anabela', 'mhs123', 3),
('L0325036', 'Nabil Muflih', 'mhs123', 3),
('L0325041', 'Nirina Ariftiyanti', 'mhs123', 3),
('L0325042', 'Rafi Nazwan Maulana', 'mhs123', 3),
('L0325043', 'Azis Fauzi Ramadhan', 'mhs123', 3),
('L0325044', 'Alivia Lailatunikmah', 'mhs123', 3),
-- 3B
('L0325005', 'Irfan Sasongko', 'mhs123', 4),
('L0325006', 'Karina Purna Ayunida', 'mhs123', 4),
('L0325007', 'Naila Aldira Feriska', 'mhs123', 4),
('L0325008', 'Naila Bunga Lestari', 'mhs123', 4),
('L0325013', 'Sepfi Nangsa Rigianti', 'mhs123', 4),
('L0325014', 'Tiara Belva Pratistha', 'mhs123', 4),
('L0325015', 'Adnan Aiman Nabil', 'mhs123', 4),
('L0325016', 'Agis Lentera Pratama', 'mhs123', 4),
('L0325021', 'Duta Lathiif Haqim', 'mhs123', 4),
('L0325022', 'Dwi Agus Maulana', 'mhs123', 4),
('L0325023', 'Faradilla Zahrotul Ashifa', 'mhs123', 4),
('L0325024', 'Fatih Atha Haya', 'mhs123', 4),
('L0325029', 'Indah Rahmadianti', 'mhs123', 4),
('L0325030', 'Muhammad Fakhri Abdullah', 'mhs123', 4),
('L0325031', 'Nabila Salma Az Zahra', 'mhs123', 4),
('L0325032', 'Nisa Rahmawati', 'mhs123', 4),
('L0325037', 'Alldita Putri Amelia', 'mhs123', 4),
('L0325038', 'Anggun Fatikhatul Azmi', 'mhs123', 4),
('L0325039', 'Kayla Azzura Salim', 'mhs123', 4),
('L0325045', 'Febrian Zaki Hidayatulloh', 'mhs123', 4),
('L0325046', 'Fizillal Kamal Arsad Purwanto', 'mhs123', 4),
('L0325047', 'Naisya Ramadhani', 'mhs123', 4),
-- 5
('L0324001', 'Abdul Latief', 'mhs123', 5),
('L0324002', 'Adrian Vito Maulana', 'mhs123', 5),
('L0324004', 'Anton Sulaiman', 'mhs123', 5),
('L0324005', 'Aqila Ramdan Fuady Latief', 'mhs123', 5),
('L0324006', 'Ardina Tri Kartiko', 'mhs123', 5),
('L0324007', 'Atikah Dhiya ''Ashsholihah', 'mhs123', 5),
('L0324008', 'Azfa Rahma Putra Susanto', 'mhs123', 5),
('L0324009', 'Chisholun Najwa Salsabila', 'mhs123', 5),
('L0324010', 'Daffa Arkhan Aditama', 'mhs123', 5),
('L0324011', 'Dimas Cahyo Pamungkas', 'mhs123', 5),
('L0324012', 'Fidela Novelia', 'mhs123', 5),
('L0324013', 'Fizka Khairunnisa', 'mhs123', 5),
('L0324015', 'Hammam Ibnu Adi ''Abdillah', 'mhs123', 5),
('L0324016', 'Hanief Fahrel Wilianto', 'mhs123', 5),
('L0324017', 'Indra Fata Azhari', 'mhs123', 5),
('L0324018', 'Khudzaifah Hannan Burhanuddin', 'mhs123', 5),
('L0324019', 'Laely Nisrina', 'mhs123', 5),
('L0324020', 'Milla Agustin', 'mhs123', 5),
('L0324021', 'Muhammad Hafizh Fadhilah', 'mhs123', 5),
('L0324022', 'Muhammad Affan Nur Zhafariza', 'mhs123', 5),
('L0324023', 'Muhammad Arsya Taufiqurrohman', 'mhs123', 5),
('L0324024', 'Muhammad Ihsaan Al Fikri', 'mhs123', 5),
('L0324026', 'Muhammad Rafii Setianto', 'mhs123', 5),
('L0324027', 'Nadhifal Azharuddiya Atmaja', 'mhs123', 5),
('L0324028', 'Nadiva Meiliya', 'mhs123', 5),
('L0324029', 'Nazwa Nur Aisyiyah Jafni', 'mhs123', 5),
('L0324030', 'Risma Ramadhani', 'mhs123', 5),
('L0324031', 'Rizal Arief Zuhdi', 'mhs123', 5),
('L0324032', 'Rizky Fajar Triwibowo', 'mhs123', 5),
('L0324034', 'Sulthanah Jihan Zyarifah', 'mhs123', 5),
('L0324036', 'Wizad Akmalia Zulfaa', 'mhs123', 5),
('L0324037', 'Zefanya Christian Natasha', 'mhs123', 5);

INSERT INTO JADWAL_KULIAH (id_kelas, id_ruangan, mata_kuliah, hari, jam_mulai, jam_selesai) VALUES

-- HARI SENIN
-- LAB KOMPUTER
(1, 'LAB-KOMP', 'Machine Learning (5) Pak Fadil', 'Senin', '08:25:00', '11:05:00'),
(2, 'LAB-KOMP', 'Basis Data (3) (A) Pak Fadil', 'Senin', '11:10:00', '16:20:00'),
(2, 'LAB-KOMP', 'Metode Numerik (3) (A) Bu Shinta', 'Senin', '16:25:00', '17:15:00'),

-- RUANG 17
(2, 'RUANG-17', 'Metode Numerik (3) (A) Bu Shinta', 'Senin', '07:30:00', '09:15:00'),
(4, 'RUANG-17', 'Fisika (1) (A) Bu Charma', 'Senin', '09:20:00', '12:00:00'),
(5, 'RUANG-17', 'Kalkulus (1) (B) Bu Tara', 'Senin', '13:00:00', '16:20:00'),

-- RUANG 19
(3, 'RUANG-19', 'Desain dan Analisis Algoritma (3) (B) Bu Dien', 'Senin', '07:30:00', '10:10:00'),
(1, 'RUANG-19', 'Wireless & Mobile Computing (5) Pak Yahadi', 'Senin', '11:10:00', '14:45:00'),
(4, 'RUANG-19', 'Agama Katolik (1) (A) MKU', 'Senin', '15:30:00', '17:15:00'),

-- HARI SELASA
-- LAB KOMPUTER
(5, 'LAB-KOMP', 'Olahraga (1) (B) Bu Dien', 'Selasa', '07:30:00', '08:20:00'),
(5, 'LAB-KOMP', 'Fisika (1) (B) Bu Charma', 'Selasa', '08:25:00', '11:05:00'),
(3, 'LAB-KOMP', 'Pemrograman Berorientasi Objek (3) (B) Bu Renita', 'Selasa', '11:10:00', '13:50:00'),
(5, 'LAB-KOMP', 'Sistem Digital (1) (B) Pak Yahadi', 'Selasa', '13:55:00', '14:45:00'),
(4, 'LAB-KOMP', 'Agama Kristen (1) (A) MKU', 'Selasa', '15:30:00', '17:15:00'),

-- RUANG 17
(4, 'RUANG-17', 'Olahraga (1) (A) Pak Fadil, Pak Yahadi', 'Selasa', '07:30:00', '08:20:00'),
(3, 'RUANG-17', 'Sistem Operasi (3) (B) Bu Dien', 'Selasa', '08:25:00', '10:10:00'),
(2, 'RUANG-17', 'Pancasila (3) (A) (A1) Bu Ratna', 'Selasa', '10:15:00', '12:00:00'),
(3, 'RUANG-17', 'Pancasila (3) (B) (A2) Bu Ratna', 'Selasa', '13:55:00', '16:20:00'),

-- RUANG 19
(1, 'RUANG-19', 'Riset Operasi (5) Bu Shinta, Bu Tara', 'Selasa', '07:30:00', '09:15:00'),
(1, 'RUANG-19', 'Sistem Terdistribusi (5) Pak Ery, Pak Yahadi', 'Selasa', '09:20:00', '12:00:00'),
(1, 'RUANG-19', 'Pengolahan Citra Digital (5) Pak Ery, Bu Charma', 'Selasa', '13:00:00', '16:20:00'),

-- HARI RABU
-- LAB KOMPUTER
(5, 'LAB-KOMP', 'Konsep Pemrograman (1) (B) Bu Dien', 'Rabu', '07:30:00', '09:15:00'),
(2, 'LAB-KOMP', 'Pemrograman Berorientasi Objek (3) (A) Pak Fadil', 'Rabu', '09:20:00', '11:05:00'),
(2, 'LAB-KOMP', 'Sistem Operasi (3) (A) Bu Charma, Bu Renita', 'Rabu', '13:00:00', '14:45:00'),
(2, 'LAB-KOMP', 'Pemrograman Berorientasi Objek (3) (A) Pak Fadil', 'Rabu', '15:30:00', '16:20:00'),
(2, 'LAB-KOMP', 'Sistem Operasi (3) (A) Bu Charma, Bu Renita', 'Rabu', '16:25:00', '17:15:00'),

-- RUANG 17
(4, 'RUANG-17', 'Konsep Pemrograman (1) (A) Bu Charma', 'Rabu', '07:30:00', '09:15:00'),
(1, 'RUANG-17', 'Manajemen Jaringan (5) Pak Yahadi', 'Rabu', '09:20:00', '12:00:00'),
(4, 'RUANG-17', 'Statistika dan Probabilitas (1) (A) Bu Tara', 'Rabu', '13:00:00', '16:20:00'),

-- RUANG 19
(3, 'RUANG-19', 'Metode Numerik (3) (B) Bu Tara', 'Rabu', '07:30:00', '09:15:00'),
(3, 'RUANG-19', 'Matematika Diskrit II (3) (B) Prof Bambang', 'Rabu', '09:20:00', '11:05:00'),
(1, 'RUANG-19', 'Kriptografi (5) Prof Bambang, Bu Shinta', 'Rabu', '13:00:00', '16:20:00'),

-- HARI KAMIS
-- LAB KOMPUTER
(1, 'LAB-KOMP', 'Basis Data Lanjut (5) Bu Dien', 'Kamis', '07:30:00', '10:10:00'),
(2, 'LAB-KOMP', 'Sistem Digital (1) (A) Pak Fadil', 'Kamis', '10:15:00', '12:00:00'),
(3, 'LAB-KOMP', 'Sistem Digital (1) (B) Pak Yahadi', 'Kamis', '13:00:00', '14:45:00'),
(4, 'LAB-KOMP', 'Sistem Digital (1) (A) Pak Fadil', 'Kamis', '15:30:00', '16:20:00'),

-- RUANG 17
(5, 'RUANG-17', 'Statistika dan Probabilitas (1) (B) Bu Shinta', 'Kamis', '07:30:00', '10:10:00'),
(1, 'RUANG-17', 'Interaksi Manusia dan Komputer (5) Pak Brilyan', 'Kamis', '10:15:00', '12:00:00'),
(1, 'RUANG-17', 'Data Mining (5) Pak Brilyan, Bu Renita', 'Kamis', '13:00:00', '16:20:00'),

-- RUANG 19
(3, 'RUANG-19', 'Basis Data (3) (B) Bu Renita', 'Kamis', '07:30:00', '10:10:00'),
(5, 'RUANG-19', 'Bahasa Indonesia (1) (A2) (B) Bu Nur Arifah', 'Kamis', '10:15:00', '12:00:00'),
(4, 'RUANG-19', 'Bahasa Indonesia (1) (A1) (A) Bu Nur Arifah', 'Kamis', '13:00:00', '14:45:00'),

-- HARI JUMAT
-- LAB KOMPUTER
(3, 'LAB-KOMP', 'Sistem Operasi (3) (B) Bu Dien', 'Jumat', '08:25:00', '09:15:00'),
(3, 'LAB-KOMP', 'Pemrograman Berorientasi Objek (3) (B) Bu Renita', 'Jumat', '09:20:00', '10:10:00'),
(3, 'LAB-KOMP', 'Metode Numerik (3) (B) Bu Tara', 'Jumat', '10:15:00', '11:05:00'),
(5, 'LAB-KOMP', 'Konsep Pemrograman (1) (B) Bu Dien', 'Jumat', '13:00:00', '13:50:00'),
(3, 'LAB-KOMP', 'Basis Data (3) (B) Bu Renita', 'Jumat', '13:55:00', '14:45:00'),
(4, 'LAB-KOMP', 'Konsep Pemrograman (1) (A) Bu Charma', 'Jumat', '15:30:00', '16:20:00'),

-- RUANG 17
(4, 'RUANG-17', 'Kalkulus (1) (A) Bu Shinta', 'Jumat', '07:30:00', '10:10:00'),
(2, 'RUANG-17', 'Desain dan Analisis Algoritma (3) (A) Pak Arif, Bu Renita', 'Jumat', '13:00:00', '16:20:00'),

-- RUANG 19
(2, 'RUANG-19', 'Matematika Diskrit II (3) (A) Pak Zuhdi, Bu Tara', 'Jumat', '07:30:00', '09:15:00'),
(5, 'RUANG-19', 'Agama Islam (1) (A2) (B) MKU', 'Jumat', '09:20:00', '11:05:00'),
(4, 'RUANG-19', 'Agama Islam (1) (A1) (A) MKU', 'Jumat', '11:10:00', '13:50:00');