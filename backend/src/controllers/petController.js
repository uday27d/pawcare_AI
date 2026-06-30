const { pool } = require('../config/database');

const getPets = async (req, res) => {
  try {
    const [rows] = await pool.execute(
      'SELECT * FROM pets WHERE owner_id = ? ORDER BY created_at DESC',
      [req.user.id]
    );
    res.json({ success: true, data: rows });
  } catch (err) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
};

const getPet = async (req, res) => {
  try {
    const [rows] = await pool.execute(
      'SELECT * FROM pets WHERE id = ? AND owner_id = ?',
      [req.params.id, req.user.id]
    );
    if (rows.length === 0) return res.status(404).json({ success: false, message: 'Pet not found' });
    
    // Get recent assessments
    const [assessments] = await pool.execute(
      'SELECT id, risk_level, risk_score, assessed_at FROM assessments WHERE pet_id = ? ORDER BY assessed_at DESC LIMIT 5',
      [req.params.id]
    );
    
    // Get vaccinations
    const [vaccinations] = await pool.execute(
      'SELECT * FROM vaccinations WHERE pet_id = ? ORDER BY given_date DESC',
      [req.params.id]
    );
    
    res.json({ success: true, data: { ...rows[0], recent_assessments: assessments, vaccinations } });
  } catch (err) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
};

const addPet = async (req, res) => {
  try {
    const { name, species, breed, age_years, weight_kg, gender, color } = req.body;
    if (!name || !species) return res.status(400).json({ success: false, message: 'Name and species required' });
    if (!['dog', 'cat'].includes(species))
      return res.status(400).json({ success: false, message: 'Only dog or cat allowed' });

    const [result] = await pool.execute(
      'INSERT INTO pets (owner_id, name, species, breed, age_years, weight_kg, gender, color) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      [req.user.id, name, species, breed || null, age_years || null, weight_kg || null, gender || 'unknown', color || null]
    );
    const [rows] = await pool.execute('SELECT * FROM pets WHERE id = ?', [result.insertId]);
    res.status(201).json({ success: true, data: rows[0] });
  } catch (err) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
};

const updatePet = async (req, res) => {
  try {
    const { name, breed, age_years, weight_kg, gender, color } = req.body;
    await pool.execute(
      'UPDATE pets SET name=?, breed=?, age_years=?, weight_kg=?, gender=?, color=? WHERE id=? AND owner_id=?',
      [name, breed, age_years, weight_kg, gender, color, req.params.id, req.user.id]
    );
    res.json({ success: true, message: 'Pet updated' });
  } catch (err) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
};

const deletePet = async (req, res) => {
  try {
    await pool.execute('DELETE FROM pets WHERE id = ? AND owner_id = ?', [req.params.id, req.user.id]);
    res.json({ success: true, message: 'Pet deleted' });
  } catch (err) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
};

// Add vaccination
const addVaccination = async (req, res) => {
  try {
    const { pet_id, vaccine_name, given_date, next_due_date, vet_name, clinic_name, notes } = req.body;
    const [result] = await pool.execute(
      'INSERT INTO vaccinations (pet_id, vaccine_name, given_date, next_due_date, vet_name, clinic_name, notes) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [pet_id, vaccine_name, given_date, next_due_date || null, vet_name || null, clinic_name || null, notes || null]
    );
    res.status(201).json({ success: true, data: { id: result.insertId } });
  } catch (err) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
};

module.exports = { getPets, getPet, addPet, updatePet, deletePet, addVaccination };
