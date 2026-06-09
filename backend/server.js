const express = require('express');
const sqlite3 = require('sqlite3');
const { open } = require('sqlite');
const cors = require('cors');
const multer = require('multer');
const path = require('path');
const fs = require('fs'); // Tambahkan fs untuk cek folder

const app = express();
app.use(express.json());
app.use(cors());

// Pastikan folder 'uploads' ada, kalau tidak ada kita buat otomatis
if (!fs.existsSync('./uploads')) {
    fs.mkdirSync('./uploads');
}

// Akses folder uploads secara publik agar gambar bisa muncul di HP
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// Konfigurasi simpan gambar
const storage = multer.diskStorage({
    destination: 'uploads/',
    filename: (req, file, cb) => {
        cb(null, Date.now() + path.extname(file.originalname));
    }
});
const upload = multer({ storage });

let db;

// --- KONEKSI & BUAT TABEL ---
(async () => {
    db = await open({
        filename: './kakao_database.db',
        driver: sqlite3.Database
    });

    await db.exec(`
        CREATE TABLE IF NOT EXISTS users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT UNIQUE,
            password TEXT
        )
    `);

    await db.exec(`
        CREATE TABLE IF NOT EXISTS history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT,
            label TEXT,
            confidence REAL,
            image_path TEXT,
            date DATETIME DEFAULT CURRENT_TIMESTAMP
        )
    `);
    
    console.log("-----------------------------------------");
    console.log("✅ Database SQLite Siap!");
    console.log("-----------------------------------------");
})();

// --- ENDPOINT REGISTER ---
app.post('/register', async (req, res) => {
    console.log("📩 Ada permintaan Register:", req.body);
    const { username, password } = req.body;
    try {
        await db.run('INSERT INTO users (username, password) VALUES (?, ?)', [username, password]);
        console.log(`✅ User baru terdaftar: ${username}`);
        res.json({ message: "Registrasi Berhasil" });
    } catch (e) {
        console.log("❌ Gagal Register:", e.message);
        res.status(400).json({ message: "Username sudah terdaftar atau data tidak valid" });
    }
});

// --- ENDPOINT LOGIN ---
app.post('/login', async (req, res) => {
    console.log("📩 Ada permintaan Login:", req.body);
    const { username, password } = req.body;
    const user = await db.get('SELECT * FROM users WHERE username = ? AND password = ?', [username, password]);
    
    if (user) {
        console.log(`✅ Login Berhasil: ${username}`);
        res.json({ message: "Login Berhasil", username: user.username });
    } else {
        console.log("❌ Login Gagal: Username/Password salah");
        res.status(401).json({ message: "Username atau Password Salah" });
    }
});

// --- ENDPOINT SIMPAN RIWAYAT ---
app.post('/history', upload.single('image'), async (req, res) => {
    console.log("📩 Menerima hasil deteksi baru...");
    const { username, label, confidence } = req.body;
    
    // Ubah backslash (\) menjadi forward slash (/) agar URL gambar tidak rusak di Android
    const imagePath = req.file ? req.file.path.replace(/\\/g, "/") : '';

    try {
        await db.run(
            'INSERT INTO history (username, label, confidence, image_path) VALUES (?, ?, ?, ?)',
            [username, label, confidence, imagePath]
        );
        console.log(`✅ Riwayat tersimpan untuk user: ${username}`);
        res.json({ message: "Riwayat disimpan ke SQLite" });
    } catch (e) {
        console.log("❌ Gagal simpan riwayat:", e.message);
        res.status(500).json({ message: e.message });
    }
});

// --- ENDPOINT AMBIL RIWAYAT ---
app.get('/history/:username', async (req, res) => {
    console.log(`📩 Mengambil riwayat untuk user: ${req.params.username}`);
    try {
        const rows = await db.all('SELECT * FROM history WHERE username = ? ORDER BY date DESC', [req.params.username]);
        res.json(rows);
    } catch (e) {
        res.status(500).json({ message: e.message });
    }
});

// --- ENDPOINT HAPUS RIWAYAT (TAMBAHAN) ---
app.delete('/history/:id', async (req, res) => {
    console.log(`📩 Menghapus riwayat ID: ${req.params.id}`);
    try {
        await db.run('DELETE FROM history WHERE id = ?', [req.params.id]);
        res.json({ message: "Berhasil dihapus" });
    } catch (e) {
        res.status(500).json({ message: e.message });
    }
});

// --- JALANKAN SERVER ---
const PORT = 3000;
// Gunakan '0.0.0.0' agar bisa diakses oleh IP lokal HP melalui Hotspot/Wi-Fi
app.listen(PORT, '0.0.0.0', () => {
    console.log(`🚀 Server running di port ${PORT}`);
    console.log(`👉 Akses via IP Laptop: http://192.168.137.1:${PORT}`);
    console.log(`-----------------------------------------`);
});