const { pool } = require('../config/database');

const getClinics = async (req, res) => {
  try {
    const { city } = req.query;
    let query = 'SELECT * FROM clinics';
    const params = [];
    if (city) { query += ' WHERE city LIKE ?'; params.push(`%${city}%`); }
    query += ' ORDER BY rating DESC';
    const [rows] = await pool.execute(query, params);
    res.json({ success: true, data: rows });
  } catch (err) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
};

module.exports = { getClinics };
